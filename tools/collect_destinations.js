#!/usr/bin/env node
// Thu thập ẢNH CÓ GIẤY PHÉP TỰ DO (Wikimedia Commons) và THÔNG TIN THAM KHẢO
// (Wikipedia) cho các điểm đến ở Lý Sơn. Kết quả chỉ là "ứng viên": người
// (hoặc AI) duyệt lại rồi mới đưa ảnh vào app, kèm tên tác giả và giấy phép.
//
//   node tools/collect_destinations.js [thư-mục-kết-quả]
//
// Ghi destinations_research.json và thumbs/*.jpg (ảnh xem trước 960px của các
// ảnh có liên quan tới Lý Sơn) vào thư mục kết quả.
//
// Hỏi chậm (1 yêu cầu/giây) theo quy định của Wikimedia.

const fs = require('fs');

const UA = 'LysonGoApp/1.0 (https://github.com/duongthinhls93-sudo/lyson-go; destination photo research)';
const FREE = /^(cc0|cc[- ]by(-sa)?([- ][0-9.]+)?|public domain|pd|attribution|fal)/i;

// Mỗi điểm đến: từ khoá tìm ảnh, bài Wikipedia nên đọc.
const DESTINATIONS = [
  { id: 'sight_daobe', name: 'Đảo Bé', search: ['Đảo Bé Lý Sơn', 'An Binh island Ly Son', 'Be island Ly Son'], wiki: ['vi:Đảo Bé (Lý Sơn)', 'vi:An Bình (xã)'] },
  { id: 'sight_tovo', name: 'Cổng Tò Vò', search: ['Cổng Tò Vò', 'To Vo gate Ly Son', 'Ly Son arch'], wiki: ['vi:Cổng Tò Vò'] },
  { id: 'sight_thoiloi', name: 'Đỉnh Thới Lới', search: ['Thới Lới', 'Thoi Loi Ly Son', 'Ly Son crater'], wiki: ['vi:Núi Thới Lới'] },
  { id: 'sight_chuahang', name: 'Chùa Hang', search: ['Chùa Hang Lý Sơn', 'Hang pagoda Ly Son', 'Thien Khong Thach Tu'], wiki: ['vi:Chùa Hang (Lý Sơn)'] },
  { id: 'sight_hangcau', name: 'Hang Câu', search: ['Hang Câu Lý Sơn', 'Hang Cau Ly Son'], wiki: ['vi:Hang Câu'] },
  { id: 'sight_giengtien', name: 'Núi Giếng Tiền', search: ['Giếng Tiền Lý Sơn', 'Gieng Tien Ly Son'], wiki: ['vi:Núi Giếng Tiền'] },
  { id: 'sight_amlinh', name: 'Âm Linh Tự', search: ['Âm Linh Tự Lý Sơn', 'Am Linh Tu Ly Son'], wiki: ['vi:Âm Linh tự'] },
  { id: 'sight_baotang', name: 'Nhà trưng bày Hải đội Hoàng Sa', search: ['Hải đội Hoàng Sa Lý Sơn', 'Hoang Sa flotilla museum Ly Son'], wiki: ['vi:Hải đội Hoàng Sa'] },
  { id: 'sight_dinhanvinh', name: 'Đình làng An Vĩnh', search: ['Đình làng An Vĩnh', 'An Vinh communal house Ly Son'], wiki: ['vi:Đình làng An Vĩnh'] },
  { id: 'sight_toi', name: 'Ruộng tỏi Lý Sơn', search: ['tỏi Lý Sơn', 'Ly Son garlic field'], wiki: ['vi:Tỏi Lý Sơn'] },
  { id: 'island', name: 'Đảo Lý Sơn (chung)', search: ['Lý Sơn', 'Ly Son island', 'Ly Son Quang Ngai'], wiki: ['vi:Lý Sơn', 'vi:Đảo Lý Sơn', 'en:Lý Sơn Island'] },
];
const ROOT_CATEGORIES = ['Category:Ly Son', 'Category:Ly Son Islands', 'Category:Lý Sơn Island', 'Category:Lý Sơn District'];

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let last = 0;
async function api(host, params) {
  const url = `https://${host}/w/api.php?` + new URLSearchParams({ format: 'json', maxlag: '5', ...params });
  for (let i = 0; i < 6; i++) {
    const wait = last + 1100 - Date.now();
    if (wait > 0) await sleep(wait);
    last = Date.now();
    try {
      const r = await fetch(url, { headers: { 'User-Agent': UA } });
      if (r.status === 429 || r.status >= 500) { await sleep(5000 * (i + 1)); continue; }
      const d = await r.json();
      if (d.error && /busy|maxlag/i.test(d.error.code + d.error.info)) { await sleep(5000 * (i + 1)); continue; }
      return d;
    } catch (e) {
      await sleep(3000 * (i + 1));
    }
  }
  console.error('  bỏ qua (không hỏi được):', url);
  return null;
}

