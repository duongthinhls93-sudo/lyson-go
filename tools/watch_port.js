#!/usr/bin/env node
// Kiểm tra trang cảng, cập nhật ferries.json và gửi thông báo đẩy khi có tin mới.
//
//   node tools/watch_port.js            kiểm tra một lần
//   node tools/watch_port.js --watch    nếu đang trong giờ canh sáng sớm thì kiểm tra
//                                       liên tục tới hết giờ, ngoài giờ thì một lần
//   thêm --no-git, --no-push để thử trên máy
//
// Cảng thường đăng tin mới khoảng 4–6 giờ sáng. GitHub hay chạy trễ hoặc bỏ lượt hẹn
// giờ, nên lượt nào bắt đầu từ 2 giờ sáng sẽ ở lại canh, không phụ thuộc lượt sau.

const fs = require('fs');
const path = require('path');
const { spawnSync, execFileSync } = require('child_process');
const { decideAlert } = require('./push_alert');
const { sendAlert } = require('./send_push');

const ROOT = path.join(__dirname, '..');
const FILE = path.join(ROOT, 'assets', 'data', 'ferries.json');

const MIN = 60e3;
// Phút trong ngày, giờ Việt Nam.
const WATCH_FROM = 2 * 60;
const BUSY_FROM = 3 * 60 + 50;
const WATCH_END = 7 * 60;
const BUSY_EVERY = 10;
const QUIET_EVERY = 60;
/** GitHub lưu tạm ferries.json tới 5 phút: chờ để người bấm thông báo thấy đúng dữ liệu mới. */
const CACHE_WAIT = 5 * MIN;

const sleep = ms => new Promise(r => setTimeout(r, ms));
const vnTime = (t = Date.now()) => new Date(t + 7 * 3600e3);
const vnMinutes = t => vnTime(t).getUTCHours() * 60 + vnTime(t).getUTCMinutes();

function inWatchWindow(minutes) {
  return minutes >= WATCH_FROM && minutes < WATCH_END;
}

/** Số phút chờ tới lần kiểm tra sau; null khi hết giờ canh. */
function nextWait(minutes) {
  if (!inWatchWindow(minutes)) return null;
  if (minutes < BUSY_FROM) return Math.min(QUIET_EVERY, BUSY_FROM - minutes);
  return BUSY_EVERY;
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
  if (scrape.status !== 0) return false;
  const stamp = new Date().toISOString().slice(0, 16) + 'Z';
  if (useGit) await publish(`chore: update ferry schedule ${stamp}`);

  const data = readJson();
  const today = vnTime().toISOString().slice(0, 10);
  const { alert, notified } = decideAlert(data.notified, data, today, vnTime().getUTCHours());
  if (alert) {
    console.log(`Thông báo: ${alert.title} — ${alert.body}`);
    if (!usePush) return true;
    if (useGit) await sleep(CACHE_WAIT);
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

async function main() {
  const has = f => process.argv.includes(f);
  const opts = { useGit: !has('--no-git'), usePush: !has('--no-push') };
  if (opts.useGit && !process.env.GITHUB_ACTIONS) {
    throw new Error('Ngoài GitHub Actions phải thêm --no-git');
  }
  let good = 0;
  for (;;) {
    console.log(`\n=== ${vnTime().toISOString().slice(0, 16).replace('T', ' ')} giờ Việt Nam ===`);
    const started = Date.now();
    try {
      if (await checkOnce(opts)) good++;
    } catch (e) {
      console.log(`Lần kiểm tra này lỗi: ${e.message}`);
    }
    const wait = has('--watch') ? nextWait(vnMinutes()) : null;
    if (wait == null) break;
    await sleep(Math.max(MIN, wait * MIN - (Date.now() - started)));
  }
  if (!good) process.exitCode = 1;
}

if (require.main === module) {
  main().catch(e => {
    console.error(e.message);
    process.exitCode = 1;
  });
}

module.exports = { inWatchWindow, nextWait };
