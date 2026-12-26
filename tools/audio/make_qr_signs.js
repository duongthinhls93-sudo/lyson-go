// Tạo bảng QR để in (A4, mỗi điểm một trang) từ danh sách bài nghe.
// Cách dùng: node tools/audio/make_qr_signs.js [mã điểm ...]   (cần gói qrcode và playwright)
// Bỏ trống thì làm mọi điểm, xếp theo thứ tự trong app.
const fs = require('fs'), path = require('path');
const QR = require('qrcode');
const { chromium } = require('playwright');
const root = path.join(__dirname, '..', '..');
const read = (f) => fs.readFileSync(path.join(root, f), 'utf8');
const base = /listenBaseUrl = '([^']+)'/.exec(read('lib/features/listen/data/audio_guides.dart'))[1];
const sights = ['sights', 'sights_nature', 'sights_history', 'sights_temples']
  .map((f) => read(`lib/features/sights/data/${f}.dart`)).join('\n');
// Câu chuyện (story_...) nghe ở đâu cũng được nên không in bảng.
const ids = Object.keys(JSON.parse(read('tools/audio/scripts.json'))).filter((id) => id.startsWith('sight_'))
  .filter((id) => process.argv.length < 3 || process.argv.includes(id));
const english = JSON.parse(read('tools/audio/scripts_en.json'));
const b64 = (f) => fs.readFileSync(path.join(root, f)).toString('base64');
const font = (w, n) => `@font-face{font-family:V;font-weight:${w};src:url(data:font/ttf;base64,${b64(`assets/fonts/BeVietnamPro-${n}.ttf`)})}`;
(async () => {
  const pages = await Promise.all(ids.map(async (id) => {
    const name = new RegExp(`id: '${id}',\\s*name: (?:'([^']+)'|"([^"]+)")`).exec(sights).slice(1).find(Boolean);
    const svg = await QR.toString(base + id, { type: 'svg', errorCorrectionLevel: 'M', margin: 4 });
    return `<section><img src="data:image/webp;base64,${b64('assets/brand/logo.webp')}"><h1>${name}</h1>
      <p class="en">${english[id].title}</p>
      <p class="lead">Quét mã để nghe thuyết minh<br><span>Scan to listen in English</span></p><div class="qr">${svg}</div>
      <p class="how">Mở app Lý Sơn Go, bấm nút quét ở ô tìm kiếm,<br>rồi đưa mã này vào khung.<br><span>In the Lý Sơn Go app, tap the scan button and point at this code.</span></p>
      <p class="foot">Chưa có app? Quét mã bằng Máy ảnh của điện thoại để mở Lý Sơn Go. Cần có mạng.<br>No app yet? Scan with your phone camera to open Lý Sơn Go. Internet needed.</p></section>`;
  }));
  const html = `<meta charset="utf-8"><style>${font(400, 'Regular')}${font(700, 'Bold')}
    @page{size:A4;margin:0}*{margin:0;box-sizing:border-box}body{font-family:V;color:#1C2321;text-align:center}
    section{height:297mm;padding:16mm 18mm 14mm;display:flex;flex-direction:column;align-items:center;break-after:page;overflow:hidden}
    section:last-child{break-after:auto}img{height:34mm}h1{font-size:40pt;line-height:1.2;text-wrap:balance;margin-top:3mm;color:#006E6F}
    .en{font-size:18pt;color:#5B6461}.lead{font-size:22pt;line-height:1.35;font-weight:700;margin-top:3mm}.lead span{font-size:18pt;color:#006E6F}.qr{width:126mm;height:126mm;margin-top:3mm}.qr svg{width:100%;height:100%;display:block}
    .how{font-size:16pt;line-height:1.45;margin-top:3mm}.how span{font-size:13pt;color:#5B6461}.foot{font-size:12pt;text-wrap:balance;color:#5B6461;margin-top:auto}</style>${pages.join('')}`;
  const b = await chromium.launch();
  const p = await b.newPage();
  await p.setContent(html);
  await p.evaluate(() => document.fonts.ready);
  await p.pdf({ path: path.join(root, 'docs/bang-qr/bang-qr-thuyet-minh.pdf'), preferCSSPageSize: true, printBackground: true });
  await b.close();
})();
