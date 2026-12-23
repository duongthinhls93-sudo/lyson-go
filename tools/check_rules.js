// Thử quy tắc bảo mật docs/firestore.rules trên bản Firebase giả lập (không đụng dữ liệu thật).
// Cần chạy sẵn: firebase emulators:start --project lyson-go --only auth,firestore
// với cổng auth 9099, firestore 8085 và EMAIL-ADMIN thay bằng chu@vidu.vn.
const AUTH = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';
const DB = 'http://127.0.0.1:8085/v1/projects/lyson-go/databases/(default)/documents';
const json = { 'Content-Type': 'application/json' };
const post = (url, body, headers = json) => fetch(url, { method: 'POST', headers, body: JSON.stringify(body) }).then(r => r.json());

async function user(email, verified = false) {
  const u = await post(`${AUTH}/accounts:signUp?key=x`, { email, password: 'matkhau-thu', returnSecureToken: true });
  if (!verified) return u;
  await post(`${AUTH}/accounts:update`, { localId: u.localId, emailVerified: true }, { ...json, Authorization: 'Bearer owner' });
  return post(`${AUTH}/accounts:signInWithPassword?key=x`, { email, password: 'matkhau-thu', returnSecureToken: true });
}
const call = async (method, path, who, data) => {
  const fields = data && Object.fromEntries(Object.entries(data).map(([k, v]) => [k, { stringValue: v }]));
  const r = await fetch(`${DB}/${path}`, {
    method,
    headers: { ...json, ...(who ? { Authorization: `Bearer ${who.idToken}` } : {}) },
    ...(fields ? { body: JSON.stringify({ fields }) } : {}),
  });
  return r.status === 200 || r.status === 404; // 404: được phép đọc, chỉ là chưa có dữ liệu
};

(async () => {
  await fetch('http://127.0.0.1:8085/emulator/v1/projects/lyson-go/databases/(default)/documents', { method: 'DELETE' });
  await fetch('http://127.0.0.1:9099/emulator/v1/projects/lyson-go/accounts', { method: 'DELETE' });
  const [owner, helper, sneaky, guest] = [await user('chu@vidu.vn'), await user('phu@vidu.vn', true), await user('gia@vidu.vn'), await user('khach@vidu.vn', true)];
  const mine = { favorites: '[]', stamps: '{}', heard: '', trip: '', updated_at: 'x' };
  const sea = { level: 'ok', message: 'Tàu chạy', detail: '' };
  const added = { added_at: 'x' };
  let bad = 0;
  const expect = async (name, want, got) => {
    const ok = (await got) === want;
    if (!ok) bad++;
    console.log(`${ok ? 'ĐÚNG' : 'SAI '} ${want ? 'cho  ' : 'chặn '} ${name}`);
  };
  await expect('ai cũng đọc meta/public', true, call('GET', 'meta/public'));
  await expect('chủ thêm người phụ', true, call('PATCH', 'admins/phu@vidu.vn', owner, added));
  await expect('chủ thêm email chưa xác minh', true, call('PATCH', 'admins/gia@vidu.vn', owner, added));
  await expect('chủ thêm email viết hoa', false, call('PATCH', 'admins/Hoa@vidu.vn', owner, added));
  await expect('chủ thêm chữ không phải email', false, call('PATCH', 'admins/khong-phai-email', owner, added));
  await expect('chủ xem danh sách người phụ', true, call('GET', 'admins', owner));
  await expect('người phụ xem danh sách', false, call('GET', 'admins', helper));
  await expect('người phụ thêm người khác', false, call('PATCH', 'admins/khach@vidu.vn', helper, added));
  await expect('khách tự phong quản trị', false, call('PATCH', 'admins/khach@vidu.vn', guest, added));
  for (const [n, who, admin, own] of [['chủ', owner, true, true], ['người phụ', helper, true, false], ['chưa xác minh', sneaky, false, false], ['khách', guest, false, false], ['chưa đăng nhập', null, false, false]]) {
    await expect(`${n} nhận là quản trị`, admin, call('GET', 'meta/admin', who));
    await expect(`${n} nhận là chủ`, own, call('GET', 'meta/owner', who));
    await expect(`${n} đăng bản tin biển`, admin, call('PATCH', 'status/sea', who, sea));
  }
  await expect('ai cũng đọc bản tin', true, call('GET', 'status/sea'));
  await expect('khách ghi dữ liệu của mình', true, call('PATCH', `users/${guest.localId}`, guest, mine));
  await expect('khách đọc dữ liệu của mình', true, call('GET', `users/${guest.localId}`, guest));
  await expect('khách ghi thêm mục lạ', false, call('PATCH', `users/${guest.localId}`, guest, { ...mine, role: 'admin' }));
  await expect('khách ghi quá dài', false, call('PATCH', `users/${guest.localId}`, guest, { ...mine, trip: 'x'.repeat(20001) }));
  await expect('chủ đọc dữ liệu của khách', false, call('GET', `users/${guest.localId}`, owner));
  await expect('người lạ đọc dữ liệu của khách', false, call('GET', `users/${guest.localId}`));
  await expect('liệt kê mọi khách', false, call('GET', 'users', owner));
  await expect('người khác xoá dữ liệu của khách', false, call('DELETE', `users/${guest.localId}`, helper));
  await expect('khách xoá dữ liệu của mình', true, call('DELETE', `users/${guest.localId}`, guest));
  await expect('chủ gỡ người phụ', true, call('DELETE', 'admins/phu@vidu.vn', owner));
  await expect('người phụ đã bị gỡ', false, call('PATCH', 'status/sea', helper, sea));
  console.log(bad ? `${bad} chỗ SAI` : 'Tất cả đúng');
  process.exitCode = bad ? 1 : 0;
})();
