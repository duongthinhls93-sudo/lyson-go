#!/usr/bin/env node
// Kiểm tra trang cảng, cập nhật ferries.json và gửi thông báo đẩy khi có tin mới.
//
//   node tools/watch_port.js            kiểm tra một lần
//   node tools/watch_port.js --watch    nếu đang trong giờ canh sáng sớm thì kiểm tra
//                                       liên tục tới hết giờ, ngoài giờ thì một lần
//   thêm --no-git, --no-push để thử trên máy
//
// Cảng thường đăng tin mới khoảng 4–7 giờ sáng (29/12/2026 là 6:45). GitHub hay chạy trễ
// hoặc bỏ lượt hẹn giờ, nên lượt nào bắt đầu từ 3 giờ sáng sẽ ở lại canh tới 8 giờ.
// Trong lúc canh: 2 phút xem ảnh thông báo một lần, có ảnh mới thì đọc và báo ngay.

const fs = require('fs');
const path = require('path');
const { spawnSync, execFileSync } = require('child_process');
const { decideAlert } = require('./push_alert');
const { sendAlert, saveLiveSchedule } = require('./send_push');
const outbox = require('./outbox');
const seaAlert = require('./sea_alert');

const ROOT = path.join(__dirname, '..');
const FILE = path.join(ROOT, 'assets', 'data', 'ferries.json');

const MIN = 60e3;
// Phút trong ngày, giờ Việt Nam. Từ 3 giờ tới 8 giờ là 300 phút, phải ngắn hơn timeout-minutes
// trong update-ferries.yml.
const WATCH_FROM = 3 * 60;
const WATCH_END = 8 * 60;
/** Đọc lại cả lịch chuyến. */
const FULL_EVERY = 10;
/** Trang cảng đang đòi mã xác minh thì hỏi lịch thưa ra, để không làm phiền trang của cảng. */
const FULL_WHEN_BLOCKED = 30;
/** Chỉ xem cảng có đổi ảnh thông báo không: một lần tải trang, không mở trình duyệt. */
const PROBE_EVERY = 2;
/**
 * GitHub lưu tạm ferries.json tới 5 phút. Chỉ phải chờ khi không ghi được lịch mới vào Firebase,
 * để người bấm thông báo không thấy dữ liệu cũ.
 */
const CACHE_WAIT = 5 * MIN;
/** Chủ app cho nghỉ đọc trang cảng tới giờ này (15:40 ngày 4/1 giờ Việt Nam), rồi tự đọc lại. */
const PORT_PAUSED_UNTIL = '2027-01-04T08:40:00Z';
const portPaused = (now = Date.now()) => now < Date.parse(PORT_PAUSED_UNTIL);

const sleep = ms => new Promise(r => setTimeout(r, ms));
const vnTime = (t = Date.now()) => new Date(t + 7 * 3600e3);
const vnMinutes = t => vnTime(t).getUTCHours() * 60 + vnTime(t).getUTCMinutes();

function inWatchWindow(minutes) {
  return minutes >= WATCH_FROM && minutes < WATCH_END;
}

/**
 * Các ảnh trong cửa sổ thông báo của trang cảng, nối thành một chuỗi để so với lần trước.
 * Rỗng khi cảng không đăng gì; null khi không phải trang cảng (trang lỗi, trang chặn).
 */
function noticeMark(html) {
  if (!html.includes('cal-video-49')) return null;
  const at = html.indexOf('id="modal_popup"');
  if (at < 0) return '';
  const popup = html.slice(at).split('<script', 1)[0];
  return [...popup.matchAll(/<img[^>]*?\ssrc="([^"]+)"/g)].map(m => m[1]).sort().join(' ');
}

async function probe() {
  try {
    const resp = await fetch('https://cangsaky.com.vn/', { signal: AbortSignal.timeout(20000) });
    return resp.ok ? noticeMark(await resp.text()) : null;
  } catch {
    return null;
  }
}

/** Đã tới lúc đọc lại cả trang chưa: cảng vừa đổi ảnh thông báo, hoặc đủ 10 phút (đang đòi mã thì 30 phút). */
const needsFull = (mark, seen, minutesSince, blocked = false) =>
  minutesSince >= (blocked ? FULL_WHEN_BLOCKED : FULL_EVERY) || (mark != null && mark !== seen);

const readJson = () => JSON.parse(fs.readFileSync(FILE, 'utf8'));
const writeJson = d => fs.writeFileSync(FILE, JSON.stringify(d, null, 2) + '\n', 'utf8');
const git = (...a) => execFileSync('git', a, { cwd: ROOT, stdio: ['ignore', 'ignore', 'inherit'] });

/**
 * Đưa ferries.json lên main. Luôn đặt trên bản main mới nhất nên không bị xung đột
 * với thay đổi khác. Chỉ dùng trong GitHub Actions (có git reset --hard).
 */
