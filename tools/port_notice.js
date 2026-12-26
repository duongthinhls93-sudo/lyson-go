// Đọc và hiểu thông báo của cảng Sa Kỳ (dạng ảnh trong cửa sổ bật lên trên
// cangsaky.com.vn), ví dụ: "Ngày 20/12/2026 KHÔNG XUẤT TÀU cho đến khi có thông báo mới".
//
// - ocrImage(): đọc chữ trong ảnh bằng Tesseract (tiếng Việt).
// - analyzeNotice(): phân loại thông báo: cấm/tạm dừng tàu, chạy lại, đổi lịch, hay tin khác.
// - banCovers(): ngày nào bị ảnh hưởng.

const { execFileSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

/** Bỏ dấu tiếng Việt, viết thường, gộp khoảng trắng: OCR sai dấu vẫn nhận ra. */
function plain(text) {
  return (text || '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/[đĐ]/g, 'd')
    .toLowerCase()
    .replace(/\s+/g, ' ')
    .trim();
}

// Cụm từ báo tàu KHÔNG chạy (so trên chữ đã bỏ dấu).
const BAN_PATTERNS = [
  /khong (duoc )?xuat (tau|ben)/,
  /tam (dung|ngung|ngu?ng) (hoat dong|khai thac|chay|xuat ben|van tai|tuyen)/,
  /tam (dung|ngung) /,
  /(ngung|dung) (chay|khai thac|hoat dong|xuat ben|van tai)/,
  /cam (tau|bien|xuat ben|ra khoi|luu thong)/,
  /khong (chay|khai thac|hoat dong|van chuyen)( tau)?/,
];

// Lệnh cấm nói thẳng: luôn thắng, kể cả khi cùng ảnh có nhắc chuyện chạy lại
// (vd. "KHÔNG XUẤT TÀU ... khi tàu hoạt động trở lại cảng sẽ thông báo").
// Báo nhầm là có tàu nguy hiểm hơn báo nhầm là chưa có tàu.
const STRONG_BAN_PATTERNS = [
  /khong (duoc )?xuat (tau|ben)/,
  /cam (tau|xuat ben|ra khoi)/,
  /chua (the )?(xuat|hoat dong|chay|khai thac)/,
];

// Cụm từ báo tàu chạy lại: ưu tiên hơn BAN (vd. "sau thời gian tạm dừng, tàu hoạt động trở lại").
const RESUME_PATTERNS = [
  /(hoat dong|chay|khai thac|xuat ben|van tai) (tau )?(tro )?lai/,
  /xuat tau (tro )?lai/,
  /xuat (tau|ben) binh thuong/,
  /du kien (se )?(co tau|xuat tau|xuat ben|chay|hoat dong|khai thac)/,
  /tiep tuc (xuat|hoat dong|chay|khai thac|van chuyen)/,
  /cho phep (tau )?(xuat ben|hoat dong|chay)/,
  /(hoat dong|chay|khai thac) binh thuong/,
];

// Cảng đổi giờ, bớt hoặc thêm chuyến nhưng tàu vẫn chạy (vd. "ĐIỀU CHỈNH LỊCH TÀU").
const CHANGE_PATTERNS = [
  /(dieu chinh|thay doi|doi) (lai )?(lich|gio)/,
  /(dieu chinh|thay doi) (lai )?(thoi gian|so chuyen|chuyen)/,
  /(lich|gio|thoi gian)( [^ ]+){0,14} duoc (dieu chinh|thay doi)/,
  /(tang cuong|bo sung|tang them|cat giam|giam) (them )?(\d+ )?chuyen/,
];
/** Số chuyến còn chạy mà thông báo ghi, vd. "tổ chức 02 chuyến buổi sáng". */
const TRIPS_RE = /(to chuc|con|con lai|bo tri|khai thac) (\d{1,2}) chuyen/;

const DATE_RE = /(\d{1,2})\s*[/.-]\s*(\d{1,2})(?:\s*[/.-]\s*(\d{4}))?/g;

function toIso(d, m, y, fallbackYear) {
  const day = Number(d);
  const month = Number(m);
  const year = y ? Number(y) : fallbackYear;
  if (!(day >= 1 && day <= 31 && month >= 1 && month <= 12 && year >= 2020)) return null;
  return `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
}

function fmt(iso) {
  if (!iso) return '';
  const [y, m, d] = iso.split('-');
  return `${d}/${m}/${y}`;
}

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/** Ngày viết cho khách nước ngoài: "24 Dec 2026", không nhầm ngày với tháng. */
function fmtEn(iso) {
  if (!iso) return '';
  const [y, m, d] = iso.split('-').map(Number);
  return `${d} ${MONTHS[m - 1]} ${y}`;
}

/**
 * Bản tiếng Anh của summary. Dựng từ ngày đã đọc được chứ không dịch chữ,
 * nên lệnh cấm nhớ từ lần trước cũng có.
 */
function summaryEn(n) {
  if (n.kind === 'ban') {
    let s = 'Sa Kỳ port says ferries are not running';
    if (n.from) s += ` from ${fmtEn(n.from)}`;
    if (n.until) s += ` until the end of ${fmtEn(n.until)}`;
    else if (n.untilFurtherNotice) s += ', until further notice';
    if (n.expectedDate) s += `. Ferries are expected to run again on ${fmtEn(n.expectedDate)}`;
    return s;
  }
  if (n.kind === 'change') {
    if (!n.from) return 'The port has changed the ferry times';
    if (n.until) return `Ferry times changed from ${fmtEn(n.from)} to ${fmtEn(n.until)}`;
    return `Ferry times ${n.onwards ? 'change from' : 'changed for'} ${fmtEn(n.from)}`;
  }
  if (n.kind !== 'resume') return '';
  if (n.expected) {
    return `Sa Kỳ port expects ferries to run again${n.from ? ` on ${fmtEn(n.from)}` : ''}`;
  }
  return `Sa Kỳ port says ferries are running again${n.from ? ` from ${fmtEn(n.from)}` : ''}`;
}

/**
 * @param {string} text  chữ đọc được từ ảnh thông báo
 * @param {string} todayIso  hôm nay theo giờ Việt Nam, dạng yyyy-mm-dd
 * @returns {{kind:'ban'|'resume'|'change'|'other', from:string|null, until:string|null,
 *            untilFurtherNotice:boolean, summary:string, expected?:boolean, expectedDate?:string,
 *            partial?:object}}
 *   partial: lệnh cấm có ghi cả "điều chỉnh lịch, tổ chức N chuyến". Có thể chỉ bỏ vài chuyến,
 *   port_status.js so với lịch trên trang cảng rồi mới kết luận.
 */
function analyzeNotice(text, todayIso) {
  const p = plain(text);
  const year = Number((todayIso || '').slice(0, 4)) || new Date().getFullYear();

  const strongBan = STRONG_BAN_PATTERNS.some(r => r.test(p));
  const isResume = !strongBan && RESUME_PATTERNS.some(r => r.test(p));
  const weakBan = !strongBan && !isResume && BAN_PATTERNS.some(r => r.test(p));
  const change = CHANGE_PATTERNS.some(r => r.test(p)) ? describeChange(p, year) : null;
  // "Điều chỉnh lịch, tạm dừng chuyến 15:00, tổ chức 02 chuyến": tàu vẫn chạy, không phải lệnh cấm.
  if (change && !strongBan && !isResume && (!weakBan || change.trips > 0)) return change;
  const isBan = strongBan || weakBan;
  const kind = isResume ? 'resume' : isBan ? 'ban' : 'other';

  // "đến (hết) ngày 22/12/2026" = ngày kết thúc; ngày còn lại đầu tiên = ngày bắt đầu.
  let until = null;
  const untilMatch = p.match(/(den|toi) (het )?(ngay )?(\d{1,2})\s*[/.-]\s*(\d{1,2})(?:\s*[/.-]\s*(\d{4}))?/);
  if (untilMatch) until = toIso(untilMatch[4], untilMatch[5], untilMatch[6], year);

  // "Dự kiến ... ngày 24/12": ngày cảng dự kiến có tàu lại (bỏ qua "dự kiến KHÔNG xuất tàu ngày ...").
  const plan = p.match(/du kien([^0-9]{0,60}?)(\d{1,2})\s*[/.-]\s*(\d{1,2})(?:\s*[/.-]\s*(\d{4}))?/);
  const expectedDate =
    plan && !/khong|chua|tam|ngung|dung|cam/.test(plan[1]) ? toIso(plan[2], plan[3], plan[4], year) : null;

  let from = null;
  for (const m of p.matchAll(DATE_RE)) {
    const iso = toIso(m[1], m[2], m[3], year);
    if (iso && iso !== until && !(isBan && iso === expectedDate)) {
      from = iso;
      break;
    }
  }

  // Ngày ghi ngay sau chữ "trở lại" là ngày chạy lại, không phải ngày đầu tiên trong ảnh.
  const back = p.match(/\blai\b[^0-9]{0,40}?(\d{1,2})\s*[/.-]\s*(\d{1,2})(?:\s*[/.-]\s*(\d{4}))?/);
  if (isResume && back) from = toIso(back[1], back[2], back[3], year) || from;
  if (isResume && expectedDate) from = expectedDate;
  const expected = isResume && /du kien/.test(p);

  const untilFurtherNotice = /(co |den khi co |cho den khi co )?thong bao moi|thong bao tiep theo/.test(p) && !until;

  let summary = '';
  if (kind === 'ban') {
    summary = 'Cảng Sa Kỳ thông báo không xuất tàu';
    if (from) summary += ` từ ngày ${fmt(from)}`;
    if (until) summary += ` đến hết ngày ${fmt(until)}`;
    else if (untilFurtherNotice) summary += ', cho đến khi có thông báo mới';
    if (expectedDate) summary += `. Dự kiến sẽ có tàu vào ngày ${fmt(expectedDate)}`;
  } else if (kind === 'resume') {
    if (expected) {
      summary = from
        ? `Dự kiến sẽ có tàu vào ngày ${fmt(from)}, theo thông báo của cảng Sa Kỳ`
        : 'Dự kiến tàu chạy trở lại, theo thông báo của cảng Sa Kỳ';
    } else {
      summary = 'Cảng Sa Kỳ thông báo tàu chạy trở lại';
      if (from) summary += ` từ ngày ${fmt(from)}`;
    }
  }
  return {
    kind, from, until, untilFurtherNotice, summary,
    ...(isResume ? { expected } : {}),
    ...(isBan && expectedDate ? { expectedDate } : {}),
    ...(isBan && change && change.trips > 0 ? { partial: change } : {}),
  };
}

/** Thông báo đổi lịch: áp dụng ngày nào, vì sao, còn mấy chuyến, giờ nào. */
function describeChange(p, year) {
  // Chữ được đọc hai lượt, nên khi thấy nhiều ngày thì ngày chỉ có một lần có thể do máy đọc sai.
  const seen = {};
  for (const m of p.matchAll(DATE_RE)) {
    const iso = toIso(m[1], m[2], m[3], year);
    if (iso) seen[iso] = (seen[iso] || 0) + 1;
  }
  const all = Object.keys(seen).sort();
  const often = all.filter(d => seen[d] > 1);
  const dates = often.length ? often : all;
  const from = dates[0] || null;
  const until = dates.length > 1 ? dates[dates.length - 1] : null;
  const onwards = !!from && !until && /\btu (ngay )?\d{1,2}\s*[/.-]/.test(p);
  const trips = p.match(TRIPS_RE);
  const times = [...p.matchAll(/\b(\d{1,2})\s*[:hg]\s*(\d{2})\b/g)]
    .filter(m => Number(m[1]) < 24 && Number(m[2]) < 60)
    .map(m => `${m[1].padStart(2, '0')}:${m[2]}`);

  let summary = 'Cảng có thông báo đổi lịch tàu';
  if (until) summary = `Cảng đổi lịch tàu từ ngày ${fmt(from)} đến ngày ${fmt(until)}`;
  else if (from) summary = `Cảng đổi lịch tàu${onwards ? ' từ' : ''} ngày ${fmt(from)}`;
  return {
    kind: 'change', from, until, untilFurtherNotice: false, summary, onwards,
    weather: /thoi tiet|bien dong|gio (manh|mua)|song (lon|cao)|ap thap|bao so/.test(p),
    trips: trips ? Number(trips[2]) : null,
    times: [...new Set(times)].sort(),
  };
}

/** Thông báo đổi lịch còn hiệu lực không. Không ghi ngày thì còn đăng là còn hiệu lực. */
function changeActive(notice, todayIso) {
  return notice.kind === 'change' && (!notice.from || (notice.until || notice.from) >= todayIso);
}

/**
 * Các chuyến của một ngày đổi lịch, lấy từ lịch trên trang cảng chứ không từ chữ đọc trong ảnh.
 * Null khi lịch chưa khớp với ảnh (cảng chưa kịp sửa lịch), hoặc ảnh không ghi gì để so.
 */
function changedTrips(notice, day) {
  if (!day || !day.ferries.length) return null;
  const time = f => f.depart.padStart(5, '0');
  const { trips, times } = notice;
  if (trips == null && !times.length) return null;
  if (trips != null && trips !== day.ferries.length) return null;
  if (times.length && !day.ferries.every(f => times.includes(time(f)))) return null;
  return [...day.ferries].sort((a, b) => time(a).localeCompare(time(b)));
}

/** Thông báo cấm tàu có áp dụng cho ngày dayIso không. */
function banCovers(notice, dayIso, todayIso) {
  if (!notice || notice.kind !== 'ban') return false;
  const start = notice.from || todayIso;
  if (dayIso < start) return false;
  if (notice.until && dayIso > notice.until) return false;
  return true;
}

/**
 * Lệnh cấm tàu nào đang có hiệu lực ("nhớ" lệnh cấm qua các lần lấy lịch).
 * - Cảng đang đăng thông báo cấm: dùng thông báo đó.
 * - Cảng đã gỡ ảnh nhưng hôm nay vẫn chưa có chuyến tàu nào: giữ lệnh cấm cũ
 *   (thông báo ghi "cho đến khi có thông báo mới").
 * - Gỡ lệnh cấm khi: cảng đăng thông báo chạy lại, hôm nay có chuyến tàu trở lại,
 *   hoặc đã qua ngày kết thúc ghi trong thông báo.
 * - Còn ảnh thông báo chưa đọc được thì chưa gỡ lệnh cấm chỉ vì thấy lịch chuyến.
 * - Trang đăng cả ảnh cấm lẫn ảnh chạy lại: tin nào áp dụng muộn hơn thì theo.
 */
function decideBan({ shownBan, shownResume, prevBan, hasTripsToday, hasUnread, todayIso, now }) {
  const resume = shownResume || null;
  const resumeWins =
    !!resume &&
    (!shownBan ||
      (resume.from && shownBan.from
        ? resume.from > shownBan.from
        : !!prevBan && prevBan.image === shownBan.image));
  if (resumeWins) return { ban: null, resume, source: '' };
  if (shownBan) {
    return {
      ban: {
        ...shownBan,
        first_seen: prevBan && prevBan.image === shownBan.image ? prevBan.first_seen : now,
        last_seen: now,
      },
      resume: null,
      source: 'shown',
    };
  }
  const ended = !!prevBan && !!prevBan.until && prevBan.until < todayIso;
  if (prevBan && !ended && (!hasTripsToday || hasUnread)) {
    return { ban: prevBan, resume: null, source: 'remembered' };
  }
  return { ban: null, resume: null, source: '' };
}

/**
 * Thông báo về tuyến tàu, còn hiệu lực, nhưng không hiểu được là cấm hay chạy lại
 * (thường vì máy đọc sai dòng chữ chính). Không được coi như không có gì.
 */
function isUnclear(text, notice, todayIso) {
  if (notice.kind !== 'other') return false;
  if (notice.from && notice.from < todayIso) return false;
  return /sa ky.{0,8}ly son|ly son.{0,8}sa ky|hanh khach/.test(plain(text));
}

/** Tăng số này khi đổi cách đọc, để ảnh đang đăng được đọc lại. */
const OCR_VERSION = 2;

/** Đọc chữ trong ảnh. Trả về null nếu máy chưa cài Tesseract hoặc đọc lỗi. */
function ocrImage(buffer) {
  const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'notice-')), 'notice.png');
  const read = image =>
    execFileSync('tesseract', [image, 'stdout', '-l', 'vie'], {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
      timeout: 60000,
    });
  try {
    fs.writeFileSync(file, buffer);
    const original = read(file);
    // Dòng chính hay là chữ vàng hoặc trắng trên nền đỏ, đọc thẳng thì sai.
    // Trong kênh màu xanh lá, nền đỏ thành đen nên chữ hiện rõ.
    try {
      const green = `${file}.green.png`;
      execFileSync('convert', [file, '-channel', 'G', '-separate', '-resize', '1400x', green], {
        stdio: 'ignore',
        timeout: 60000,
      });
      return `${read(green)}\n\n${original}`;
    } catch (e) {
      console.log(`  Không tách được màu ảnh (${e.code || e.message.split('\n')[0]}), dùng bản đọc thẳng`);
      return original;
    }
  } catch (e) {
    console.log(`  Không đọc được chữ trong ảnh (${e.code || e.message.split('\n')[0]})`);
    return null;
  } finally {
    fs.rmSync(path.dirname(file), { recursive: true, force: true });
  }
}

module.exports = { analyzeNotice, banCovers, changeActive, changedTrips, decideBan, isUnclear, ocrImage, OCR_VERSION, plain, fmt, fmtEn, summaryEn };
