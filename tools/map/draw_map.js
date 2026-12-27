// Bước 2 của việc vẽ bản đồ: vẽ map_data.json thành từng mảnh hình, dùng màu và phông chữ của app.
//   node tools/map/draw_map.js <thư mục tạm> [mức phóng to ...]
// Mỗi mảnh 512 × 512 điểm ảnh, hiện trong ô 256 nên nét trên điện thoại.
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const tmp = path.resolve(process.argv[2]);
const zooms = process.argv.slice(3).map(Number);
const ZOOMS = zooms.length ? zooms : [12, 13, 14, 15, 16, 17];
const FONTS = path.join(__dirname, '../../assets/fonts');

// Chạy trong trình duyệt.
function setup(data) {
  const C = {
    sea: '#B9DFE3', reef: '#CDE9E7', shore: '#8CC3C9', land: '#F5F1E6', town: '#EDE6D8', farm: '#E3EDC6', forest: '#C3DDB2',
    grave: '#DCE3D3', park: '#CFE5B9', plaza: '#F0E4CC', pond: '#9CCFD8', stone: '#D5CDBE', stoneLine: '#B9AF9D', pier: '#E9E2D3',
    house: '#DDD2BF', houseLine: '#CBBDA5', road: '#FFFFFF', roadLine: '#D8CBB2', major: '#FFE7AE', majorLine: '#DDBB72',
    track: '#C2A67A', foot: '#CFA184', ferry: '#3E9199', tree: '#8DBB79', ditch: '#93C6D0',
  };
  const T = 512;
  const Z = { a: data.area, l: data.line };
  const paths = {};
  let z = 0, W = 1, ox = 0, oy = 0, placed = [];
  // Trừ gốc của đảo trước khi vẽ: toạ độ hàng chục triệu điểm ảnh bị trình duyệt làm tròn, nét vẽ sẽ lệch.
  const pt = (p) => [p[0] * W - ox * T, p[1] * W - oy * T];
  // Số theo từng mức phóng to, tính bằng điểm ảnh trên điện thoại; hình vẽ gấp đôi.
  const at = (list) => 2 * list[z - 12];

  function shape(rings) {
    const p = new Path2D();
    for (const r of rings) { r.forEach((c, i) => { const [x, y] = pt(c); i ? p.lineTo(x, y) : p.moveTo(x, y); }); }
    return p;
  }
  function build() {
    for (const k in Z.a) { const p = new Path2D(); for (const poly of Z.a[k]) p.addPath(shape(poly)); paths[k] = p; }
    for (const k in Z.l) { const p = new Path2D(); for (const r of Z.l[k]) p.addPath(shape([r])); paths[k] = p; }
  }

  function draw(g) {
    const fill = (k, c) => { g.fillStyle = c; g.fill(paths[k], 'evenodd'); };
    const line = (k, c, w, dash = [], cap = 'round') => {
      if (!w) return;
      g.strokeStyle = c; g.lineWidth = w; g.lineCap = cap; g.lineJoin = 'round'; g.setLineDash(dash); g.stroke(paths[k]); g.setLineDash([]);
    };
    // Mép nước nông mềm quanh đảo, rồi rạn san hô.
    line('land', C.reef, at([5, 8, 12, 18, 26, 40]));
    fill('reef', C.reef);
    line('ferry', C.ferry, at([1, 1.1, 1.2, 1.4, 1.6, 1.8]), [at([4, 5, 6, 7, 8, 9]), at([4, 5, 6, 7, 8, 9])], 'butt');
    fill('stone', C.stone); line('stone', C.stoneLine, at([0, 0, 0.4, 0.6, 0.7, 0.8]));
    fill('land', C.land);
    g.save(); g.clip(paths.land, 'evenodd');
    fill('farm', C.farm); fill('town', C.town); fill('forest', C.forest); fill('grave', C.grave); fill('park', C.park); fill('plaza', C.plaza);
    g.restore();
    line('land', C.shore, at([0.8, 0.9, 1, 1.2, 1.4, 1.6]));
    fill('pond', C.pond); line('pond', C.shore, at([0, 0.4, 0.5, 0.7, 0.8, 1]));
    line('ditch', C.ditch, at([0, 0, 0.6, 0.9, 1.3, 2]));
    fill('pier', C.pier); line('pier', C.stoneLine, at([0, 0, 0.4, 0.6, 0.7, 0.8]));
    if (z >= 15) { fill('house', C.house); line('house', C.houseLine, at([0, 0, 0, 0.35, 0.5, 0.7])); }
    line('foot', C.foot, at([0, 0, 0, 0.8, 1.1, 1.4]), [at([0, 0, 0, 2, 2.5, 3]), at([0, 0, 0, 2.4, 3, 3.6])], 'butt');
    line('track', C.track, at([0, 0, 0.6, 1, 1.4, 1.9]), [at([0, 0, 3, 4, 6, 8]), at([0, 0, 2, 2.6, 3.4, 4])], 'butt');
    const minor = [0.5, 1, 1.7, 3, 5, 8], major = [1.2, 2, 3.2, 5, 7.5, 12], edge = [0.5, 0.7, 0.9, 1.2, 1.5, 1.8];
    line('minor', C.roadLine, at(minor) + at(edge)); line('major', C.majorLine, at(major) + at(edge));
    line('minor', C.road, at(minor)); line('major', C.major, at(major));
    if (z >= 16) { g.fillStyle = C.tree; for (const t of data.tree) { const [x, y] = pt(t); g.beginPath(); g.arc(x, y, at([0, 0, 0, 0, 2.2, 3.4]), 0, 7); g.fill(); } }
    for (const p of placed) p.draw(g);
  }

  // ---- Chữ: xếp một lần cho cả mức phóng to, chữ quan trọng trước, không đè nhau.
  const STYLE = {
    island: { from: 12, to: 13, size: [13, 15, 0, 0, 0, 0], weight: 700, color: '#073D42', order: 0 },
    village: { from: 14, to: 17, size: [0, 0, 12, 13, 14, 15], weight: 600, color: '#4A443A', order: 1 },
    water: { from: 15, to: 17, size: [0, 0, 0, 10.5, 11.5, 12.5], weight: 500, color: '#1F6A75', order: 3 },
    sea: { from: 15, to: 17, size: [0, 0, 0, 10.5, 11.5, 12.5], weight: 500, color: '#1F6A75', order: 4 },
    spot: { from: 16, to: 17, size: [0, 0, 0, 0, 11, 12], weight: 500, color: '#5A5348', order: 5 },
  };
  const m = document.createElement('canvas').getContext('2d');
  const font = (s, size) => `${s.weight} ${size * 2}px BeVN`;
  function wrap(text, max) {
    const out = ['']; for (const w of text.split(' ')) { const t = out.at(-1) ? out.at(-1) + ' ' + w : w; if (m.measureText(t).width > max && out.at(-1)) out.push(w); else out[out.length - 1] = t; }
    return out;
  }
  function place() {
    placed = []; const boxes = [];
    const free = (b) => boxes.every((o) => b[0] > o[2] || b[2] < o[0] || b[1] > o[3] || b[3] < o[1]);
    for (const l of [...data.label].sort((a, b) => STYLE[a.kind].order - STYLE[b.kind].order)) {
      const s = STYLE[l.kind]; if (z < s.from || z > s.to) continue;
      const size = s.size[z - 12]; m.font = font(s, size);
      const lines = wrap(l.text, l.kind === 'island' ? 1e9 : 2 * 110), lh = size * 2 * 1.2, w = Math.max(...lines.map((t) => m.measureText(t).width)), h = lh * lines.length;
      let [x, y] = pt(l.at); y -= 2 * (l.up || 0); const top = y - h / 2;
      const b = [x - w / 2 - 8, top - 4, x + w / 2 + 8, top + h + 4]; if (!free(b)) { (window.lost ||= []).push(`${z} ${l.text}`); continue; } boxes.push(b);
      placed.push({ box: b, draw(g) {
        g.font = font(s, size); g.textAlign = 'center'; g.textBaseline = 'middle'; g.lineJoin = 'round'; g.lineWidth = 6; g.fillStyle = s.color;
        g.strokeStyle = ['sea', 'water', 'island'].includes(l.kind) ? 'rgba(225,243,244,.9)' : 'rgba(255,253,247,.92)';
        lines.forEach((t, i) => { const ty = top + lh * (i + 0.5); g.strokeText(t, x, ty); g.fillText(t, x, ty); });
      } });
    }
    // Tên đường chạy dọc theo đường.
    if (z >= 16) for (const r of data.road) {
      const size = z === 16 ? 9.5 : 11; m.font = `500 ${size * 2}px BeVN`; const w = m.measureText(r.text).width, p = r.line.map(pt);
      let best = null; for (let i = 1; i < p.length; i++) { const d = Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]); if (d > w + 20 && (!best || d > best.d)) best = { d, a: p[i - 1], b: p[i] }; }
      if (!best) continue;
      const x = (best.a[0] + best.b[0]) / 2, y = (best.a[1] + best.b[1]) / 2; let t = Math.atan2(best.b[1] - best.a[1], best.b[0] - best.a[0]); if (Math.abs(t) > Math.PI / 2) t += Math.PI;
      const hw = Math.abs(Math.cos(t)) * w / 2 + 14, hh = Math.abs(Math.sin(t)) * w / 2 + 14, bx = [x - hw - 200, y - hh - 200, x + hw + 200, y + hh + 200]; if (!free(bx)) continue; boxes.push(bx);
      placed.push({ box: bx, draw(g) { g.save(); g.translate(x, y); g.rotate(t); g.font = `500 ${size * 2}px BeVN`; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillStyle = '#6B4F16'; g.fillText(r.text, 0, 1); g.restore(); } });
    }
  }

  window.zoomTo = (v, x, y) => { z = v; W = T * 2 ** z; ox = x; oy = y; build(); place(); };
  const cv = document.createElement('canvas'); const N = 4; cv.width = cv.height = T * N; const g = cv.getContext('2d', { willReadFrequently: true });
  const one = document.createElement('canvas'); one.width = one.height = T; const h = one.getContext('2d');
  // Vẽ một ô 4 × 4 mảnh, trả về các mảnh có nội dung (mảnh toàn biển thì bỏ, app tự tô màu biển).
  window.block = async (bx, by) => {
    g.setTransform(1, 0, 0, 1, 0, 0); g.fillStyle = C.sea; g.fillRect(0, 0, cv.width, cv.height); g.setTransform(1, 0, 0, 1, (ox - bx) * T, (oy - by) * T); draw(g);
    const out = [], sea = [1, 3, 5].map((i) => parseInt(C.sea.slice(i, i + 2), 16));
    for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) {
      const d = g.getImageData(i * T, j * T, T, T).data; let any = false;
      for (let k = 0; k < d.length; k += 4) if (d[k] !== sea[0] || d[k + 1] !== sea[1] || d[k + 2] !== sea[2]) { any = true; break; }
      if (!any) continue;
      h.drawImage(cv, i * T, j * T, T, T, 0, 0, T, T);
      const u = one.toDataURL('image/png'); out.push([bx + i, by + j, u.slice(u.indexOf(',') + 1)]);
    }
    return out;
  };
}

