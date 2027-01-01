// Kiểm tra web/push.js: thông báo lúc app đang mở, và bấm vào thông báo thì mở đúng trang.
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');
const vm = require('node:vm');

const read = (name) => fs.readFileSync(path.join(__dirname, '../web', name), 'utf8');
const code = read('push_look.js') + read('push.js');
const settle = () => new Promise((r) => setTimeout(r, 20));

/** Một trang giả, đủ những gì push.js cần. */
function openPage(english = false) {
  const page = { shown: [], reloads: 0 };
  const registration = {
    active: {},
    showNotification: async (title, options) => page.shown.push({ title, ...options }),
  };
  const messaging = {
    onMessage: (f) => (page.receive = f),
    getToken: async () => 'ma-may',
    deleteToken: async () => true,
  };
  const g = {
    URL, setTimeout,
    document: { baseURI: 'https://vidu.vn/lyson-go/' },
    location: { hash: '#/home' },
    navigator: {
      serviceWorker: {
        register: async () => registration,
        addEventListener: (type, f) => type === 'message' && (page.fromWorker = (data) => f({ data })),
      },
    },
    Notification: { permission: 'granted', requestPermission: async () => 'granted' },
    PushManager: class {},
    isSecureContext: true,
    firebase: { apps: [], initializeApp() {}, messaging: () => messaging },
    lysonPushLanguage: {
      save() {},
      english: async (d) => (english && d && d.title_en ? { title: d.title_en, body: d.body_en } : null),
    },
    lysonOnPush: () => page.reloads++,
  };
  g.window = g.self = g;
  vm.runInContext(code, vm.createContext(g));
  page.go = g;
  return page;
}

const ferry = {
  notification: { title: 'Cảng đổi lịch tàu', body: 'Có 2 chuyến' },
  data: { title_en: 'Ferry times changed', body_en: '2 ferries' },
  fcmOptions: { link: 'https://vidu.vn/lyson-go/#/ferry' },
};
// Tin lúc app đóng: máy chủ Firebase để đường dẫn ở click_action, không có fcmOptions.
const closed = ({ fcmOptions, notification, ...m }) => ({ ...m, notification: { ...notification, click_action: fcmOptions.link } });
const own = {
  notification: { title: 'Lý Sơn Go', body: 'Chào bạn' },
  data: { type: 'app_message' },
  fcmOptions: { link: 'https://vidu.vn/lyson-go/' },
};
const request = {
  notification: { title: 'Có cơ sở gửi yêu cầu', body: 'Nhà Lan' },
  data: { type: 'partner_request' },
  fcmOptions: { link: 'https://vidu.vn/lyson-go/#/admin/partners' },
};

test('app đang mở: hiện thông báo, tải lại lịch, giữ đủ dữ liệu để bấm vào được', async () => {
  const p = openPage();
  assert.equal(await p.go.lysonPush.enable(), 'ma-may');
  p.receive(ferry);
  p.receive(own);
  p.receive(request);
  await settle();
  assert.deepEqual(p.shown.map((n) => [n.title, n.body, n.tag]), [
    ['Cảng đổi lịch tàu', 'Có 2 chuyến', 'ferry-status'],
    // Tin của chủ app có nhãn riêng nên không đè lên tin tàu.
    ['Lý Sơn Go', 'Chào bạn', 'app-message'],
    ['Có cơ sở gửi yêu cầu', 'Nhà Lan', 'partner-request'],
  ]);
  assert.deepEqual(JSON.parse(JSON.stringify(p.shown[0].data.FCM_MSG)), ferry);
  assert.equal(p.reloads, 3);
});

test('khách dùng tiếng Anh thì thông báo cũng tiếng Anh', async () => {
  const p = openPage(true);
  await p.go.lysonPush.enable();
  p.receive(ferry);
  await settle();
  assert.deepEqual([p.shown[0].title, p.shown[0].body], ['Ferry times changed', '2 ferries']);
});