async function catMembers(cat, type) {
  const out = [];
  let cont = {};
  for (;;) {
    const d = await api('commons.wikimedia.org', { action: 'query', list: 'categorymembers', cmtitle: cat, cmtype: type, cmlimit: '500', ...cont });
    if (!d || !d.query) return out;
    out.push(...d.query.categorymembers.map((m) => m.title));
    if (!d.continue) return out;
    cont = { cmcontinue: d.continue.cmcontinue };
  }
}

const strip = (h) => String(h || '').replace(/<[^>]+>/g, '').replace(/\s+/g, ' ').trim();

async function main() {
  const outDir = process.argv[2] || 'research_out';
  fs.mkdirSync(`${outDir}/thumbs`, { recursive: true });
  const outFile = `${outDir}/destinations_research.json`;
  const files = new Map(); // title -> {cats:Set, queries:Set}
  const add = (t, k, v) => { if (!files.has(t)) files.set(t, { cats: new Set(), queries: new Set() }); files.get(t)[k].add(v); };

  // 1) Duyệt cây danh mục Lý Sơn (sâu 3 cấp)
  const seen = new Set();
  const queue = ROOT_CATEGORIES.map((c) => [c, 0]);
  while (queue.length) {
    const [cat, depth] = queue.shift();
    if (seen.has(cat)) continue;
    seen.add(cat);
    for (const f of await catMembers(cat, 'file')) add(f, 'cats', cat);
    if (depth < 3) for (const c of await catMembers(cat, 'subcat')) queue.push([c, depth + 1]);
  }
  console.error(`Danh mục: ${seen.size}, ảnh: ${files.size}`);

  // 2) Tìm theo tên từng điểm đến
  for (const d of DESTINATIONS) {
    for (const q of d.search) {
      const r = await api('commons.wikimedia.org', { action: 'query', list: 'search', srsearch: q, srnamespace: '6', srlimit: '40' });
      for (const s of r?.query?.search || []) add(s.title, 'queries', `${d.id}|${q}`);
    }
  }
  console.error(`Sau khi tìm theo tên: ${files.size} ảnh`);

  // 3) Thông tin giấy phép, tác giả, toạ độ của từng ảnh
  const titles = [...files.keys()];
  const photos = [];
  for (let i = 0; i < titles.length; i += 40) {
    const r = await api('commons.wikimedia.org', {
      action: 'query', prop: 'imageinfo|categories', cllimit: 'max', clshow: '!hidden',
      iiprop: 'url|size|mime|extmetadata', iiurlwidth: '640', titles: titles.slice(i, i + 40).join('|'),
    });
    for (const pg of Object.values(r?.query?.pages || {})) {
      const ii = (pg.imageinfo || [])[0];
      if (!ii) continue;
      const em = ii.extmetadata || {};
      const g = (k) => (em[k] ? em[k].value : '');
      const meta = files.get(pg.title) || { cats: new Set(), queries: new Set() };
      const license = strip(g('LicenseShortName'));
      photos.push({
        title: pg.title,
        page: ii.descriptionurl,
        url: ii.url,
        thumb: ii.thumburl,
        mime: ii.mime,
        width: ii.width,
        height: ii.height,
        license,
        license_url: g('LicenseUrl'),
        free: FREE.test(license),
        artist: strip(g('Artist')),
        credit: strip(g('Credit')),
        attribution: strip(g('Attribution')),
        description: strip(g('ImageDescription')).slice(0, 400),
        date: strip(g('DateTimeOriginal')),
        lat: g('GPSLatitude') || null,
        lon: g('GPSLongitude') || null,
        commons_categories: (pg.categories || []).map((c) => c.title),
        found_in: [...meta.cats],
        matched: [...meta.queries],
      });
    }
  }

  // 4) Bài Wikipedia để tham khảo (chỉ dùng làm nguồn kiểm chứng; nội dung trong
  //    app phải tự viết lại, ghi nguồn)
  const articles = [];
  for (const d of DESTINATIONS) {
    for (const w of d.wiki) {
      const [lang, title] = w.split(/:(.+)/);
      const r = await api(`${lang}.wikipedia.org`, {
        action: 'query', prop: 'extracts|coordinates|info|pageimages', explaintext: '1', exlimit: '1',
        inprop: 'url', piprop: 'name', redirects: '1', titles: title,
      });
      const pg = Object.values(r?.query?.pages || {})[0];
      if (!pg || pg.missing !== undefined) { articles.push({ id: d.id, wiki: w, missing: true }); continue; }
      articles.push({
        id: d.id, wiki: w, title: pg.title, url: pg.fullurl, revid: pg.lastrevid,
        coordinates: pg.coordinates || null, page_image: pg.pageimage || null,
        text: (pg.extract || '').slice(0, 6000),
      });
    }
  }

  // 5) Tải ảnh xem trước của các ảnh liên quan tới Lý Sơn để duyệt
  const related = /l[ýy] s[ơo]n|ly son|thới lới|tò vò|an bình|đảo bé/i;
  let n = 0;
  for (const p of photos) {
    const text = `${p.title} ${p.description} ${p.commons_categories.join(' ')}`;
    if (!p.free || !/^image\//.test(p.mime || '') || !(p.found_in.length || related.test(text))) continue;
    if (!p.thumb) continue;
    const file = `thumbs/${String(n).padStart(3, '0')}.jpg`;
    for (let i = 0; i < 5; i++) {
      const wait = last + 1500 - Date.now();
      if (wait > 0) await sleep(wait);
      last = Date.now();
      try {
        const r = await fetch(p.thumb, { headers: { 'User-Agent': UA } });
        if (r.status === 429 || r.status >= 500) { await sleep(5000 * (i + 1)); continue; }
        if (!r.ok) break;
        fs.writeFileSync(`${outDir}/${file}`, Buffer.from(await r.arrayBuffer()));
        p.local_thumb = file;
        n++;
        break;
      } catch (e) { await sleep(3000); }
    }
  }
  console.error(`Đã tải ${n} ảnh xem trước.`);

  // 6) Tìm thêm bài liên quan trên Wikipedia/Wikivoyage theo tên điểm đến
  const searched = [];
  for (const d of DESTINATIONS) {
    for (const host of ['vi.wikipedia.org']) {
      const r = await api(host, { action: 'query', list: 'search', srsearch: `${d.name} Lý Sơn`, srlimit: '3' });
      for (const s of r?.query?.search || []) searched.push({ id: d.id, host, title: s.title });
    }
  }
  for (const [host, title] of [['en.wikivoyage.org', 'Ly Son'], ['vi.wikivoyage.org', 'Lý Sơn'], ['en.wikivoyage.org', 'Ly Son Island']]) {
    searched.push({ id: 'island', host, title });
  }
  const done = new Set(articles.map((a) => a.title));
  for (const s of searched) {
    if (done.has(s.title)) continue;
    done.add(s.title);
    const r = await api(s.host, {
      action: 'query', prop: 'extracts|coordinates|info', explaintext: '1', exlimit: '1', inprop: 'url', redirects: '1', titles: s.title,
    });
    const pg = Object.values(r?.query?.pages || {})[0];
    if (!pg || pg.missing !== undefined) continue;
    articles.push({
      id: s.id, wiki: `${s.host}:${s.title}`, title: pg.title, url: pg.fullurl, revid: pg.lastrevid,
      coordinates: pg.coordinates || null, text: (pg.extract || '').slice(0, 12000), via_search: true,
    });
  }

  // 7) Toạ độ các địa danh có tên trên OpenStreetMap (để kiểm tra vị trí bản đồ)
  let osm = [];
  try {
    const q = '[out:json][timeout:90];nwr["name"](15.355,109.065,15.41,109.15);out center tags;';
    const r = await fetch('https://overpass-api.de/api/interpreter', {
      method: 'POST', headers: { 'User-Agent': UA, 'Content-Type': 'application/x-www-form-urlencoded' },
      body: 'data=' + encodeURIComponent(q),
    });
    const d = await r.json();
    osm = d.elements
      .filter((e) => !e.tags.highway && !e.tags.building || e.tags.tourism || e.tags.historic || e.tags.amenity)
      .map((e) => ({
        osm: `${e.type}/${e.id}`, lat: e.lat ?? e.center?.lat, lon: e.lon ?? e.center?.lon, tags: e.tags,
      }));
    console.error(`OpenStreetMap: ${osm.length} địa danh.`);
  } catch (e) {
    console.error('Không lấy được OpenStreetMap:', e.message);
  }

  const free = photos.filter((p) => p.free);
  const out = {
    collected_at: new Date().toISOString(),
    note: 'Ứng viên ảnh từ Wikimedia Commons và bài Wikipedia tham khảo. Cần duyệt trước khi dùng; ảnh dùng trong app phải ghi tác giả + giấy phép.',
    destinations: DESTINATIONS.map(({ id, name }) => ({ id, name })),
    categories: [...seen],
    photo_count: photos.length,
    free_photo_count: free.length,
    photos: photos.sort((a, b) => b.matched.length - a.matched.length || a.title.localeCompare(b.title)),
    articles,
    osm,
  };
  fs.writeFileSync(outFile, JSON.stringify(out, null, 1));
  console.error(`Đã ghi ${outFile}: ${photos.length} ảnh (${free.length} giấy phép tự do), ${articles.filter((a) => !a.missing).length} bài Wikipedia.`);
}

main().catch((e) => { console.error(e); process.exit(1); });
