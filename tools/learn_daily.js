// Mỗi ngày đọc tin về Lý Sơn từ nguồn tin cậy, để trợ lý trong app có thêm điều mới mà trả lời.
//
// Chỉ giữ tên bài, ngày đăng, đường dẫn và tên nguồn. Không chép nội dung bài: khách muốn đọc
// thì bấm sang trang gốc. Không lấy được nguồn nào thì giữ nguyên tin cũ của nguồn đó.
//
// Chạy: node tools/learn_daily.js        ghi assets/data/news.json
//       node tools/learn_daily.js --dry  chỉ in số lượng, không ghi
const fs = require('fs');
const path = require('path');

const FILE = path.join(__dirname, '..', 'assets', 'data', 'news.json');
const PORTAL = 'https://lyson.quangngai.gov.vn';
const AGENT = 'island-news-reader/1.0';
const KEEP_DAYS = 400;
const KEEP_MAX = 60;

const NAMES = {
  portal: 'Trang thông tin đặc khu Lý Sơn',
  baovanhoa: 'Báo Văn Hóa',
  vnexpress: 'VnExpress',
};

const SOURCES = [
  { from: 'portal', read: readPortal, url: `${PORTAL}/danh-muc-cot-phai/tin-tuc/phat-trien-du-lich` },
  { from: 'portal', read: readPortal, url: `${PORTAL}/danh-muc-cot-phai/tin-tuc/van-hoa-nghe-thuat` },
  { from: 'portal', read: readPortal, url: `${PORTAL}/danh-muc-cot-phai/tin-tuc` },
  { from: 'portal', read: readPortalMedia, url: `${PORTAL}/tin-da-phuong-tien` },
  { from: 'baovanhoa', read: readBaoVanHoa, url: 'https://baovanhoa.vn/tag/ly-son.html' },
  { from: 'baovanhoa', read: readBaoVanHoa, url: 'https://baovanhoa.vn/tim-kiem?q=L%C3%BD+S%C6%A1n' },
  { from: 'baovanhoa', read: readRss, url: 'https://baovanhoa.vn/rss/du-lich.rss' },
  { from: 'vnexpress', read: readRss, url: 'https://vnexpress.net/rss/du-lich.rss' },
];

// --- Đọc chữ ---

const ENTITIES = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ', ndash: '–', mdash: '—', ldquo: '“', rdquo: '”', lsquo: '‘', rsquo: '’', hellip: '…' };
const decode = s => s
  .replace(/&#x([0-9a-f]+);/gi, (_, n) => String.fromCodePoint(parseInt(n, 16)))
  .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(Number(n)))
  .replace(/&([a-z]+);/gi, (m, n) => ENTITIES[n.toLowerCase()] ?? m);
const plain = s => decode(s.replace(/<!\[CDATA\[|\]\]>/g, '').replace(/<[^>]*>/g, '')).normalize('NFC').replace(/\s+/g, ' ').trim();
const fold = s => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase();

const PROPER = ['Lý Sơn', 'Quảng Ngãi', 'Sa Kỳ', 'Đông Sơn', 'An Vĩnh', 'An Hải', 'An Bình', 'Đảo Bé', 'Đảo Lớn', 'Bến Đình', 'Hoàng Sa', 'Trường Sa', 'Việt Nam', 'Đà Nẵng',
  'Tứ linh', 'Khao lề', 'Tết', 'Nguyên đán', 'Trung thu', 'Giáng sinh', 'Quốc khánh', 'Hùng Vương', 'Viettel', 'Starlink', 'Internet', 'Cross Island', 'Thới Lới', 'Giếng Tiền',
  'Tò Vò', 'Hang Câu', 'Mù Cu', 'Chùa Hang', 'Chùa Đục', 'Bính Ngọ', 'Đinh Mùi', 'Mậu Thân', 'SUP', 'UBND', 'HĐND', 'OCOP', 'UNESCO', 'III', 'II', 'IV', 'Starlink'];

/** "LÝ SƠN ĐÓN KHÁCH" thành "Lý Sơn đón khách". Tên viết thường thì giữ nguyên. */
function calmTitle(title) {
  const letters = title.replace(/[^\p{L}]/gu, '');
  const upper = letters.replace(/[^\p{Lu}]/gu, '').length;
  if (!letters || upper / letters.length < 0.6) return title;
  let t = title.toLowerCase();
  for (const name of PROPER) {
    t = t.replace(new RegExp(`(?<![\\p{L}])${name.toLowerCase()}(?![\\p{L}])`, 'gu'), name);
  }
  return t.replace(/\p{L}/u, c => c.toUpperCase()).replace(/([.!?|] +)(\p{L})/gu, (_, a, b) => a + b.toUpperCase());
}

