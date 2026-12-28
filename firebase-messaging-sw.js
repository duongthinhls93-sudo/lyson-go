// Service worker nhận thông báo đẩy khi app đang đóng hoặc chạy nền.
// Thông báo có phần "notification" được trình duyệt tự hiện; bấm vào sẽ mở app
// (đường dẫn trong webpush.fcm_options.link).
importScripts(
  'push_language.js',
  'firebase/config.js',
  'firebase/firebase-app-compat.js',
  'firebase/firebase-messaging-compat.js'
);

// Logo app trong tin, và hình một màu trên thanh trạng thái Android (không có thì máy hiện hình của Chrome).
const look = {
  icon: new URL('icons/Icon-192.png', self.location.href).href,
  badge: new URL('icons/badge-96.png', self.location.href).href,
};

// Firebase tự hiện thông báo bằng showNotification. Chen vào đây để gắn logo app và đổi chữ khi khách dùng tiếng Anh.
const showOriginal = self.registration.showNotification.bind(self.registration);
self.registration.showNotification = async (title, options) => {
  let en = null;
  try {
    const message = options && options.data && options.data.FCM_MSG;
    en = await self.lysonPushLanguage.english(message && message.data);
  } catch (e) {}
  return en ? showOriginal(en.title, { ...options, ...look, ...en }) : showOriginal(title, { ...options, ...look });
};

firebase.initializeApp(self.LYSON_FIREBASE_CONFIG);
firebase.messaging();

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));
