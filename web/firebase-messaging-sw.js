// Service worker nhận thông báo đẩy khi app đang đóng hoặc chạy nền.
// Firebase tự hiện thông báo; bấm vào thì openApp() bên dưới mở app đúng trang.
importScripts(
  'push_language.js',
  'push_look.js',
  'firebase/config.js',
  'firebase/firebase-app-compat.js',
  'firebase/firebase-messaging-compat.js'
);

// Firebase tự hiện thông báo bằng showNotification. Chen vào đây để gắn logo app và đổi chữ khi khách dùng tiếng Anh.
const showOriginal = self.registration.showNotification.bind(self.registration);
self.registration.showNotification = async (title, options) => {
  let en = null;
  try {
    const message = options && options.data && options.data.FCM_MSG;
    en = await self.lysonPushLanguage.english(message && message.data);
  } catch (e) {}
  const dressed = self.lysonPushLook(self.location.href, options);
  return en ? showOriginal(en.title, { ...dressed, body: en.body }) : showOriginal(title, dressed);
};

// Bấm vào thông báo: đưa app đang mở ra trước, chưa mở thì mở app. Phải đăng ký trước Firebase, vì cách của
// Firebase đóng tin mà không mở gì khi tin ghi địa chỉ khác, hoặc khi không đưa được cửa sổ cũ ra trước.
self.addEventListener('notificationclick', (event) => {
  const message = event.notification.data && event.notification.data.FCM_MSG;
  if (!message) return;
  event.stopImmediatePropagation();
  event.notification.close();
  event.waitUntil(openApp(message));
});

async function openApp(message) {
  const home = new URL('./', self.location.href).href;
  const link = self.lysonPushLink(home, message);
  const all = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
  const open = all.filter((w) => w.url.startsWith(home));
  const app = open.find((w) => w.visibilityState === 'visible') || open[0];
  if (app) {
    try {
      const shown = (await app.focus()) || app;
      // web/push.js nhận tin này để mở đúng trang và lấy lịch tàu mới.
      shown.postMessage({
        ...message,
        fcmOptions: { ...message.fcmOptions, link },
        isFirebaseMessaging: true,
        messageType: 'notification-clicked',
      });
      return;
    } catch (e) {}
  }
  await self.clients.openWindow(link);
}

firebase.initializeApp(self.LYSON_FIREBASE_CONFIG);
firebase.messaging();

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));