const isoDay = (d, m, y) => `${y}-${String(m).padStart(2, '0')}-${String(d).padStart(2, '0')}`;
/** Ngày theo giờ Việt Nam. */
const vnDay = date => new Date(date.getTime() + 7 * 3600e3).toISOString().slice(0, 10);

// --- Từng nguồn ---

function readPortal(html) {
  const out = [];
  const re = /class="article-date">[\s\S]{0,200}?(\d{1,2})\/(\d{1,2})\/(\d{4})[\s\S]{0,400}?class="article-title[^"]*"\s+href="([^"]+)"\s+title="([^"]*)"/g;
  for (const m of html.matchAll(re)) out.push({ date: isoDay(m[1], m[2], m[3]), url: PORTAL + m[4], title: plain(m[5]) });
  return out;
}

/** Mục "Tin đa phương tiện" không ghi ngày, lấy theo ngày tải ảnh của bài. */
function readPortalMedia(html) {
  const out = [];
  const re = /href="(\/tin-da-phuong-tien\/[^"]+\.html)"\s+title="([^"]*)"[^>]*>\s*<img[^>]*\/upload\/\d+\/(\d{4})(\d{2})(\d{2})\//g;
  for (const m of html.matchAll(re)) out.push({ date: isoDay(+m[5], +m[4], m[3]), url: PORTAL + m[1], title: plain(m[2]) });
  return out;
}

function readBaoVanHoa(html) {
  const out = [];
  for (const block of html.split(/<article/).slice(1)) {
    const date = /<time datetime="(\d{4}-\d{2}-\d{2})/.exec(block);
    const link = /<h[23][^>]*>\s*<a[^>]*href="([^"]+)"[^>]*>([\s\S]*?)<\/a>/.exec(block);
    const sapo = /card__sapo[^>]*>([\s\S]*?)<\/p>/.exec(block);
    if (!date || !link) continue;
    out.push({ date: date[1], url: new URL(decode(link[1]), 'https://baovanhoa.vn').href, title: plain(link[2]), more: sapo ? plain(sapo[1]) : '' });
  }
  return out;
}

function readRss(xml) {
  const out = [];
  for (const block of xml.split(/<item>/).slice(1)) {
    const tag = name => plain((new RegExp(`<${name}>([\\s\\S]*?)</${name}>`).exec(block) || [])[1] || '');
    const at = new Date(tag('pubDate'));
    if (Number.isNaN(at.getTime())) continue;
    out.push({ date: vnDay(at), url: tag('link'), title: tag('title'), more: tag('description') });
  }
  return out;
}

// --- Chọn tin có ích cho khách ---

/** Chuyện nội bộ cơ quan, khách không cần. Xét trước. */
const INSIDE = new RegExp([
  'hdnd', 'hoi dong nhan dan', 'dang uy', 'dang bo', 'chi bo', 'nhan thuc ve dang', 'dan tin', 'mttq', 'bau cu', 'cu tri', 'ung cu', 'quoc phong', 'nghia vu quan su', 'nhap ngu', 'luc luong vu trang',
  'dai hoi', 'hoi nghi ban', 'hoi nghi bao cao', 'tong ket cong tac', 'tong ket nhiem vu', 'tong ket tinh hinh', 'so ket', 'phien thuong ky', 'ky hop', 'tiep xuc', 'tham,', 'chuc mung cac', 'tham hoi', 'tang qua', 'trao qua',
  'khuyen hoc', 'hoc bong', 'hoc sinh', 'vay von', 'bao hiem', 'can bo', 'bien che', 'quan triet', 'hoc tap va lam theo', 'bi mat nha nuoc', 'ho tich', 'tu phap', 'trong do tuoi', 'gia dinh van hoa',
  'chao co', 'khai giang', 'truong hoc', 'truong thpt', 'mo ma', 'than nhan', 'liet si', 'doan vien', 'phu nu', 'iuu', 'lam viec voi', 'thanh lap', 'kien toan', 'an ninh to quoc', 'phap luat', 'tham nhung', 'hoa hau', 'dorii', 'ao tam',
  'ra quan', 'lan chiem', 'chu tich', 'hop trien khai', 'cuoc hop', 'giam sat cong tac', 'doi thoai', 'nghi quyet', 'an ninh, trat tu', 'dong hanh cung ngu dan', 'non song', 'rac thai nong nghiep',
].map(w => w.replace(/[,]/g, '\\,')).join('|'));