async function publish(message) {
  const content = fs.readFileSync(FILE, 'utf8');
  for (let attempt = 1; ; attempt++) {
    try {
      git('fetch', '-q', 'origin', 'main');
      git('reset', '-q', '--hard', 'origin/main');
      fs.writeFileSync(FILE, content, 'utf8');
      git('add', FILE);
      if (spawnSync('git', ['diff', '--cached', '--quiet'], { cwd: ROOT }).status === 0) return;
      git('commit', '-q', '-m', message);
      git('push', '-q', 'origin', 'HEAD:main');
      return;
    } catch (e) {
      fs.writeFileSync(FILE, content, 'utf8');
      if (attempt >= 4) throw e;
      await sleep(5000 * attempt);
    }
  }
}

async function checkOnce({ useGit, usePush }) {
  const scrape = spawnSync('node', [path.join(__dirname, 'scrape_ferries.js')], { stdio: 'inherit' });
  if (scrape.status !== 0) return false;
  const stamp = new Date().toISOString().slice(0, 16) + 'Z';
  if (useGit) await publish(`chore: update ferry schedule ${stamp}`);

  const data = readJson();
  const today = vnTime().toISOString().slice(0, 10);
  const { alert, notified } = decideAlert(data.notified, data, today, vnTime().getUTCHours(), vnTime().getUTCMinutes());
  if (alert) {
    console.log(`Thông báo: ${alert.title} — ${alert.body}`);
    if (!usePush) return true;
    const live = await saveLiveSchedule(data).catch(e => {
      console.log(`Không ghi được lịch mới vào Firebase: ${e.message}`);
      return false;
    });
    if (!live && useGit) await sleep(CACHE_WAIT);
    let sent = false;
    try {
      sent = await sendAlert(alert);
    } catch (e) {
      console.log(`Gửi thông báo lỗi: ${e.message}`);
    }
    if (!sent) {
      console.log('Chưa gửi được: lần kiểm tra sau sẽ gửi lại.');
      return true;
    }
  } else {
    console.log('Không có tin mới: không gửi thông báo.');
  }
  if (JSON.stringify(notified) !== JSON.stringify(data.notified)) {
    writeJson({ ...data, notified: { ...notified, at: new Date().toISOString() } });
    if (useGit) await publish(`chore: record ferry alert ${stamp}`);
  }
  return true;
}

/** Dự báo có thể cấm tàu. Chạy riêng, nên trang cảng hỏng hay đòi mã xác minh thì vẫn báo. */
async function checkSea({ useGit, usePush }) {
  const told = await seaAlert.main(readJson(), { usePush });
  if (!told) return;
  writeJson({ ...readJson(), sea_told: told });
  if (useGit) await publish('chore: record sea forecast alert');
}

/** Tin chủ app soạn trong trang quản trị. Trang cảng hỏng thì vẫn gửi. */
async function sendOwnerMessages({ usePush }) {
  if (usePush) await outbox.main().catch(e => console.log(`Gửi tin chủ app soạn bị lỗi: ${e.message}`));
}

async function main() {
  const has = f => process.argv.includes(f);
  const opts = { useGit: !has('--no-git'), usePush: !has('--no-push') };
  if (opts.useGit && !process.env.GITHUB_ACTIONS) {
    throw new Error('Ngoài GitHub Actions phải thêm --no-git');
  }
  if (portPaused()) {
    console.log(`Đang nghỉ đọc trang cảng tới ${PORT_PAUSED_UNTIL}: giữ lịch đã có.`);
    await checkSea(opts).catch(e => console.log(`Dự báo sóng lỗi: ${e.message}`));
    await sendOwnerMessages(opts);
    return;
  }
  const watch = has('--watch');
  let good = 0;
  let seen = null;
  let mark = await probe();
  console.log(mark == null ? 'Xem nhanh trang cảng: không được.' : 'Xem nhanh trang cảng: được.');
  for (;;) {
    console.log(`\n=== ${vnTime().toISOString().slice(0, 16).replace('T', ' ')} giờ Việt Nam ===`);
    const started = Date.now();
    try {
      if (await checkOnce(opts)) {
        good++;
        seen = mark;
      }
    } catch (e) {
      console.log(`Lần kiểm tra này lỗi: ${e.message}`);
    }
    await checkSea(opts).catch(e => console.log(`Dự báo sóng lỗi: ${e.message}`));
    await sendOwnerMessages(opts);
    do {
      if (!watch || !inWatchWindow(vnMinutes())) {
        if (!good) process.exitCode = 1;
        return;
      }
      await sleep(PROBE_EVERY * MIN);
      mark = await probe();
    } while (!needsFull(mark, seen, (Date.now() - started) / MIN, !!readJson().unread_since));
  }
}

if (require.main === module) {
  main().catch(e => {
    console.error(e.message);
    process.exitCode = 1;
  });
}

module.exports = { inWatchWindow, noticeMark, needsFull, portPaused, WATCH_FROM, WATCH_END, FULL_EVERY, PROBE_EVERY };
