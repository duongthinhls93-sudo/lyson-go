#!/usr/bin/env node
// Scrape ferry schedule from cangsaky.com.vn (BQL Cảng Quảng Ngãi)
// Outputs: assets/data/ferries.json with 3 days of schedule data
//
// Usage: node tools/scrape_ferries.js
// Requires: playwright (npm i playwright)

const fs = require('fs');
const path = require('path');
const { ocrImage, OCR_VERSION } = require('./port_notice');
const { buildStatus, emptiedDays, holdEmptied, readAnswer, keptDays } = require('./port_status');

const outPath = path.join(__dirname, '..', 'assets', 'data', 'ferries.json');

function readPrevious() {
  try {
    return JSON.parse(fs.readFileSync(outPath, 'utf8'));
  } catch {
    return {};
  }
}

/**
 * Bấm vào một ngày rồi chờ trang cảng trả về đúng lịch ngày đó.
 * Trang trả lời chậm mà đọc luôn thì ra "0 chuyến", app sẽ báo nhầm là không có tàu.
 * Thử 3 lần vẫn không có trả lời thì báo lỗi, để giữ nguyên lịch cũ.
 * @returns {Promise<boolean>} false khi trang cảng không cho xem lịch (hỏi mã xác minh): không thử lại.
 */
async function openDay(page, dateStr) {
  for (let attempt = 1; attempt <= 3; attempt++) {
    const answered = page
      .waitForResponse(
        r => r.url().includes('fill_lich') && new URLSearchParams(r.request().postData() || '').get('date') === dateStr,
        { timeout: 20000 },
      )
      .catch(() => null);
    // Bấm bằng JavaScript để nút gọi hotline hay cửa sổ quảng cáo không che mất.
    await page.evaluate(d => document.querySelector(`span.cal-video-49[data-href="${d}"]`)?.click(), dateStr);
    const resp = await answered;
    const body = resp && resp.ok() ? await resp.text().catch(() => null) : null;
    if (body != null) {
      const answer = readAnswer(body);
      if (answer === 'blocked') return false;
      // Có chuyến thì chờ chúng hiện ra trên trang rồi mới đọc.
      if (answer === 'empty') {
        await page.waitForTimeout(500);
        return true;
      }
      const shown = await page
        .waitForSelector('#tlm-list-video-49 .trip-card', { state: 'attached', timeout: 10000 })
        .catch(() => null);
      if (shown) {
        await page.waitForTimeout(300);
        return true;
      }
    }
    console.log(`  ${dateStr}: trang cảng chưa trả lịch (lần ${attempt})`);
  }
  throw new Error(`Trang cảng không trả lịch ngày ${dateStr} — giữ nguyên dữ liệu cũ`);
}