test('bấm thông báo tàu: app mở Lịch tàu và lấy tin mới', () => {
  const p = openPage();
  const clicked = (m) => p.fromWorker({ ...m, isFirebaseMessaging: true, messageType: 'notification-clicked' });
  clicked(ferry);
  assert.deepEqual([p.go.location.hash, p.reloads], ['#/ferry', 1]);
  // Tin của chủ app không có trang riêng: giữ nguyên trang đang xem.
  p.go.location.hash = '#/map';
  clicked(own);
  assert.deepEqual([p.go.location.hash, p.reloads], ['#/map', 2]);
  // Tin có yêu cầu mới thì mở trang duyệt.
  clicked(request);
  assert.deepEqual([p.go.location.hash, p.reloads], ['#/admin/partners', 3]);
  p.go.location.hash = '#/map';
  // Tin khác từ service worker thì bỏ qua.
  p.fromWorker({ isFirebaseMessaging: true, messageType: 'push-received', ...ferry });
  p.fromWorker('gì đó');
  p.fromWorker(null);
  assert.deepEqual([p.go.location.hash, p.reloads], ['#/map', 3]);
});

test('báo gần điểm tham quan: máy tự hiện, không cần mã Firebase; bấm vào mở đúng trang', async () => {
  const p = openPage();
  p.go.firebase = undefined;
  assert.equal(p.go.lysonPush.noticeStatus(), 'granted');
  assert.equal(await p.go.lysonPush.noticeEnable(), 'granted');
  await p.go.lysonPush.notice('Bạn đang ở gần Chùa Hang', 'Cách khoảng 120 m.', '#/sight/sight_chuahang');
  assert.equal(p.shown.length, 1);
  assert.equal(p.shown[0].tag, 'near-sight');
  assert.equal(p.shown[0].title, 'Lý Sơn Go · Bạn đang ở gần Chùa Hang');
  assert.equal(p.shown[0].badge, 'https://vidu.vn/lyson-go/icons/badge-96.png');
  const m = p.shown[0].data.FCM_MSG;
  assert.equal(m.fcmOptions.link, 'https://vidu.vn/lyson-go/#/sight/sight_chuahang');
  p.fromWorker({ ...m, isFirebaseMessaging: true, messageType: 'notification-clicked' });
  assert.equal(p.go.location.hash, '#/sight/sight_chuahang');
});

test('chưa cho phép thông báo thì không hiện gì và không lỗi', async () => {
  const p = openPage();
  p.go.Notification.permission = 'default';
  await p.go.lysonPush.notice('a', 'b', '#/home');
  assert.equal(p.shown.length, 0);
  delete p.go.Notification;
  assert.equal(p.go.lysonPush.noticeStatus(), 'unsupported');
  assert.equal(await p.go.lysonPush.noticeEnable(), 'unsupported');
});

test('app đang đóng: tin nào cũng có logo app, và mở đúng địa chỉ app đang dùng trên máy', async () => {
  for (const home of ['https://vidu.vn/lyson-go/', 'https://moi.vn/']) {
    const shown = [];
    let english = false;
    const sw = {
      URL,
      location: { href: `${home}firebase-messaging-sw.js` },
      importScripts: (...files) =>
        files.forEach((f) => (f === 'push_look.js' ? vm.runInContext(read(f), sw) : assert.ok(read(f)))),
      registration: { showNotification: async (title, options) => shown.push({ title, ...options }) },
      lysonPushLanguage: { english: async (d) => (english && d ? { title: d.title_en, body: d.body_en } : null) },
      firebase: { initializeApp() {}, messaging() {} },
      addEventListener() {},
    };
    sw.self = sw;
    vm.runInContext(read('firebase-messaging-sw.js'), vm.createContext(sw));
    const show = (message) =>
      sw.registration.showNotification('Lý Sơn Go · Không xuất tàu', { body: 'B', tag: 'ferry-status', data: { FCM_MSG: message } });
    await show(closed(ferry));
    english = true;
    await show(ferry);
    english = false;
    await show(closed(own));
    assert.deepEqual(shown.map((n) => [n.title, n.body]), [
      ['Lý Sơn Go · Không xuất tàu', 'B'], ['Ferry times changed', '2 ferries'], ['Lý Sơn Go · Không xuất tàu', 'B'],
    ]);
    // Bấm vào tin thì Firebase mở đường dẫn này. Khác địa chỉ với app thì Firebase bỏ qua, không mở gì.
    assert.deepEqual(shown.map((n) => n.data.FCM_MSG.fcmOptions.link), [`${home}#/ferry`, `${home}#/ferry`, home]);
    for (const n of shown) {
      assert.equal(n.tag, 'ferry-status');
      for (const [k, file] of [['icon', 'icons/Icon-192.png'], ['badge', 'icons/badge-96.png']]) {
        assert.equal(n[k], home + file);
        assert.ok(fs.existsSync(path.join(__dirname, '../web', file)));
      }
    }
  }
});

