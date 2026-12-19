#!/usr/bin/env node
// Scrape ferry schedule from cangsaky.com.vn (BQL Cảng Quảng Ngãi)
// Outputs: assets/data/ferries.json with 3 days of schedule data
//
// Usage: node tools/scrape_ferries.js
// Requires: playwright (npm i playwright)

const fs = require('fs');
const path = require('path');
const { analyzeNotice, banCovers, decideBan, ocrImage, fmt } = require('./port_notice');

const outPath = path.join(__dirname, '..', 'assets', 'data', 'ferries.json');

function readPrevious() {
  try {
    return JSON.parse(fs.readFileSync(outPath, 'utf8'));
  } catch {
    return {};
  }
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
    const imgs = [...document.querySelectorAll('#modal_popup.in img, .modal.in img')]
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
  for (const n of previous.port_notices || []) known[n.image] = n.text;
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
    noticeTexts.push({ image: url, text: text || null });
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

  for (const dateStr of dates) {
    // Bấm bằng JavaScript để nút gọi hotline hay cửa sổ quảng cáo không che mất.
    const clicked = await page.evaluate(d => {
      const el = document.querySelector(`span.cal-video-49[data-href="${d}"]`);
      if (!el) return false;
      el.click();
      return true;
    }, dateStr);
    if (clicked) await page.waitForTimeout(3000);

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
          seats: parseInt(seatEl?.textContent?.trim() || '0', 10),
        });
      });
      return trips;
    });

    const parts = dateStr.split('/');
    const isoDate = `${parts[2]}-${parts[1]}-${parts[0]}`;

    result.days.push({
      date: isoDate,
      display: dateStr,
      ferries,
    });

    console.log(`  ${dateStr}: ${ferries.length} trips`);
  }

  const hasTripList = await page.$('#tlm-list-video-49') !== null;
  await browser.close();

  // Bỏ chuyến thiếu thông tin chính
  for (const day of result.days) {
    day.ferries = day.ferries.filter(f => /^\d{1,2}:\d{2}$/.test(f.depart) && f.from && f.to);
  }

  const total = result.days.reduce((s, d) => s + d.ferries.length, 0);
  if (result.days.length === 0 || (total === 0 && !hasTripList)) {
    // Trang cảng có thể đã đổi giao diện: giữ dữ liệu cũ, báo lỗi để chủ repo biết
    throw new Error('Không lấy được chuyến tàu nào — giữ nguyên dữ liệu cũ');
  }

  const todayIso = dates[0] ? dates[0].split('/').reverse().join('-') : '';
  const today = result.days.find(d => d.date === todayIso);
  const hasTripsToday = !!today && today.ferries.length > 0;

  // ---- Thông báo của cảng: cấm tàu / chạy lại ----
  const notices = noticeTexts.map(n => ({
    ...n,
    ...(n.text ? analyzeNotice(n.text, todayIso) : { kind: 'unread' }),
  }));
  const shownBan = notices.find(n => n.kind === 'ban');
  const shownResume = notices.find(n => n.kind === 'resume');

  const prevBan = previous.port_ban && previous.port_ban.kind === 'ban' ? previous.port_ban : null;
  const { ban, source: banSource } = decideBan({
    shownBan, shownResume, prevBan, hasTripsToday, todayIso, now: result.scraped_at,
  });
  if (ban) console.log(`Lệnh cấm tàu (${banSource === 'shown' ? 'đang đăng' : 'đã nhớ'}): ${ban.summary}`);
  else if (prevBan) console.log('Lệnh cấm tàu trước đó đã hết hiệu lực.');

  for (const day of result.days) {
    if (banCovers(ban, day.date, todayIso)) {
      day.suspended = true;
      day.note = 'Không xuất tàu theo thông báo của cảng Sa Kỳ';
    }
  }

  const noticeImage = (ban && ban.image) || (shownResume && shownResume.image) || noticeImages[0] || null;
  const noticeNote = noticeImage ? ' Bấm "Xem thông báo của cảng Sa Kỳ" để xem bản gốc.' : '';
  const base = {
    updated_at: result.scraped_at,
    suspended_until: null,
    resume_estimate: null,
    notice_image: noticeImage,
  };
  let seaStatus;
  if (ban && banCovers(ban, todayIso, todayIso)) {
    seaStatus = {
      ...base,
      level: 'suspended',
      message: 'Cảng thông báo không xuất tàu',
      detail:
        `${ban.summary}.` +
        (banSource === 'remembered' ? ' Cảng đã gỡ ảnh thông báo nhưng chưa đăng lại chuyến tàu nào.' : '') +
        ' Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.' +
        noticeNote,
      suspended_until: ban.until || null,
      resume_estimate: ban.until
        ? `Sau ngày ${fmt(ban.until)}`
        : ban.untilFurtherNotice
          ? 'Khi cảng có thông báo mới'
          : null,
    };
  } else if (ban) {
    seaStatus = {
      ...base,
      level: 'warning',
      message: `Cảng thông báo không xuất tàu từ ${fmt(ban.from)}`,
      detail: `${ban.summary}. Cần kiểm tra lại với cảng Sa Kỳ.` + noticeNote,
      suspended_until: ban.until || null,
    };
  } else if (hasTripsToday) {
    seaStatus = {
      ...base,
      level: 'ok',
      message: 'Tàu chạy theo lịch cảng Sa Kỳ',
      detail:
        (shownResume ? `${shownResume.summary}. ` : '') +
        'Lịch lấy tự động từ cangsaky.com.vn. Khi biển động, cần kiểm tra lại với cảng Sa Kỳ.' +
        noticeNote,
    };
  } else if (total === 0) {
    // Trang cảng tải bình thường nhưng không có chuyến nào trong 3 ngày.
    seaStatus = {
      ...base,
      level: 'suspended',
      message: 'Trang cảng không có chuyến tàu nào',
      detail:
        `Trang cangsaky.com.vn không đăng chuyến tàu nào từ ${result.days[0].display} đến ${result.days[result.days.length - 1].display}. Tàu có thể đang tạm dừng. Cần kiểm tra lại với cảng Sa Kỳ.` +
        noticeNote,
    };
  } else {
    seaStatus = {
      ...base,
      level: 'warning',
      message: 'Hôm nay trang cảng chưa có chuyến tàu',
      detail: 'Có thể tàu tạm dừng hoặc cảng chưa đăng lịch. Cần kiểm tra lại với cảng Sa Kỳ.' + noticeNote,
    };
  }

  const output = {
    source: result.source,
    scraped_at: result.scraped_at,
    sea_status: seaStatus,
    port_ban: ban,
    port_notices: notices.map(({ image, text, kind }) => ({ image, text, kind })),
    port_contacts: previous.port_contacts || {},
    days: result.days,
  };

  fs.writeFileSync(outPath, JSON.stringify(output, null, 2) + '\n', 'utf8');
  console.log(`\nSaved to ${outPath}`);
  console.log(`Total: ${result.days.reduce((s, d) => s + d.ferries.length, 0)} trips across ${result.days.length} days`);
}

scrape().catch(err => {
  console.error('Scrape failed:', err.message);
  process.exit(1);
});