async function scrape() {
  const pw = require('playwright');

  const browser = await pw.chromium.launch({ headless: true });
  const page = await browser.newPage({
    viewport: { width: 1200, height: 900 },
    locale: 'vi-VN',
    timezoneId: 'Asia/Ho_Chi_Minh',
    userAgent:
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
  });

  // Trang cảng đôi khi phản hồi chậm từ máy chủ ở nước ngoài: thử tối đa 3 lần,
  // chỉ chờ tới khi có lịch ngày (span.cal-video-49) thay vì chờ mạng im hẳn.
  let loaded = false;
  for (let attempt = 1; attempt <= 3 && !loaded; attempt++) {
    try {
      console.log(`Loading cangsaky.com.vn (lần ${attempt})...`);
      await page.goto('https://cangsaky.com.vn/', {
        waitUntil: 'domcontentloaded',
        timeout: 90000,
      });
      await page.waitForSelector('span.cal-video-49', { timeout: 60000 });
      loaded = true;
    } catch (e) {
      console.log(`  Lỗi tải trang: ${e.message.split('\n')[0]}`);
      if (attempt < 3) await page.waitForTimeout(15000 * attempt);
    }
  }
  if (!loaded) {
    await browser.close();
    throw new Error('Không tải được cangsaky.com.vn sau 3 lần thử');
  }
  await page.waitForTimeout(3000);

  // Cảng hay đăng thông báo dạng ảnh trong cửa sổ bật lên (vd. "Không xuất tàu").
  // Ghi lại link ảnh để app cho xem, rồi đóng cửa sổ để không che lịch.
  const noticeImages = await page.evaluate(() => {
    // #modal_popup có sẵn trong trang ngay cả khi cửa sổ chưa kịp bật lên.
    const imgs = [...document.querySelectorAll('#modal_popup img, .modal.in img')]
      .map(i => i.src)
      .filter(src => /^https:\/\/cangsaky\.com\.vn\//.test(src));
    document.querySelectorAll('.modal, .modal-backdrop').forEach(el => el.remove());
    document.body.classList.remove('modal-open');
    return [...new Set(imgs)];
  });
  if (noticeImages.length) console.log(`Thông báo của cảng: ${noticeImages.join(', ')}`);

  // Đọc chữ trong ảnh thông báo (OCR). Ảnh đã đọc lần trước thì dùng lại kết quả.
  const previous = readPrevious();
  const known = {};
  for (const n of previous.port_notices || []) if (n.text != null && n.ocr === OCR_VERSION) known[n.image] = n.text;
  const noticeTexts = [];
  for (const url of noticeImages) {
    let text = known[url];
    if (text == null) {
      try {
        const resp = await page.request.get(url, { timeout: 60000 });
        if (resp.ok()) text = ocrImage(await resp.body());
      } catch (e) {
        console.log(`  Không tải được ảnh thông báo: ${e.message.split('\n')[0]}`);
      }
    }
    noticeTexts.push({ image: url, text: text ?? null, ocr: OCR_VERSION });
    if (text) console.log(`  Chữ trong thông báo: ${text.replace(/\s+/g, ' ').trim().slice(0, 200)}`);
  }

  // Build 3-day date list starting from today (Vietnam time UTC+7)
  const dates = [];
  const dateSpans = await page.$$('span.cal-video-49');

  // Calculate today in Vietnam timezone
  const now = new Date();
  const vnNow = new Date(now.getTime() + 7 * 60 * 60 * 1000);
  const vnToday = `${String(vnNow.getUTCDate()).padStart(2, '0')}/${String(vnNow.getUTCMonth() + 1).padStart(2, '0')}/${vnNow.getUTCFullYear()}`;

  // Find the span matching today's Vietnam date
  let todayIdx = -1;
  for (let i = 0; i < dateSpans.length; i++) {
    const d = await dateSpans[i].getAttribute('data-href');
    if (d === vnToday) { todayIdx = i; break; }
  }
  // Fallback: use the site's toDay marker
  if (todayIdx < 0) {
    todayIdx = await page.evaluate(() => {
      const spans = document.querySelectorAll('span.cal-video-49');
      for (let i = 0; i < spans.length; i++) {
        if (spans[i].classList.contains('toDay')) return i;
      }
      return 0;
    });
  }

  for (let i = todayIdx; i < todayIdx + 3 && i < dateSpans.length; i++) {
    const dateStr = await dateSpans[i].getAttribute('data-href');
    dates.push(dateStr);
  }

  console.log(`Scraping ${dates.length} days: ${dates.join(', ')}`);

  const result = {
    source: 'cangsaky.com.vn',
    scraped_at: new Date().toISOString(),
    days: [],
  };

  let blocked = false;
  const readDay = async dateStr => {
    if (!(await openDay(page, dateStr))) {
      blocked = true;
      return null;
    }

    const ferries = await page.evaluate(() => {
      const cards = document.querySelectorAll('#tlm-list-video-49 .trip-card');
      const trips = [];
      cards.forEach(card => {
        const times = card.querySelectorAll('.time-info');
        const routeOnes = card.querySelectorAll('.route-one');
        const logoEl = card.querySelector('.trip-info-logo');
        const seatEl = card.querySelector('.fr.note strong, .seat strong');
        const durEl = card.querySelector('strong.fl');

        trips.push({
          depart: times[0]?.textContent?.trim() || '',
          arrive: times[1]?.textContent?.trim() || '',
          from: routeOnes[0]?.textContent?.trim() || '',
          to: routeOnes[1]?.textContent?.trim() || '',
          boat: logoEl ? logoEl.childNodes[0]?.textContent?.trim() : '',
          duration: durEl?.childNodes[0]?.textContent?.trim() || '',
          price: card.querySelector('.price')?.textContent?.trim() || '',
          // Không thấy số ghế thì ghi null, để app không báo nhầm là hết chỗ.
          seats: /\d/.test(seatEl?.textContent || '') ? parseInt(seatEl.textContent.replace(/\D+/, ''), 10) : null,
        });
      });
      return trips;
    });

    const parts = dateStr.split('/');
    const isoDate = `${parts[2]}-${parts[1]}-${parts[0]}`;

    console.log(`  ${dateStr}: ${ferries.length} trips`);
    return { date: isoDate, display: dateStr, ferries };
  };
  for (const dateStr of dates) {
    const day = await readDay(dateStr);
    if (blocked) break;
    result.days.push(day);
  }

  // Lịch bỗng mất: trang cảng hay trả rỗng trong chốc lát, nên hỏi lại trước khi tin.
  for (const wait of [15000, 30000]) {
    if (blocked) break;
    const gone = emptiedDays(result.days, previous);
    if (!gone.length) break;
    console.log(`  Trang cảng bỗng không hiện chuyến ngày ${gone.map(d => d.display).join(', ')}: hỏi lại.`);
    await page.waitForTimeout(wait);
    for (const d of gone) {
      const again = await readDay(d.display);
      if (blocked) break;
      result.days[result.days.indexOf(d)] = again;
    }
  }

  const hasTripList = await page.$('#tlm-list-video-49') !== null;
  await browser.close();

  // Bỏ chuyến thiếu thông tin chính
  for (const day of result.days) {
    day.ferries = day.ferries.filter(f => /^\d{1,2}:\d{2}$/.test(f.depart) && f.from && f.to);
  }

  const todayIso = dates[0] ? dates[0].split('/').reverse().join('-') : '';
  if (blocked) {
    // Thông báo của cảng vẫn đọc được, nên vẫn báo lệnh cấm tàu. Riêng lịch chuyến thì dùng bản đọc được gần nhất.
    console.log('Trang cảng hỏi mã xác minh nên chưa đọc được lịch: giữ lịch đã đọc trước đó.');
    result.days = keptDays(previous, todayIso);
    if (!result.days.length) throw new Error('Chưa có lịch nào của hôm nay để giữ lại');
  }

  const total = result.days.reduce((s, d) => s + d.ferries.length, 0);
  if (result.days.length === 0 || (total === 0 && !blocked && !hasTripList)) {
    // Trang cảng có thể đã đổi giao diện: giữ dữ liệu cũ, báo lỗi để chủ repo biết
    throw new Error('Không lấy được chuyến tàu nào — giữ nguyên dữ liệu cũ');
  }

  const build = (days, now) =>
    buildStatus({ days, notices: noticeTexts, previous, todayIso, now, unread: blocked });
  // Không đọc được lịch thì giữ giờ của lần đọc trước, để app nói đúng lịch này lấy từ lúc nào.
  // Trừ khi cảng vừa đăng ảnh thông báo mới: app chọn bản có giờ mới hơn.
  const seen = (previous.port_notices || []).map(n => n.image);
  const keepTime = () => {
    if (noticeImages.every(i => seen.includes(i)) && previous.scraped_at) result.scraped_at = previous.scraped_at;
  };
  const readAt = result.scraped_at;
  if (blocked) keepTime();
  let status = build(result.days, result.scraped_at);
  const { days, empty, held } = blocked
    ? { days: result.days, empty: previous.empty || null, held: false }
    : holdEmptied({ days: result.days, status, previous, todayIso, now: readAt });
  if (held) {
    console.log(`Chưa chắc là hết chuyến (lần ${empty.checks}, từ ${empty.since}): giữ lịch đã thấy trước đó.`);
    keepTime();
    status = build(days, result.scraped_at);
  }
  if (status.port_ban) {
    console.log(`Lệnh cấm tàu (${status.banSource === 'shown' ? 'đang đăng' : 'đã nhớ'}): ${status.port_ban.summary}`);
  } else if (status.port_resume) {
    console.log(`Thông báo chạy lại: ${status.port_resume.summary}`);
  } else if (previous.port_ban) {
    console.log('Lệnh cấm tàu trước đó đã hết hiệu lực.');
  }
  if (status.port_change) console.log(`Cảng đổi lịch: ${status.port_change.detail || status.port_change.summary}`);

  const output = {
    source: result.source,
    scraped_at: result.scraped_at,
    sea_status: status.sea_status,
    port_ban: status.port_ban,
    port_resume: status.port_resume,
    port_change: status.port_change,
    port_notices: status.port_notices,
    empty, // trang cảng đang trả danh sách rỗng mà chưa chắc, xem holdEmptied
    unread_since: blocked ? previous.unread_since || readAt : null, // trang cảng đang hỏi mã xác minh
    notified: previous.notified || null, // tin đã báo gần nhất, xem push_alert.js
    sea_told: previous.sea_told || null, // những ngày đã báo có thể cấm tàu, xem sea_alert.js
    port_contacts: previous.port_contacts || {},
    days: status.days,
  };

  fs.writeFileSync(outPath, JSON.stringify(output, null, 2) + '\n', 'utf8');
  console.log(`\nSaved to ${outPath}`);
  console.log(`Total: ${result.days.reduce((s, d) => s + d.ferries.length, 0)} trips across ${result.days.length} days`);
}

scrape().catch(err => {
  console.error('Scrape failed:', err.message);
  process.exit(1);
});