const TOPICS = [
  // Điều khách phải biết trước khi đi.
  ['alert', /tam dung|tam dong|tam ngung|dong cua|mo cua (?:lai|tro lai)|cam (?:tau|bien|leo|tam|khach)|khong xuat tau|sat lo|da lo|lo da|ngap|mua lu|lu lut|bao so|con bao|ap thap|nguy hiem|canh bao|duoi nuoc|mac ket|ngo doc|mat dien|cat dien|thieu nuoc/],
  ['event', /le hoi|dua thuyen|khao le|su kien|giai (?:boi|chay|viet da|dua|marathon)|boi vuot bien|half marathon|cheo sup|phao hoa|khai mac|trien lam|trung bay|hoi dua|tuan le|don tet|vui xuan|hoi xuan|don nam moi|cuoc thi|dem nhac|bieu dien/],
  ['visit', /du lich|du khach|luot khach|don khach|khach quoc te|tau cao toc|ca no|ben dinh|sa ky|san ho|ca heo|ran bien|bai bien|bien dao|di san|di tich|danh thang|bao tang|nha co|homestay|nghi duong|luu tru|am thuc|dac san|hanh|toi |toi$|rong bien|ocop|bich hoa|nui lua|rung|giao thong|duong |cho dem|pho di bo|internet|starlink|nuoc sinh hoat|cap nuoc|do thi loai|an toan thuc pham|long, le duong|moi truong bien|lang nghe|nghe bien|ngu dan/],
];

/** Chủ đề của bài, null khi khách không cần. */
function topicOf(title) {
  const t = fold(title);
  if (INSIDE.test(t)) return null;
  return TOPICS.find(([, re]) => re.test(t))?.[0] ?? null;
}

const SAFE_HOSTS = new Set(['lyson.quangngai.gov.vn', 'baovanhoa.vn', 'vnexpress.net']);
function safeUrl(url) {
  try {
    const u = new URL(url);
    return u.protocol === 'https:' && SAFE_HOSTS.has(u.hostname) && !u.username ? u.href : null;
  } catch {
    return null;
  }
}

/** Lọc một nguồn. Báo viết về nhiều nơi nên tên bài phải nhắc tới Lý Sơn. */
function pick(raw, from) {
  const out = [];
  for (const r of raw) {
    const url = safeUrl(r.url);
    const title = calmTitle(r.title).replace(/\s*\.$/, '');
    if (!url || title.length < 12 || title.length > 220 || !/^\d{4}-\d{2}-\d{2}$/.test(r.date)) continue;
    if (from !== 'portal' && !/lý\s+sơn/i.test(r.title)) continue;
    const topic = topicOf(title);
    if (topic) out.push({ title, url, date: r.date, source: NAMES[from], topic });
  }
  return out;
}

const key = title => fold(title).replace(/[^a-z0-9]+/g, '');

/** Gộp tin mới với tin đã có: bỏ bài trùng, bài quá cũ, mới nhất đứng đầu. */
function merge(old, fresh, today) {
  const oldest = new Date(Date.parse(today) - KEEP_DAYS * 864e5).toISOString().slice(0, 10);
  const urls = new Set(), titles = new Set();
  return [...fresh, ...old]
    .filter(i => i.date >= oldest && i.date <= today && safeUrl(i.url))
    .sort((a, b) => b.date.localeCompare(a.date))
    .filter(i => !urls.has(i.url) && !titles.has(key(i.title)) && urls.add(i.url) && titles.add(key(i.title)))
    .slice(0, KEEP_MAX);
}

async function get(url) {
  const r = await fetch(url, { headers: { 'user-agent': AGENT, accept: 'text/html,application/rss+xml,application/xml' }, signal: AbortSignal.timeout(25000) });
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  return r.text();
}

async function main() {
  const today = vnDay(new Date());
  let old = { items: [] };
  try {
    old = JSON.parse(fs.readFileSync(FILE, 'utf8'));
  } catch {}
  const fresh = [];
  let ok = 0;
  for (const s of SOURCES) {
    try {
      const raw = s.read(await get(s.url));
      const kept = pick(raw, s.from);
      fresh.push(...kept);
      if (raw.length) ok++;
      console.log(`${new URL(s.url).hostname}: đọc ${raw.length} bài, giữ ${kept.length}`);
    } catch (e) {
      console.log(`${new URL(s.url).hostname}: không đọc được (${e.message})`);
    }
    await new Promise(r => setTimeout(r, 1500));
  }
  if (!ok) {
    console.log('Không đọc được nguồn nào, giữ nguyên tin cũ.');
    process.exitCode = 1;
    return;
  }
  const items = merge(old.items ?? [], fresh, today);
  const before = new Set((old.items ?? []).map(i => i.url));
  console.log(`Có ${items.length} tin, ${items.filter(i => !before.has(i.url)).length} tin mới.`);
  if (process.argv.includes('--dry')) return;
  fs.writeFileSync(FILE, `${JSON.stringify({ checked_at: new Date().toISOString(), items }, null, 1)}\n`);
}

if (require.main === module) main();

module.exports = { readPortal, readPortalMedia, readBaoVanHoa, readRss, calmTitle, topicOf, pick, merge, safeUrl };
