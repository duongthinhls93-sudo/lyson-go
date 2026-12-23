// Tạo bảng QR để in (A4, mỗi điểm một trang) từ danh sách bài nghe.
// Cách dùng: node tools/audio/make_qr_signs.js   (cần gói qrcode và playwright)
const fs = require('fs'), path = require('path');
const QR = require('qrcode');
const { chromium } = require('playwright');
const root = path.join(__dirname, '..', '..');
const read = (f) => fs.readFileSync(path.join(root, f), 'utf8');
const base = /listenBaseUrl = '([^']+)'/.exec(read('lib/features/listen/data/audio_guides.dart'))[1];
const sights = read('lib/features/sights/data/sights.dart');
// Câu chuyện (story_...) nghe ở đâu cũng được nên không in bảng.
const ids = Object.keys(JSON.parse(read('tools/audio/scripts.json'))).filter((id) => id.startsWith('sight_'));
const b64 = (f) => fs.readFileSync(path.join(root, f)).toString('base64');
const font = (w, n) => `@font-face{font-family:V;font-weight:${w};src:url(data:font/ttf;base64,${b64(`assets/fonts/BeVietnamPro-${n}.ttf`)})}`;
(async () => {
  const pages = await Promise.all(ids.map(async (id) => {
    const name = new RegExp(`id: '${id}',\\s*name: '([^']+)'`).exec(sights)[1];
    const svg = await QR.toString(base + id, { type: 'svg', errorCorrectionLevel: 'M', margin: 4 });
    return `<section><img src="data:image/webp;base64,${b64('assets/brand/logo.webp')}"><h1>${name}</h1>
      <p class="lead">Quét mã để nghe thuyết minh</p><div class="qr">${svg}</div>
      <p class="how">Mở app Lý Sơn Go, bấm nút quét ở ô tìm kiếm,<br>rồi đưa mã này vào khung.</p>
      <p class="foot">Chưa có app? Quét mã bằng Máy ảnh của điện thoại để mở Lý Sơn Go. Cần có mạng để nghe.</p></section>`;
  }));
  const html = `<meta charset="utf-8"><style>${font(400, 'Regular')}${font(700, 'Bold')}
    @page{size:A4;margin:0}*{margin:0;box-sizing:border-box}body{font-family:V;color:#1C2321;text-align:center}
    section{height:297mm;padding:16mm 18mm 14mm;display:flex;flex-direction:column;align-items:center;break-after:page;overflow:hidden}
    section:last-child{break-after:auto}img{height:42mm}h1{font-size:42pt;line-height:1.2;margin-top:4mm;color:#006E6F}
    .lead{font-size:22pt;font-weight:700;margin-top:3mm}.qr{width:140mm;height:140mm;margin-top:4mm}.qr svg{width:100%;height:100%;display:block}
    .how{font-size:17pt;line-height:1.5;margin-top:3mm}.foot{font-size:12pt;color:#5B6461;margin-top:auto}</style>${pages.join('')}`;
  const b = await chromium.launch();
  const p = await b.newPage();
  await p.setContent(html);
  await p.evaluate(() => document.fonts.ready);
  await p.pdf({ path: path.join(root, 'docs/bang-qr/bang-qr-thuyet-minh.pdf'), preferCSSPageSize: true, printBackground: true });
  await b.close();
})();
