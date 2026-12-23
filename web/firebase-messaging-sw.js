// Service worker nhận thông báo đẩy khi app đang đóng hoặc chạy nền.
// Thông báo có phần "notification" được trình duyệt tự hiện; bấm vào sẽ mở app
// (đường dẫn trong webpush.fcm_options.link).
importScripts(
  'push_language.js',
  'firebase/config.js',
  'firebase/firebase-app-compat.js',
  'firebase/firebase-messaging-compat.js'
);

// Firebase tự hiện thông báo bằng showNotification. Chen vào đây để đổi chữ khi khách dùng tiếng Anh.
const showOriginal = self.registration.showNotification.bind(self.registration);
self.registration.showNotification = async (title, options) => {
  let en = null;
  try {
    const message = options && options.data && options.data.FCM_MSG;
    en = await self.lysonPushLanguage.english(message && message.data);
  } catch (e) {}
  return en ? showOriginal(en.title, { ...options, ...en }) : showOriginal(title, options);
};

firebase.initializeApp(self.LYSON_FIREBASE_CONFIG);
firebase.messaging();

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));
