// Đọc và hiểu thông báo của cảng Sa Kỳ (dạng ảnh trong cửa sổ bật lên trên
// cangsaky.com.vn), ví dụ: "Ngày 20/12/2026 KHÔNG XUẤT TÀU cho đến khi có thông báo mới".
//
// - ocrImage(): đọc chữ trong ảnh bằng Tesseract (tiếng Việt).
// - analyzeNotice(): phân loại thông báo: cấm/tạm dừng tàu, chạy lại, hay tin khác.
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

// Cụm từ báo tàu chạy lại: ưu tiên hơn BAN (vd. "sau thời gian tạm dừng, tàu hoạt động trở lại").
const RESUME_PATTERNS = [
  /(hoat dong|chay|khai thac|xuat ben|van tai) (tau )?tro lai/,
  /xuat tau (tro )?lai/,
  /cho phep (tau )?(xuat ben|hoat dong|chay)/,
  /(hoat dong|chay|khai thac) binh thuong/,
];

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

/**
 * @param {string} text  chữ đọc được từ ảnh thông báo
 * @param {string} todayIso  hôm nay theo giờ Việt Nam, dạng yyyy-mm-dd
 * @returns {{kind:'ban'|'resume'|'other', from:string|null, until:string|null,
 *            untilFurtherNotice:boolean, summary:string}}
 */
function analyzeNotice(text, todayIso) {
  const p = plain(text);
  const year = Number((todayIso || '').slice(0, 4)) || new Date().getFullYear();

  const isResume = RESUME_PATTERNS.some(r => r.test(p));
  const isBan = !isResume && BAN_PATTERNS.some(r => r.test(p));
  const kind = isResume ? 'resume' : isBan ? 'ban' : 'other';

  // "đến (hết) ngày 22/12/2026" = ngày kết thúc; ngày còn lại đầu tiên = ngày bắt đầu.
  let until = null;
  const untilMatch = p.match(/(den|toi) (het )?(ngay )?(\d{1,2})\s*[/.-]\s*(\d{1,2})(?:\s*[/.-]\s*(\d{4}))?/);
  if (untilMatch) until = toIso(untilMatch[4], untilMatch[5], untilMatch[6], year);

  let from = null;
  for (const m of p.matchAll(DATE_RE)) {
    const iso = toIso(m[1], m[2], m[3], year);
    if (iso && iso !== until) {
      from = iso;
      break;
    }
  }

  const untilFurtherNotice = /(co |den khi co |cho den khi co )?thong bao moi|thong bao tiep theo/.test(p) && !until;

  let summary = '';
  if (kind === 'ban') {
    summary = 'Cảng Sa Kỳ thông báo không xuất tàu';
    if (from) summary += ` từ ngày ${fmt(from)}`;
    if (until) summary += ` đến hết ngày ${fmt(until)}`;
    else if (untilFurtherNotice) summary += ', cho đến khi có thông báo mới';
  } else if (kind === 'resume') {
    summary = 'Cảng Sa Kỳ thông báo tàu chạy trở lại';
    if (from) summary += ` từ ngày ${fmt(from)}`;
  }
  return { kind, from, until, untilFurtherNotice, summary };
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
 */
function decideBan({ shownBan, shownResume, prevBan, hasTripsToday, todayIso, now }) {
  if (shownBan) {
    return {
      ban: {
        ...shownBan,
        first_seen: prevBan && prevBan.image === shownBan.image ? prevBan.first_seen : now,
        last_seen: now,
      },
      source: 'shown',
    };
  }
  if (prevBan && !shownResume && !hasTripsToday && !(prevBan.until && prevBan.until < todayIso)) {
    return { ban: prevBan, source: 'remembered' };
  }
  return { ban: null, source: '' };
}

/** Đọc chữ trong ảnh. Trả về null nếu máy chưa cài Tesseract hoặc đọc lỗi. */
function ocrImage(buffer) {
  const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'notice-')), 'notice.png');
  try {
    fs.writeFileSync(file, buffer);
    return execFileSync('tesseract', [file, 'stdout', '-l', 'vie'], {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
      timeout: 60000,
    });
  } catch (e) {
    console.log(`  Không đọc được chữ trong ảnh (${e.code || e.message.split('\n')[0]})`);
    return null;
  } finally {
    fs.rmSync(path.dirname(file), { recursive: true, force: true });
  }
}

module.exports = { analyzeNotice, banCovers, decideBan, ocrImage, plain, fmt };
