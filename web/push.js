// Cầu nối giữa app Flutter (web) và Firebase Cloud Messaging.
// App gọi window.lysonPush.status() / enable() / disable().
(function () {
  const base = new URL(document.baseURI);
  const swUrl = new URL('firebase-messaging-sw.js', base).pathname;
  // Phạm vi riêng để không đụng service worker của Flutter.
  const swScope = new URL('firebase-cloud-messaging-push-scope', base).pathname;

  function supported() {
    return (
      'serviceWorker' in navigator &&
      'PushManager' in window &&
      'Notification' in window &&
      window.isSecureContext &&
      typeof firebase !== 'undefined'
    );
  }

  function errText(e) {
    if (!e) return 'unknown';
    if (typeof e.code === 'string') return e.code;
    return e.message || e.name || String(e);
  }

  // Mỗi loại tin một nhãn, để tin này không đè lên tin kia. Giống KINDS trong tools/send_push.js.
  const tags = { app_message: 'app-message', partner_request: 'partner-request' };

  // Tin nào cũng mang logo app. badge là hình một màu trên thanh trạng thái Android.
  const NAME = 'Lý Sơn Go';
  const look = { icon: new URL('icons/Icon-192.png', base).href, badge: new URL('icons/badge-96.png', base).href };

  let messaging = null;
  function getMessaging() {
    if (!messaging) {
      if (!firebase.apps.length) firebase.initializeApp(self.LYSON_FIREBASE_CONFIG);
      messaging = firebase.messaging();
      messaging.onMessage((payload) => {
        // App đang mở: tự hiện thông báo và báo app tải lại lịch tàu.
        registration().then(async (reg) => {
          const n = (await self.lysonPushLanguage.english(payload.data)) || payload.notification || {};
          return reg.showNotification(n.title || NAME, {
            body: n.body || '',
            ...look,
            tag: tags[(payload.data || {}).type] || 'ferry-status',
            // Để bấm vào thông báo này cũng mở app như khi app đang đóng.
            data: { FCM_MSG: payload },
          });
        }).catch(() => {});
        if (typeof window.lysonOnPush === 'function') window.lysonOnPush();
      });
    }
    return messaging;
  }

  // Bấm vào thông báo khi app còn mở: Firebase chỉ đưa app ra trước, nên tự mở đúng trang và lấy tin mới.
  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.addEventListener('message', (event) => {
      const m = event.data;
      if (!m || !m.isFirebaseMessaging || m.messageType !== 'notification-clicked') return;
      if (typeof window.lysonOnPush === 'function') window.lysonOnPush();
      const hash = new URL((m.fcmOptions && m.fcmOptions.link) || '', base).hash;
      if (hash) location.hash = hash;
    });
  }

  async function registration() {
    const reg = await navigator.serviceWorker.register(swUrl, { scope: swScope });
    if (!reg.active) {
      const sw = reg.installing || reg.waiting;
      if (sw) {
        await new Promise((resolve) => {
          sw.addEventListener('statechange', () => sw.state === 'activated' && resolve());
          setTimeout(resolve, 10000);
        });
      }
    }
    return reg;
  }

  async function token() {
    const reg = await registration();
    return getMessaging().getToken({ serviceWorkerRegistration: reg });
  }

  // Thông báo tự hiện không cần Firebase hay máy chủ, nên điều kiện nhẹ hơn supported().
  function canNotify() {
    return 'serviceWorker' in navigator && 'Notification' in window && window.isSecureContext;
  }

  window.lysonPush = {
    /** 'unsupported' | 'default' | 'granted' | 'denied' */
    noticeStatus: () => (canNotify() ? Notification.permission : 'unsupported'),
    noticeEnable: async () => (canNotify() ? Notification.requestPermission() : 'unsupported'),
    /** Hiện một thông báo ngay trên máy này. Bấm vào thì mở trang [hash] trong app. */
    notice: async function (title, body, hash) {
      if (!canNotify() || Notification.permission !== 'granted') return;
      try {
        const reg = await registration();
        await reg.showNotification(`${NAME} · ${title}`, {
          body,
          ...look,
          tag: 'near-sight',
          renotify: true,
          // Cùng dạng với tin của Firebase, để bấm vào cũng đi qua một đường.
          data: {
            FCM_MSG: {
              notification: { title, body },
              data: { type: 'near_sight' },
              fcmOptions: { link: new URL(hash, base).href },
            },
          },
        });
      } catch (e) {}
    },
    /** 'vi' | 'en': thứ tiếng hiện trong thông báo. */
    language: (lang) => self.lysonPushLanguage.save(lang),
    /** 'unsupported' | 'default' | 'granted' | 'denied' */
    status: function () {
      return supported() ? Notification.permission : 'unsupported';
    },
    /** Xin quyền rồi lấy mã nhận thông báo. Trả về mã, hoặc 'error:<lý do>'. */
    enable: async function () {
      if (!supported()) return 'error:unsupported';
      try {
        const perm = await Notification.requestPermission();
        if (perm !== 'granted') return 'error:' + perm;
        const t = await token();
        return t || 'error:no-token';
      } catch (e) {
        return 'error:' + errText(e);
      }
    },
    /** Lấy lại mã (mã có thể đổi theo thời gian). Chỉ chạy khi đã được cho phép. */
    refresh: async function () {
      if (!supported() || Notification.permission !== 'granted') return '';
      try {
        return (await token()) || '';
      } catch (e) {
        return '';
      }
    },
    disable: async function () {
      if (!supported()) return 'ok';
      try {
        await registration();
        await getMessaging().deleteToken();
        return 'ok';
      } catch (e) {
        return 'error:' + errText(e);
      }
    },
  };
})();
