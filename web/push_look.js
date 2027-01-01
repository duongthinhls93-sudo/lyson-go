// Dáng chung của mọi thông báo đẩy, dùng cho trang web và service worker.
// [home]: địa chỉ gốc của app trên máy này.
// Trang cần mở khi bấm vào tin, luôn ở địa chỉ app đang dùng trên máy này.
// Tin gửi chung cho mọi máy, còn app có thể mở từ địa chỉ cũ hoặc mới. Máy chủ Firebase để đường dẫn
// ở notification.click_action chứ không ở fcmOptions.link, nên phải xem cả hai.
self.lysonPushLink = function (home, message) {
  const link = (message.fcmOptions && message.fcmOptions.link) || (message.notification && message.notification.click_action);
  let hash = '';
  try {
    hash = new URL(link, home).hash;
  } catch (e) {}
  return new URL('./' + hash, home).href;
};

self.lysonPushLook = function (home, options) {
  const at = (path) => new URL(path, home).href;
  const data = options && options.data;
  const message = data && data.FCM_MSG;
  return {
    ...options,
    // Logo app trong tin, và hình một màu trên thanh trạng thái Android (không có thì máy hiện hình của Chrome).
    icon: at('icons/Icon-192.png'),
    badge: at('icons/badge-96.png'),
    ...(message
      ? { data: { ...data, FCM_MSG: { ...message, fcmOptions: { ...message.fcmOptions, link: self.lysonPushLink(home, message) } } } }
      : {}),
  };
};
