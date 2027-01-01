// Gửi các tin chủ app soạn trong trang quản trị (mục outbox trên Firestore).
// watch_port.js gọi sau mỗi lần xem trang cảng: 30 phút một lần, sáng sớm 10 phút một lần.
//
// Nhật ký chạy là CÔNG KHAI: chỉ in số lượng, không in nội dung tin hay mã máy.

const { FS_BASE, serviceAccount, accessToken, listDocs, listTokens, sendToAll, APP_NAME } = require('./send_push');
const { isNight } = require('./partner_alert');

/** Tin chờ lâu hơn chừng này thì bỏ, vì nội dung có thể đã cũ. */
const EXPIRE_HOURS = 14;
const vnHour = now => new Date(now + 7 * 3600e3).getUTCHours();

/**
 * Việc cần làm với một tin: 'send' gửi, 'hold' để sáng, 'expired' quá cũ, 'stuck' lần trước hỏng giữa chừng,
 * 'skip' đã xong.
 */
function action(m, now) {
  // Lần trước dừng giữa chừng: không gửi lại, kẻo khách nhận hai lần.
  if (m.state === 'sending') return 'stuck';
  if (m.state !== 'waiting' || !m.body) return 'skip';
  const age = now - Date.parse(m.created_at);
  if (!(age < EXPIRE_HOURS * 3600e3)) return 'expired';
  // Tin gửi mọi khách không làm phiền ban đêm. Tin thử về máy chủ app thì gửi ngay.
  return m.to !== 'me' && isNight(vnHour(now)) ? 'hold' : 'send';
}

/** Ghi kết quả vào tin. Chủ app đã huỷ (xoá) tin thì trả về false và không tạo lại. */
async function mark(token, doc, fields) {
  const query = new URLSearchParams([
    ...Object.keys(fields).map(f => ['updateMask.fieldPaths', f]),
    ['currentDocument.exists', 'true'],
  ]);
  const resp = await fetch(`${FS_BASE.split('/projects/')[0]}/${doc}?${query}`, {
    method: 'PATCH',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ fields: Object.fromEntries(Object.entries(fields).map(([k, v]) => [k, { stringValue: `${v}` }])) }),
  });
  if (resp.status === 404 || resp.status === 409 || resp.status === 412) return false;
  if (!resp.ok) throw new Error(`Không ghi được kết quả gửi tin: ${resp.status}`);
  return true;
}

async function main(now = Date.now()) {
  const sa = serviceAccount();
  if (!sa) return;
  const token = await accessToken(sa);
  const all = await listDocs(token, 'outbox', ['to', 'title', 'body', 'state', 'created_at']);
  all.sort((a, b) => (a.created_at < b.created_at ? -1 : 1));
  for (const m of all) {
    const what = action(m, now);
    if (what === 'skip' || what === 'hold') continue;
    if (what !== 'send') {
      await mark(token, m.doc, { state: what === 'stuck' ? 'failed' : 'expired', done_at: new Date(now).toISOString() });
      continue;
    }
    if (!(await mark(token, m.doc, { state: 'sending' }))) continue;
    const devices = await listTokens(token, m.to === 'me' ? 'owner_devices' : 'push_tokens');
    const { ok } = await sendToAll(token, { kind: 'message', title: m.title || APP_NAME, body: m.body }, devices);
    await mark(token, m.doc, {
      state: ok ? 'sent' : 'failed',
      reached: ok,
      devices: devices.length,
      done_at: new Date().toISOString(),
    });
  }
  const held = all.filter(m => action(m, now) === 'hold').length;
  if (held) console.log(`Tin chủ app soạn, chờ tới 7 giờ sáng: ${held}.`);
}

module.exports = { action, main, EXPIRE_HOURS };
