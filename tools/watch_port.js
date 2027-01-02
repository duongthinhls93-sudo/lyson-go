#!/usr/bin/env node
// Kiểm tra trang cảng, cập nhật ferries.json và gửi thông báo đẩy khi có tin mới.
//
//   node tools/watch_port.js            kiểm tra một lần
//   node tools/watch_port.js --watch    nếu đang trong giờ canh sáng sớm thì kiểm tra
//                                       liên tục tới hết giờ, ngoài giờ thì một lần
//   thêm --no-git, --no-push để thử trên máy
//
// Nhịp đọc trang cảng do chủ app chọn, để không bị chặn vì vào quá dày:
//   4:00–8:00 mười phút một lần, 8:00–16:00 ba mươi phút một lần, sau 16:00 hai tiếng một lần.
// Lượt chạy nào chưa tới nhịp thì không vào trang cảng, chỉ xem dự báo sóng và tin chủ app soạn.
// GitHub hay chạy trễ hoặc bỏ lượt hẹn giờ, nên lượt nào bắt đầu từ 3 giờ sáng sẽ ở lại canh tới 8 giờ.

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
const MORNING = 4 * 60;
const AFTERNOON = 16 * 60;
const MORNING_EVERY = 10;
/** Trang cảng đang đòi mã thì lúc canh sáng chỉ xem ảnh thông báo, 30 phút mới hỏi lại lịch chuyến. */
const BLOCKED_EVERY = 30;
/**
 * GitHub lưu tạm ferries.json tới 5 phút. Chỉ phải chờ khi không ghi được lịch mới vào Firebase,
 * để người bấm thông báo không thấy dữ liệu cũ.
 */
const CACHE_WAIT = 5 * MIN;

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

const PORT_URL = 'https://cangsaky.com.vn/';

/** Lượt canh sáng: mấy phút nữa thì xem tiếp, null là hết giờ canh. Trước 4 giờ thì chờ tới 4 giờ. */
function nextTick(minutes) {
  if (!inWatchWindow(minutes)) return null;
  const next = Math.max(MORNING, minutes + MORNING_EVERY);
  return next < WATCH_END ? next - minutes : null;
}

async function probe() {
  try {
    const resp = await fetch(PORT_URL, { signal: AbortSignal.timeout(20000) });
    return resp.ok ? noticeMark(await resp.text()) : null;
  } catch {
    return null;
  }
}

/** Mấy phút thì vào trang cảng một lần. [minutes] là phút trong ngày, giờ Việt Nam. */
function portEvery(minutes, blocked = false) {
  if (minutes >= MORNING && minutes < WATCH_END) return blocked ? BLOCKED_EVERY : MORNING_EVERY;
  return minutes >= WATCH_END && minutes < AFTERNOON ? 30 : 120;
}

/** Tới lượt đọc trang cảng chưa. Trừ hao 20% vì mỗi lượt chạy bắt đầu sớm muộn vài phút. */
function portDue({ checked_at: last, unread_since: blocked }, now = Date.now()) {
  const since = (now - Date.parse(last || 0)) / MIN;
  return !(since < portEvery(vnMinutes(now), !!blocked) * 0.8);
}

/** Cảng đổi, thêm hoặc gỡ ảnh thông báo so với lần đọc trước. null là không xem được trang. */
function noticeChanged(mark, { port_notices: notices }) {
  const known = (notices || []).map(n => n.image);
  const shown = mark == null ? known : mark.split(' ').filter(Boolean).map(src => new URL(src, PORT_URL).href);
  return shown.length !== known.length || shown.some(src => !known.includes(src));
}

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
  const stamp = new Date().toISOString().slice(0, 16) + 'Z';
  // Ghi cả khi đọc hỏng, để lượt sau không vào trang cảng dồn dập.
  writeJson({ ...readJson(), checked_at: new Date().toISOString() });
  if (useGit) await publish(`chore: update ferry schedule ${stamp}`);
  if (scrape.status !== 0) return false;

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
  const watch = has('--watch');
  let tried = 0;
  let good = 0;
  for (;;) {
    const started = Date.now();
    console.log(`\n=== ${vnTime(started).toISOString().slice(0, 16).replace('T', ' ')} giờ Việt Nam ===`);
    const data = readJson();
    const minutes = vnMinutes(started);
    let due = portDue(data, started);
    if (!due && watch && data.unread_since && minutes >= MORNING && minutes < WATCH_END) {
      due = noticeChanged(await probe(), data);
      console.log(due ? 'Cảng vừa đổi thông báo.' : 'Ảnh thông báo của cảng vẫn như cũ.');
    }
    if (due) {
      tried++;
      try {
        if (await checkOnce(opts)) good++;
      } catch (e) {
        console.log(`Lần kiểm tra này lỗi: ${e.message}`);
      }
    } else {
      console.log('Chưa tới lượt đọc lịch ở trang cảng.');
    }
    await checkSea(opts).catch(e => console.log(`Dự báo sóng lỗi: ${e.message}`));
    await sendOwnerMessages(opts);
    const wait = watch ? nextTick(minutes) : null;
    if (wait == null) break;
    await sleep(Math.max(0, started + wait * MIN - Date.now()));
  }
  if (tried && !good) process.exitCode = 1;
}

if (require.main === module) {
  main().catch(e => {
    console.error(e.message);
    process.exitCode = 1;
  });
}

module.exports = { inWatchWindow, noticeMark, noticeChanged, portEvery, portDue, nextTick, WATCH_FROM, WATCH_END };