(async () => {
  const data = JSON.parse(fs.readFileSync(path.join(tmp, 'map_data.json')));
  const b = await chromium.launch();
  // Mức xa vẽ rộng ra biển để thấy tuyến tàu; mức gần chỉ quanh hai đảo.
  const area = (z) => (z <= 14 ? [108.97, 15.26, 109.20, 15.47] : [109.045, 15.335, 109.175, 15.455]);
  const tx = (lon, z) => Math.floor((lon + 180) / 360 * 2 ** z);
  const ty = (lat, z) => { const r = lat * Math.PI / 180; return Math.floor((1 - Math.log(Math.tan(r) + 1 / Math.cos(r)) / Math.PI) / 2 * 2 ** z); };
  const jobs = [];
  for (const z of ZOOMS) {
    fs.rmSync(path.join(tmp, 'png', String(z)), { recursive: true, force: true }); fs.mkdirSync(path.join(tmp, 'png', String(z)), { recursive: true });
    const [W, S, E, N] = area(z);
    for (let x = tx(W, z); x <= tx(E, z); x += 4) for (let y = ty(N, z); y <= ty(S, z); y += 4) jobs.push([z, x, y]);
  }
  const count = {}, lost = new Set();
  await Promise.all([0, 1, 2, 3].map(async () => {
    const p = await b.newPage(); p.on('pageerror', (e) => { console.error(String(e)); process.exit(1); });
    const face = ['Medium:500', 'SemiBold:600', 'Bold:700'].map((f) => { const [n, w] = f.split(':'); return `@font-face{font-family:BeVN;font-weight:${w};src:url(data:font/ttf;base64,${fs.readFileSync(`${FONTS}/BeVietnamPro-${n}.ttf`).toString('base64')})}`; }).join('');
    await p.setContent(`<style>${face}</style>`); await p.evaluate(() => Promise.all([500, 600, 700].map((w) => document.fonts.load(`${w} 20px BeVN`, 'Đảo Bé'))));
    await p.evaluate(setup, data); let now = 0;
    for (let j; (j = jobs.shift());) {
      if (j[0] !== now) for (const t of await p.evaluate(([z, x, y]) => { window.lost = []; window.zoomTo(z, x, y); return window.lost; }, [(now = j[0]), tx(area(now)[0], now), ty(area(now)[3], now)])) lost.add(t);
      for (const [x, y, s] of await p.evaluate(([x, y]) => window.block(x, y), j.slice(1))) { fs.writeFileSync(path.join(tmp, 'png', String(j[0]), `${x}_${y}.png`), Buffer.from(s, 'base64')); count[j[0]] = (count[j[0]] || 0) + 1; }
    }
  }));
  await b.close(); console.log(count, lost.size ? 'chữ không đủ chỗ: ' + [...lost].join(', ') : '');
})();
