// Dáng chung của mọi thông báo đẩy, dùng cho trang web và service worker.
// [home]: địa chỉ gốc của app trên máy này.
self.lysonPushLook = function (home, options) {
  const at = (path) => new URL(path, home).href;
  const data = options && options.data;
  const message = data && data.FCM_MSG;
  const link = message && message.fcmOptions && message.fcmOptions.link;
  return {
    ...options,
    // Logo app trong tin, và hình một màu trên thanh trạng thái Android (không có thì máy hiện hình của Chrome).
    icon: at('icons/Icon-192.png'),
    badge: at('icons/badge-96.png'),
    // Tin gửi chung cho mọi máy, còn app có thể mở từ địa chỉ cũ hoặc mới: bấm vào thì mở đúng app đang dùng.
    ...(link ? { data: { ...data, FCM_MSG: { ...message, fcmOptions: { ...message.fcmOptions, link: at('./' + new URL(link).hash) } } } } : {}),
  };
};
