// Thứ tiếng của thông báo đẩy, dùng chung cho trang web và service worker.
// Máy chủ luôn gửi câu tiếng Việt, kèm bản tiếng Anh trong phần data. Máy tự chọn câu để hiện.
// Có lỗi gì thì hiện câu tiếng Việt như thường, không bao giờ để mất tin.
self.lysonPushLanguage = (function () {
  // Service worker không đọc được localStorage nên nhớ thứ tiếng trong Cache Storage.
  const CACHE = 'lyson-language';
  const KEY = new URL('push-language', self.location.origin).href;

  async function save(lang) {
    try {
      await (await caches.open(CACHE)).put(KEY, new Response(lang));
    } catch (e) {}
  }

  async function read() {
    try {
      const hit = await (await caches.open(CACHE)).match(KEY);
      return hit ? await hit.text() : 'vi';
    } catch (e) {
      return 'vi';
    }
  }

  /** Câu cần hiện: {title, body} tiếng Anh, hoặc null để giữ nguyên câu tiếng Việt. */
  async function english(data) {
    if (!data || !data.title_en || !data.body_en) return null;
    return (await read()) === 'en' ? { title: data.title_en, body: data.body_en } : null;
  }

  return { save, english };
})();
