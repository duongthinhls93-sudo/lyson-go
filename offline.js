// Cầu nối giữa app Flutter (web) và bộ lưu sẵn offline_sw.js.
// App gọi window.lysonOffline.missing() / download().
(function () {
  const supported = 'serviceWorker' in navigator && 'caches' in window && window.isSecureContext;

  const ours = (reg) => reg.active && reg.active.scriptURL.endsWith('/offline_sw.js');

  // Xong khi bộ lưu sẵn đã chạy (lần mở đầu phải đợi nó lưu xong khung app).
  let started;
  const ready = new Promise((resolve) => (started = resolve));

  async function ask(message) {
    const reg = await ready;
    return new Promise((resolve, reject) => {
      const channel = new MessageChannel();
      const timer = setTimeout(() => reject(new Error('timeout')), 120000);
      channel.port1.onmessage = (e) => {
        clearTimeout(timer);
        e.data.error ? reject(new Error(e.data.error)) : resolve(e.data.value);
      };
      reg.active.postMessage(message, [channel.port2]);
    });
  }

  const sum = (files) => files.reduce((n, f) => n + f[1], 0);

  window.lysonOffline = {
    supported: () => supported,
    /** Số byte còn phải tải để dùng được khi mất mạng, với giọng đọc này. -1: trình duyệt không hỗ trợ. */
    missing: async function (voice) {
      if (!supported) return -1;
      try {
        const files = await ask({ cmd: 'missing', voice });
        return files ? sum(files) : -1;
      } catch (e) {
        return -1;
      }
    },
    /** Tải phần còn thiếu, báo số byte đã tải. Trả về true khi đủ. */
    download: async function (voice, onProgress) {
      try {
        // Xin trình duyệt đừng tự xoá khi máy gần đầy.
        if (navigator.storage && navigator.storage.persist) navigator.storage.persist().catch(() => {});
        const queue = await ask({ cmd: 'missing', voice });
        let done = 0;
        await Promise.all(
          Array.from({ length: 4 }, async () => {
            while (queue.length) {
              const [path, size] = queue.shift();
              try {
                await ask({ cmd: 'save', path });
              } catch (e) {
                queue.length = 0;
                throw e;
              }
              done += size;
              onProgress(done);
            }
          })
        );
        return true;
      } catch (e) {
        return false;
      }
    },
  };

  if (!supported) return;

  // Có bản mới: khách chưa chạm gì thì tự mở lại ngay, đang dùng dở thì hỏi.
  const hadOld = !!navigator.serviceWorker.controller;
  let touched = false;
  for (const type of ['pointerdown', 'keydown'])
    window.addEventListener(type, () => (touched = true), { capture: true, once: true });
  let told = false;
  navigator.serviceWorker.addEventListener('controllerchange', function () {
    if (!hadOld || told) return;
    told = true;
    if (!touched) return location.reload();
    const bar = document.createElement('div');
    bar.id = 'new-version';
    bar.setAttribute('role', 'status');
    let en = false;
    try {
      en = localStorage.getItem('flutter.guide_voice') === '"english"';
    } catch (e) {}
    bar.innerHTML = en
      ? '<span>New version of the app</span><button type="button">Update</button>'
      : '<span>Có bản mới của app</span><button type="button">Cập nhật</button>';
    bar.querySelector('button').addEventListener('click', () => location.reload());
    document.body.appendChild(bar);
  });

  // Đợi app hiện xong mới lưu, để không giành mạng lúc mở app.
  window.addEventListener('flutter-first-frame', async function () {
    try {
      const reg = await navigator.serviceWorker.register(new URL('offline_sw.js', document.baseURI), {
        updateViaCache: 'none',
      });
      const activated = () => {
        if (!ours(reg)) return;
        started(reg);
        ask({ cmd: 'refresh' }).catch(() => {});
      };
      const watch = (worker) =>
        worker && worker.addEventListener('statechange', () => worker.state === 'activated' && activated());
      reg.addEventListener('updatefound', () => watch(reg.installing));
      watch(reg.installing || reg.waiting);
      // App để mở nhiều ngày: mỗi lần quay lại thì hỏi máy chủ có bản mới không.
      let asked = Date.now();
      document.addEventListener('visibilitychange', () => {
        if (document.visibilityState !== 'visible' || Date.now() - asked < 30 * 60000) return;
        asked = Date.now();
        reg.update().catch(() => {});
      });
      activated();
    } catch (e) {
      // Không đăng ký được thì app vẫn chạy bình thường khi có mạng.
    }
  });
})();
