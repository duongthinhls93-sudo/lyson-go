// Giúp app mở và nghe thuyết minh được khi mất mạng.
// Bộ lưu sẵn của Flutter tính sai đường dẫn khi app nằm trong thư mục con
// (/lyson-go/) nên không dùng được, file này thay cho nó.
//
// Mỗi file được lưu kèm mã nội dung: ra bản mới chỉ tải lại file đã đổi.
// tools/offline_files.js điền danh sách sau mỗi lần build: {đường dẫn: [mã, số byte, thuộc khung app]}
const FILES = {};

const CACHE = 'lyson-files';
const scope = self.registration.scope;

const keyOf = (path) => new URL(encodeURI(path) + '?h=' + FILES[path][0], scope).href;
const pathOf = (url) => {
  const u = new URL(url);
  const base = new URL(scope);
  if (u.origin !== base.origin || !u.pathname.startsWith(base.pathname)) return null;
  try {
    return decodeURIComponent(u.pathname.slice(base.pathname.length));
  } catch (_) {
    return null;
  }
};
const known = (path) => path !== null && Object.prototype.hasOwnProperty.call(FILES, path);

async function hashOf(buffer) {
  const digest = await crypto.subtle.digest('SHA-256', buffer);
  return [...new Uint8Array(digest)].slice(0, 8).map((b) => b.toString(16).padStart(2, '0')).join('');
}

// Bản ở lyson-go.web.app nằm ở gốc địa chỉ và có hạn mức tải mỗi ngày. Giọng đọc, ảnh, mảnh bản đồ
// tải về máy thì lấy ở kho GitHub Pages trước, không được mới lấy tại chỗ. File nào cũng so mã trước khi lưu.
const STORE = new URL(scope).pathname === '/' ? 'https://duongthinhls93-sudo.github.io/lyson-go/' : null;

/** Lưu một file nếu đúng nội dung của bản này. Sai (máy chủ chưa kịp đổi bản) thì báo lỗi, không lưu. */
async function save(path, response) {
  const cache = await caches.open(CACHE);
  if (response) return keep(cache, path, response);
  if (await cache.match(keyOf(path))) return;
  const from = (base) => fetch(new URL(encodeURI(path), base), { cache: 'no-cache' }).then((r) => keep(cache, path, r));
  if (STORE && !FILES[path][2]) {
    try {
      return await from(STORE);
    } catch (_) {}
  }
  await from(scope);
}

async function keep(cache, path, res) {
  if (res.status !== 200) throw new Error(path + ': ' + res.status);
  const body = await res.arrayBuffer();
  if ((await hashOf(body)) !== FILES[path][0]) throw new Error(path + ': sai bản');
  await cache.put(
    keyOf(path),
    new Response(body, {
      headers: { 'Content-Type': res.headers.get('Content-Type') || '', 'Content-Length': String(body.byteLength) },
    })
  );
}

async function saveAll(paths) {
  const queue = [...paths];
  await Promise.all(
    Array.from({ length: 6 }, async () => {
      while (queue.length) await save(queue.shift());
    })
  );
}

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(saveAll(Object.keys(FILES).filter((p) => FILES[p][2])));
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      // Bỏ chỗ lưu cũ của Flutter.
      for (const name of await caches.keys()) if (name.startsWith('flutter-')) await caches.delete(name);
      await self.clients.claim();
    })()
  );
});

/** Thay file đã lưu từ bản trước. Chưa tải được bản mới thì giữ bản cũ để vẫn dùng khi mất mạng. */
async function refresh() {
  const cache = await caches.open(CACHE);
  for (const request of await cache.keys()) {
    const path = pathOf(request.url);
    if (known(path)) {
      if (request.url === keyOf(path)) continue;
      try {
        await save(path);
      } catch (_) {
        continue;
      }
    }
    await cache.delete(request);
  }
}

/** Bài thuyết minh có ba giọng, mỗi giọng một file: chỉ tải giọng khách chọn. */
function otherVoice(path, voice) {
  const m = /^assets\/assets\/audio\/.*_([a-z]+)\.mp3$/.exec(path);
  return !!m && !!voice && m[1] !== voice;
}

/** Các file chưa lưu; null khi bản này chưa được điền danh sách (chạy thử trên máy). */
async function missing(voice) {
  if (!Object.keys(FILES).length) return null;
  const cache = await caches.open(CACHE);
  const have = new Set((await cache.keys()).map((r) => r.url));
  return Object.keys(FILES)
    .filter((p) => !have.has(keyOf(p)) && !otherVoice(p, voice))
    .map((p) => [p, FILES[p][1]]);
}

self.addEventListener('message', (event) => {
  const { cmd, path, voice } = event.data || {};
  const jobs = {
    refresh,
    missing: () => missing(voice),
    save: () => save(path).then(() => true),
  };
  if (!jobs[cmd]) return;
  const port = event.ports[0];
  event.waitUntil(
    jobs[cmd]().then(
      (value) => port && port.postMessage({ value }),
      (e) => port && port.postMessage({ error: String(e) })
    )
  );
});

/** Trình phát nhạc hỏi từng đoạn (Range); iPhone không phát nếu không được trả đúng đoạn. */
async function part(response, range) {
  const m = /^bytes=(\d*)-(\d*)$/.exec(range || '');
  if (!m || (!m[1] && !m[2])) return response;
  const blob = await response.blob();
  const size = blob.size;
  const start = m[1] ? Number(m[1]) : Math.max(0, size - Number(m[2]));
  const end = m[1] && m[2] ? Math.min(Number(m[2]), size - 1) : size - 1;
  if (start > end) return new Response(null, { status: 416, headers: { 'Content-Range': `bytes */${size}` } });
  return new Response(blob.slice(start, end + 1), {
    status: 206,
    headers: {
      'Content-Type': response.headers.get('Content-Type') || '',
      'Content-Length': String(end - start + 1),
      'Content-Range': `bytes ${start}-${end}/${size}`,
      'Accept-Ranges': 'bytes',
    },
  });
}

async function answer(event, path) {
  const range = event.request.headers.get('range');
  const cache = await caches.open(CACHE);
  const saved = await cache.match(keyOf(path));
  if (saved) return part(saved, range);
  try {
    const res = await fetch(event.request);
    // Ảnh, mảnh bản đồ đã xem thì giữ lại. File nghe chỉ giữ khi bấm "Tải về máy".
    if (!range && res.status === 200) event.waitUntil(save(path, res.clone()).catch(() => {}));
    return res;
  } catch (e) {
    const old = await cache.match(new URL(encodeURI(path), scope).href, { ignoreSearch: true });
    if (old) return part(old, range);
    throw e;
  }
}

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;
  let path = pathOf(event.request.url);
  // Mọi địa chỉ trang (kể cả từ mã QR) đều mở cùng một app.
  if (event.request.mode === 'navigate' && path !== null && !known(path)) path = 'index.html';
  if (known(path)) event.respondWith(answer(event, path));
});
