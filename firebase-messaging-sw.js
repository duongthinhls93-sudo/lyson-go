// Service worker nhận thông báo đẩy khi app đang đóng hoặc chạy nền.
// Thông báo có phần "notification" được trình duyệt tự hiện; bấm vào sẽ mở app
// (đường dẫn trong webpush.fcm_options.link).
importScripts(
  'firebase/config.js',
  'firebase/firebase-app-compat.js',
  'firebase/firebase-messaging-compat.js'
);

firebase.initializeApp(self.LYSON_FIREBASE_CONFIG);
firebase.messaging();

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));