/** Service worker giả để thử việc bấm vào thông báo. [windows]: các cửa sổ đang mở trên máy. */
async function tap(home, message, windows = []) {
  const done = { opened: [], focused: [], told: [], closed: 0, stopped: 0 };
  const handlers = [];
  let firebaseStarted = false;
  const sw = {
    URL,
    location: { href: `${home}firebase-messaging-sw.js` },
    importScripts: (...files) => files.includes('push_look.js') && vm.runInContext(read('push_look.js'), sw),
    registration: { showNotification: async () => {} },
    firebase: { initializeApp() {}, messaging: () => (firebaseStarted = true) },
    addEventListener: (type, f) => type === 'notificationclick' && handlers.push([f, firebaseStarted]),
    clients: {
      matchAll: async () => windows.map((w) => ({
        visibilityState: 'hidden',
        ...w,
        focus: async function () {
          if (w.stuck) throw new Error('không đưa ra trước được');
          done.focused.push(w.url);
          return this;
        },
        postMessage: (m) => done.told.push(m),
      })),
      openWindow: async (url) => done.opened.push(url),
    },
  };
  sw.self = sw;
  vm.runInContext(read('firebase-messaging-sw.js'), vm.createContext(sw));
  // Phải chạy trước phần của Firebase thì mới chặn được phần đó.
  assert.deepEqual(handlers.map(([, late]) => late), [false]);
  let work;
  handlers[0][0]({
    notification: { data: { FCM_MSG: message }, close: () => done.closed++ },
    stopImmediatePropagation: () => done.stopped++,
    waitUntil: (p) => (work = p),
  });
  await work;
  assert.deepEqual([done.closed, done.stopped], [1, 1]);
  return done;
}

test('bấm vào tin: luôn mở app trên máy này, dù tin ghi địa chỉ khác', async () => {
  for (const home of ['https://vidu.vn/lyson-go/', 'https://moi.vn/']) {
    for (const message of [ferry, closed(ferry)]) {
      assert.deepEqual((await tap(home, message)).opened, [`${home}#/ferry`]);
    }
    assert.deepEqual((await tap(home, closed(request))).opened, [`${home}#/admin/partners`]);
    // Tin không có đường dẫn vẫn mở app.
    assert.deepEqual((await tap(home, { notification: { title: 'A' } })).opened, [home]);
  }
});

test('bấm vào tin khi app còn mở: đưa app ra trước và mở đúng trang; không được thì mở cửa sổ mới', async () => {
  const home = 'https://moi.vn/';
  const two = [{ url: `${home}#/map` }, { url: `${home}#/home`, visibilityState: 'visible' }];
  const r = await tap(home, closed(ferry), two);
  assert.deepEqual([r.focused, r.opened], [[`${home}#/home`], []]);
  const p = openPage();
  p.fromWorker(r.told[0]);
  assert.deepEqual([p.go.location.hash, p.reloads], ['#/ferry', 1]);

  assert.deepEqual((await tap(home, closed(ferry), [{ url: home, stuck: true }])).opened, [`${home}#/ferry`]);
  // Trang khác cùng máy chủ thì không phải app.
  const other = await tap('https://vidu.vn/lyson-go/', closed(ferry), [{ url: 'https://vidu.vn/khac/' }]);
  assert.deepEqual([other.focused, other.opened], [[], ['https://vidu.vn/lyson-go/#/ferry']]);
});
