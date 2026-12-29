#!/usr/bin/env node
// Báo vào điện thoại của chủ app khi có cơ sở gửi yêu cầu tự cập nhật thông tin.
// GitHub Actions chạy file này sau mỗi lần xem trang cảng, khoảng 30 phút một lần.
//
// Nhật ký chạy là CÔNG KHAI: chỉ in số lượng, không in tên, số điện thoại, email hay mã máy.
// Vì vậy cũng không tải số điện thoại và email về đây.
//
// --check: thử đủ quyền đọc và ghi mà không gửi gì, chạy được cả ban đêm.

const { FS_BASE, serviceAccount, accessToken, listDocs, listTokens, sendToAll } = require('./send_push');

/** Nhớ những yêu cầu đã báo. Khách không đọc được, vì quy tắc bảo mật không mở mục này. */
const STATE = `${FS_BASE}/bot/partner_alerts`;

/** Ban đêm không báo, để tới 7 giờ sáng (giờ Việt Nam). */
const isNight = hour => hour < 7 || hour >= 22;
const vnHour = now => new Date(now + 7 * 3600e3).getUTCHours();

const CATEGORY = { stay: 'lưu trú', eat: 'ăn uống', tour: 'tour', bike: 'thuê xe', pharmacy: 'tiệm thuốc tây', fuel: 'cây xăng' };

/** Soạn tin từ các yêu cầu chưa báo, cũ trước mới sau. */
function compose(requests) {
  const names = requests.map(r => r.name.replace(/\s+/g, ' ').trim().slice(0, 60));
  const rest = 'Bấm để duyệt.';
  if (names.length === 1) {
    const kind = CATEGORY[requests[0].category];
    return { kind: 'partner', title: 'Có cơ sở gửi yêu cầu', body: `${names[0]}${kind ? ` (${kind})` : ''}. ${rest}` };
  }
  const shown = names.slice(0, 3).join(', ') + (names.length > 3 ? ` và ${names.length - 3} nơi khác` : '');
  return { kind: 'partner', title: `Có ${names.length} cơ sở gửi yêu cầu`, body: `${shown}. ${rest}` };
}

/**
 * Yêu cầu nào chưa báo. Cùng một người gửi lại yêu cầu khác thì báo lần nữa.
 * @param told {mã tài khoản: giờ gửi} của những yêu cầu đã báo.
 */
function decide(requests, told) {
  const id = r => r.doc.split('/').pop();
  const sorted = [...requests].sort((a, b) => (a.created_at < b.created_at ? -1 : 1));
  return {
    fresh: sorted.filter(r => told[id(r)] !== r.created_at),
    // Chỉ nhớ yêu cầu còn chờ, nên danh sách không phình ra mãi.
    next: Object.fromEntries(sorted.map(r => [id(r), r.created_at])),
  };
}

async function readTold(token) {
  const resp = await fetch(STATE, { headers: { Authorization: `Bearer ${token}` } });
  if (resp.status === 404) return {};
  if (!resp.ok) throw new Error(`Không đọc được sổ đã báo: ${resp.status}`);
  const { fields } = await resp.json();
  try {
    return JSON.parse(fields.told.stringValue);
  } catch {
    return {}; // Sổ hỏng thì coi như chưa báo gì.
  }
}

async function saveTold(token, told) {
  const resp = await fetch(STATE, {
    method: 'PATCH',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ fields: { told: { stringValue: JSON.stringify(told) } } }),
  });
  if (!resp.ok) throw new Error(`Không ghi được sổ đã báo: ${resp.status}`);
}

async function main(now = Date.now()) {
  const sa = serviceAccount();
  if (!sa) return console.log('Chưa cấu hình FIREBASE_SERVICE_ACCOUNT trong GitHub Secrets: bỏ qua.');
  if (isNight(vnHour(now))) return console.log('Đang ban đêm: có yêu cầu mới thì 7 giờ sáng báo.');
  const token = await accessToken(sa);
  const devices = await listTokens(token, 'owner_devices');
  if (!devices.length) return console.log('Chủ app chưa bật báo trên máy nào.');
  const requests = await listDocs(token, 'partner_requests', ['name', 'category', 'created_at']);
  const told = await readTold(token);
  const { fresh, next } = decide(requests, told);
  console.log(`Đang chờ duyệt: ${requests.length}, chưa báo: ${fresh.length}.`);
  if (!fresh.length) return;
  // Ghi sổ trước rồi mới gửi: nếu hỏng giữa chừng thì không báo đi báo lại cùng một yêu cầu.
  await saveTold(token, next);
  const { ok } = await sendToAll(token, compose(fresh), devices);
  if (!ok) {
    await saveTold(token, told);
    console.log('Chưa máy nào nhận được: lần sau gửi lại.');
  }
}

async function check() {
  const sa = serviceAccount();
  if (!sa) throw new Error('chưa có FIREBASE_SERVICE_ACCOUNT trong GitHub Secrets');
  const token = await accessToken(sa);
  const devices = await listTokens(token, 'owner_devices');
  const requests = await listDocs(token, 'partner_requests', ['created_at']);
  await saveTold(token, await readTold(token));
  console.log(`Đọc, ghi được. Máy của chủ app: ${devices.length}, yêu cầu đang chờ: ${requests.length}.`);
}

if (require.main === module) {
  (process.argv.includes('--check') ? check() : main()).catch(err => {
    console.error('Báo yêu cầu mới bị lỗi:', err.message);
    process.exitCode = 1;
  });
}

module.exports = { compose, decide, isNight, main, check };
