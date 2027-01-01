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
  const fields = data && Object.fromEntries(Object.entries(data).map(([k, v]) => [k, Number.isInteger(v) ? { integerValue: `${v}` } : typeof v === 'number' ? { doubleValue: v } : typeof v === 'boolean' ? { booleanValue: v } : { stringValue: v }]));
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
  // Cơ sở dịch vụ
  const lam = await user('coso@vidu.vn', true), ngheo = await user('chuaxacminh@vidu.vn');
  const info = { phone: '0912 345 678', price: '250.000đ / đêm', hours: '', description: '', status: 'open', status_at: 'x', updated_at: 'x' };
  const ask = (email, more) => ({ place: 'h1', name: 'Nhà A', category: 'stay', area: 'An Hải', phone: '0912 345 678', email, created_at: 'x', ...more });
  const runs = { places: 'h1,c1a2', added_at: 'x' };
  await expect('ai cũng đọc meta/kinds', true, call('GET', 'meta/kinds'));
  for (const category of ['pharmacy', 'fuel']) {
    await expect(`cơ sở ${category} gửi yêu cầu`, true, call('PATCH', `partner_requests/${lam.localId}`, lam, ask('coso@vidu.vn', { place: '', category })));
    await expect(`chủ thêm cơ sở ${category}`, true, call('PATCH', 'places/c7', owner, { name: 'Nơi C', category, area: 'An Hải', added_at: 'x' }));
    await expect(`khách thêm cơ sở ${category}`, false, call('PATCH', 'places/c8', guest, { name: 'Nơi C', category, area: 'An Hải', added_at: 'x' }));
  }
  const pin = category => call('PATCH', 'map_points/p7', owner, { name: 'Nơi C', category, lat: 15.375, lng: 109.112 });
  await expect('chủ ghim tiệm thuốc lên bản đồ', true, pin('pharmacy'));
  await expect('chủ ghim cây xăng lên bản đồ', true, pin('fuel'));
  await expect('chủ ghim loại lạ', false, pin('bank'));
  await expect('gửi yêu cầu loại lạ', false, call('PATCH', `partner_requests/${lam.localId}`, lam, ask('coso@vidu.vn', { category: 'bank' })));
  await expect('ai cũng đọc meta/partners', true, call('GET', 'meta/partners'));
  await expect('cơ sở gửi yêu cầu', true, call('PATCH', `partner_requests/${lam.localId}`, lam, ask('coso@vidu.vn')));
  await expect('gửi yêu cầu bằng email người khác', false, call('PATCH', `partner_requests/${lam.localId}`, lam, ask('khach@vidu.vn')));
  await expect('gửi yêu cầu vào chỗ người khác', false, call('PATCH', `partner_requests/${guest.localId}`, lam, ask('coso@vidu.vn')));
  await expect('gửi yêu cầu có mục lạ', false, call('PATCH', `partner_requests/${lam.localId}`, lam, ask('coso@vidu.vn', { ok: '1' })));
  await expect('gửi yêu cầu số điện thoại sai', false, call('PATCH', `partner_requests/${lam.localId}`, lam, ask('coso@vidu.vn', { phone: 'http://x' })));
  await expect('chưa xác minh email mà gửi yêu cầu', false, call('PATCH', `partner_requests/${ngheo.localId}`, ngheo, ask('chuaxacminh@vidu.vn')));
  await expect('cơ sở xem yêu cầu của mình', true, call('GET', `partner_requests/${lam.localId}`, lam));
  await expect('khách xem yêu cầu của người khác', false, call('GET', `partner_requests/${lam.localId}`, guest));
  await expect('chủ xem mọi yêu cầu', true, call('GET', 'partner_requests', owner));
  await expect('người phụ xem mọi yêu cầu', false, call('GET', 'partner_requests', helper));
  await expect('cơ sở sửa khi chưa duyệt', false, call('PATCH', 'place_info/h1', lam, info));
  await expect('cơ sở tự duyệt mình', false, call('PATCH', 'partners/coso@vidu.vn', lam, runs));
  await expect('người phụ duyệt cơ sở', false, call('PATCH', 'partners/coso@vidu.vn', helper, runs));
  await expect('chủ duyệt cơ sở', true, call('PATCH', 'partners/coso@vidu.vn', owner, runs));
  await expect('chủ duyệt email chưa xác minh', true, call('PATCH', 'partners/chuaxacminh@vidu.vn', owner, runs));
  await expect('chủ ghi mã cơ sở sai dạng', false, call('PATCH', 'partners/coso@vidu.vn', owner, { ...runs, places: 'h1, h2' }));
  await expect('cơ sở xem quyền của mình', true, call('GET', 'partners/coso@vidu.vn', lam));
  await expect('khách xem quyền của cơ sở', false, call('GET', 'partners/coso@vidu.vn', guest));
  await expect('cơ sở xem danh sách cơ sở', false, call('GET', 'partners', lam));
  await expect('cơ sở sửa đúng chỗ của mình', true, call('PATCH', 'place_info/h1', lam, info));
  await expect('cơ sở sửa chỗ thứ hai của mình', true, call('PATCH', 'place_info/c1a2', lam, info));
  await expect('cơ sở sửa chỗ người khác', false, call('PATCH', 'place_info/h2', lam, info));
  await expect('mã gần giống mã của mình', false, call('PATCH', 'place_info/c1', lam, info));
  await expect('chưa xác minh mà sửa', false, call('PATCH', 'place_info/h1', ngheo, info));
  await expect('khách sửa cơ sở', false, call('PATCH', 'place_info/h1', guest, info));
  await expect('người lạ sửa cơ sở', false, call('PATCH', 'place_info/h1', null, info));
  await expect('người phụ sửa cơ sở', true, call('PATCH', 'place_info/h1', helper, info));
  await expect('cơ sở ghi mục lạ', false, call('PATCH', 'place_info/h1', lam, { ...info, name: 'Tên khác' }));
  await expect('cơ sở ghi tình trạng lạ', false, call('PATCH', 'place_info/h1', lam, { ...info, status: 'free' }));
  await expect('cơ sở ghi giới thiệu quá dài', false, call('PATCH', 'place_info/h1', lam, { ...info, description: 'x'.repeat(601) }));
  await expect('cơ sở xoá thông tin', false, call('DELETE', 'place_info/h1', lam));
  await expect('ai cũng đọc thông tin cơ sở', true, call('GET', 'place_info'));
  // Dấu xác minh và ảnh cơ sở
  const check = { verified_at: 'x' }, photo = { jpeg: '/9j/', updated_at: 'x' };
  await expect('ai cũng đọc meta/cards', true, call('GET', 'meta/cards'));
  await expect('chủ đánh dấu xác minh', true, call('PATCH', 'place_checks/h1', owner, check));
  await expect('người phụ đánh dấu xác minh', true, call('PATCH', 'place_checks/h2', helper, check));
  await expect('cơ sở tự nhận đã xác minh', false, call('PATCH', 'place_checks/h1', lam, check));
  await expect('khách đánh dấu xác minh', false, call('PATCH', 'place_checks/h1', guest, check));
  await expect('dấu xác minh có mục lạ', false, call('PATCH', 'place_checks/h1', owner, { ...check, by: 'x' }));
  await expect('ai cũng đọc dấu xác minh', true, call('GET', 'place_checks'));
  await expect('cơ sở bỏ dấu xác minh', false, call('DELETE', 'place_checks/h1', lam));
  await expect('chủ bỏ dấu xác minh', true, call('DELETE', 'place_checks/h1', owner));
  await expect('cơ sở đưa ảnh của mình', true, call('PATCH', 'place_photos/h1', lam, photo));
  await expect('cơ sở đưa ảnh vào chỗ người khác', false, call('PATCH', 'place_photos/h2', lam, photo));
  await expect('chưa xác minh email mà đưa ảnh', false, call('PATCH', 'place_photos/h1', ngheo, photo));
  await expect('khách đưa ảnh', false, call('PATCH', 'place_photos/h1', guest, photo));
  await expect('người phụ đưa ảnh', true, call('PATCH', 'place_photos/h2', helper, photo));
  await expect('ảnh nặng nhất cho phép', true, call('PATCH', 'place_photos/h1', lam, { ...photo, jpeg: 'x'.repeat(160000) }));
  await expect('ảnh quá nặng', false, call('PATCH', 'place_photos/h1', lam, { ...photo, jpeg: 'x'.repeat(160001) }));
  await expect('ảnh có mục lạ', false, call('PATCH', 'place_photos/h1', lam, { ...photo, email: 'x' }));
  await expect('ai cũng đọc ảnh, chỉ lấy giờ đổi', true, call('GET', 'place_photos?mask.fieldPaths=updated_at'));
  await expect('khách xoá ảnh', false, call('DELETE', 'place_photos/h1', guest));
  await expect('cơ sở xoá ảnh của mình', true, call('DELETE', 'place_photos/h1', lam));
  // Đánh giá đã xác thực: lúc này cơ sở coso@vidu.vn đang quản lý h1
  await expect('ai cũng đọc meta/reviews', true, call('GET', 'meta/reviews'));
  const code = { code: 'ABCD2345', updated_at: 'x' };
  await expect('cơ sở tạo mã của mình', true, call('PATCH', 'place_codes/h1', lam, code));
  await expect('cơ sở tạo mã chỗ người khác', false, call('PATCH', 'place_codes/h2', lam, code));
  await expect('quản trị tạo mã', true, call('PATCH', 'place_codes/h2', helper, { ...code, code: 'WXYZ6789' }));
  await expect('mã sai dạng', false, call('PATCH', 'place_codes/h1', lam, { ...code, code: 'abc' }));
  await expect('cơ sở xem mã của mình', true, call('GET', 'place_codes/h1', lam));
  await expect('khách xem mã', false, call('GET', 'place_codes/h1', guest));
  await expect('người lạ xem mã', false, call('GET', 'place_codes/h1'));
  await expect('liệt kê mã', false, call('GET', 'place_codes', guest));
  const visit = (place, who = guest) => `users/${who.localId}/visits/${place}`;
  const gps = { how: 'gps', code: '', at: 'x' }, scan = { how: 'code', code: 'ABCD2345', at: 'x' };
  const said = (place, more) => ({ place, stars: 4, text: 'Phòng sạch', name: 'Lan', how: 'code', created_at: 'x', updated_at: 'x', ...more });
  const review = (place, who = guest) => `reviews/${place}_${who.localId}`;
  await expect('viết khi chưa đến', false, call('PATCH', review('h1'), guest, said('h1')));
  await expect('khách dùng mã sai', false, call('PATCH', visit('h1'), guest, { ...scan, code: 'ABCD2346' }));
  await expect('khách dùng mã của cơ sở khác', false, call('PATCH', visit('h2'), guest, scan));
  await expect('khách dùng mã khi cơ sở chưa có mã', false, call('PATCH', visit('h3'), guest, scan));
  await expect('khách nhận là có mã mà để trống', false, call('PATCH', visit('h3'), guest, { ...scan, code: '' }));
  await expect('khách quét đúng mã', true, call('PATCH', visit('h1'), guest, scan));
  await expect('khách xác nhận bằng vị trí', true, call('PATCH', visit('h2'), guest, gps));
  await expect('ghi vị trí kèm mã', false, call('PATCH', visit('h2'), guest, { ...gps, code: 'ABCD2345' }));
  await expect('chưa đăng nhập mà xác nhận', false, call('PATCH', visit('h1'), null, scan));
  await expect('chưa xác minh email mà xác nhận', false, call('PATCH', visit('h1', ngheo), ngheo, scan));
  await expect('xác nhận hộ người khác', false, call('PATCH', visit('h1', lam), guest, scan));
  await expect('khách xem nơi mình đã đến', true, call('GET', `users/${guest.localId}/visits`, guest));
  await expect('chủ xem nơi khách đã đến', false, call('GET', `users/${guest.localId}/visits`, owner));
  await expect('khách viết sau khi quét mã', true, call('PATCH', review('h1'), guest, said('h1')));
  await expect('khách sửa đánh giá của mình', true, call('PATCH', review('h1'), guest, said('h1', { stars: 5 })));
  await expect('sửa cả ngày viết', false, call('PATCH', review('h1'), guest, said('h1', { created_at: 'y' })));
  await expect('đến bằng vị trí mà nhận là có mã', false, call('PATCH', review('h2'), guest, said('h2')));
  await expect('khách viết sau khi xác nhận vị trí', true, call('PATCH', review('h2'), guest, said('h2', { how: 'gps', text: '' })));
  await expect('viết cho cơ sở này ở mã của cơ sở khác', false, call('PATCH', review('h2'), guest, said('h1')));
  await expect('viết đánh giá thứ hai', false, call('PATCH', `reviews/h1_2_${guest.localId}`, guest, said('h1')));
  await expect('viết thay người khác', false, call('PATCH', review('h1', lam), guest, said('h1')));
  await expect('chưa đăng nhập mà viết', false, call('PATCH', review('h1'), null, said('h1')));
  for (const [n, more] of [['0 sao', { stars: 0 }], ['6 sao', { stars: 6 }], ['sao dạng chữ', { stars: '5' }], ['bài quá dài', { text: 'x'.repeat(601) }],
    ['có đường dẫn', { text: 'Xem\nHTTPS://quangcao.vn' }], ['có đường dẫn www', { text: 'vào www.quangcao.vn' }], ['không có tên', { name: '  ' }], ['tên quá dài', { name: 'x'.repeat(41) }], ['mục lạ', { email: 'x' }]]) {
    await expect(`viết với ${n}`, false, call('PATCH', review('h1'), guest, said('h1', more)));
  }
  // Cơ sở đứng tại chỗ mình, có mã của mình, vẫn không tự khen được
  await expect('cơ sở tự xác nhận', true, call('PATCH', visit('h1', lam), lam, scan));
  await expect('cơ sở tự đánh giá mình', false, call('PATCH', review('h1', lam), lam, said('h1')));
  await expect('cơ sở xoá đánh giá của khách', false, call('DELETE', review('h1'), lam));
  await expect('khách khác xoá đánh giá', false, call('DELETE', review('h1'), sneaky));
  await expect('ai cũng đọc đánh giá', true, call('GET', 'reviews'));
  const report = { reason: 'false', at: 'x' }, reported = `review_reports/h1_${guest.localId}`;
  await expect('người đăng nhập báo đánh giá sai', true, call('PATCH', reported, lam, report));
  await expect('chưa đăng nhập mà báo', false, call('PATCH', reported, null, report));
  await expect('báo với lý do lạ', false, call('PATCH', reported, lam, { ...report, reason: 'Gọi 0912' }));
  await expect('báo đánh giá không có', false, call('PATCH', 'review_reports/h9_khongco', lam, report));
  await expect('cơ sở xem các tin báo', false, call('GET', 'review_reports', lam));
  await expect('quản trị xem các tin báo', true, call('GET', 'review_reports', helper));
  await expect('quản trị giữ lại đánh giá', true, call('DELETE', reported, helper));
  const ban = `review_bans/h1_${guest.localId}`;
  await expect('khách tự chặn người khác', false, call('PATCH', ban, guest, { at: 'x' }));
  await expect('quản trị chặn viết lại', true, call('PATCH', ban, helper, { at: 'x' }));
  await expect('quản trị xoá đánh giá', true, call('DELETE', review('h1'), helper));
  await expect('bị gỡ rồi viết lại', false, call('PATCH', review('h1'), guest, said('h1')));
  await expect('khách xem mình có bị gỡ không', true, call('GET', ban, guest));
  await expect('người khác xem ai bị gỡ', false, call('GET', ban, lam));
  await expect('khách tự bỏ chặn', false, call('DELETE', ban, guest));
  await expect('quản trị bỏ chặn', true, call('DELETE', ban, owner));
  await expect('đổi mã ở quầy', true, call('PATCH', 'place_codes/h1', lam, { ...code, code: 'NEWC2345' }));
  await expect('mã cũ hết dùng', false, call('PATCH', visit('h1'), guest, scan));
  await expect('đã đến từ trước thì vẫn viết được', true, call('PATCH', review('h1'), guest, said('h1')));
  await expect('khách xoá đánh giá của mình', true, call('DELETE', review('h1'), guest));
  await expect('khách xoá nơi mình đã đến', true, call('DELETE', visit('h1'), guest));
  await expect('xoá nơi đã đến rồi viết', false, call('PATCH', review('h1'), guest, said('h1')));
  await expect('xoá đánh giá chưa từng có', true, call('DELETE', review('h7'), guest));
  // Điện thoại của chủ app nhận tin có yêu cầu mới
  const phone = 'ma-may-cua-chu-app-0001', device = { token: phone, platform: 'web', updated_at: 'x' };
  const at = `owner_devices/${phone}`;
  await expect('ai cũng đọc meta/alerts', true, call('GET', 'meta/alerts'));
  await expect('khách tự thêm máy nhận tin', false, call('PATCH', at, guest, device));
  await expect('người phụ tự thêm máy nhận tin', false, call('PATCH', at, helper, device));
  await expect('chưa đăng nhập mà thêm máy nhận tin', false, call('PATCH', at, null, device));
  await expect('chủ thêm máy nhận tin', true, call('PATCH', at, owner, device));
  await expect('chủ thêm máy với mã khác tên', false, call('PATCH', at, owner, { ...device, token: 'x'.repeat(30) }));
  await expect('chủ thêm máy có mục lạ', false, call('PATCH', at, owner, { ...device, email: 'x' }));
  await expect('chủ thêm mã quá ngắn', false, call('PATCH', 'owner_devices/ngan', owner, { ...device, token: 'ngan' }));
  await expect('xem máy của chủ', false, call('GET', at));
  await expect('liệt kê máy của chủ', false, call('GET', 'owner_devices', helper));
  await expect('đăng xuất rồi vẫn gỡ được máy', true, call('DELETE', at));
  await expect('khách đọc sổ của máy chủ', false, call('GET', 'bot/partner_alerts', guest));
  await expect('khách ghi sổ của máy chủ', false, call('PATCH', 'bot/partner_alerts', guest, { told: '{}' }));
  const place = { name: 'Nhà B', category: 'stay', area: 'An Hải', added_at: 'x' };
  await expect('cơ sở tự thêm vào app', false, call('PATCH', 'places/c9', lam, place));
  await expect('chủ thêm cơ sở mới', true, call('PATCH', 'places/c9', owner, place));
  await expect('ai cũng đọc cơ sở mới', true, call('GET', 'places'));
  await expect('ai cũng đọc meta/edits', true, call('GET', 'meta/edits'));
  const more = { ...place, address: 'Gần chợ', tags: 'Đón cảng · Bữa sáng' };
  await expect('chủ sửa địa chỉ, điểm nổi bật của cơ sở có sẵn', true, call('PATCH', 'places/h1', owner, more));
  await expect('chủ ẩn cơ sở có sẵn', true, call('PATCH', 'places/h1', owner, { ...more, hidden: true }));
  await expect('ẩn mà ghi chữ thay cho đúng hoặc sai', false, call('PATCH', 'places/h1', owner, { ...more, hidden: 'true' }));
  await expect('địa chỉ quá dài', false, call('PATCH', 'places/h1', owner, { ...more, address: 'x'.repeat(121) }));
  await expect('điểm nổi bật quá dài', false, call('PATCH', 'places/h1', owner, { ...more, tags: 'x'.repeat(121) }));
  await expect('cơ sở có mục lạ', false, call('PATCH', 'places/h1', owner, { ...more, email: 'x' }));
  for (const [n, who] of [['người phụ', helper], ['chủ cơ sở', lam], ['khách', guest], ['chưa đăng nhập', null]]) {
    await expect(`${n} sửa tên, địa chỉ cơ sở`, false, call('PATCH', 'places/h1', who, more));
    await expect(`${n} ẩn cơ sở`, false, call('PATCH', 'places/h1', who, { ...more, hidden: true }));
    await expect(`${n} xoá cơ sở`, false, call('DELETE', 'places/h1', who));
  }
  await expect('người phụ sửa số điện thoại, giá', true, call('PATCH', 'place_info/h2', helper, info));
  await expect('người phụ bỏ ghim trên bản đồ', true, call('DELETE', 'map_points/p7', helper));
  await expect('chủ xoá cơ sở', true, call('DELETE', 'places/h1', owner));
  await expect('chủ gỡ cơ sở', true, call('DELETE', 'partners/coso@vidu.vn', owner));
  await expect('cơ sở đã gỡ còn sửa', false, call('PATCH', 'place_info/h1', lam, info));
  await expect('cơ sở huỷ yêu cầu', true, call('DELETE', `partner_requests/${lam.localId}`, lam));
  await expect('xoá quyền khi chưa từng có', true, call('DELETE', 'partners/khach@vidu.vn', guest));
  // Cài đặt của app và tin chủ app soạn
  const set = { owner_name: 'Lan', owner_contact: 'Zalo 0912', switches: 'forecast:on', updated_at: 'x' };
  const mail = { to: 'me', title: '', body: 'Mai tàu chạy lại', state: 'waiting', created_at: 'x' };
  await expect('ai cũng đọc meta/settings', true, call('GET', 'meta/settings'));
  await expect('chủ sửa cài đặt', true, call('PATCH', 'settings/app', owner, set));
  await expect('chủ thêm mục lạ vào cài đặt', false, call('PATCH', 'settings/app', owner, { ...set, la: 'x' }));
  await expect('chủ ghi tên quá dài', false, call('PATCH', 'settings/app', owner, { ...set, owner_name: 'x'.repeat(61) }));
  await expect('ai cũng đọc cài đặt', true, call('GET', 'settings/app'));
  await expect('chủ soạn tin', true, call('PATCH', 'outbox/m1', owner, mail));
  await expect('chủ sửa tin đã soạn', false, call('PATCH', 'outbox/m1', owner, { ...mail, state: 'sent' }));
  await expect('chủ soạn tin trống', false, call('PATCH', 'outbox/m2', owner, { ...mail, body: ' ' }));
  await expect('chủ soạn tin quá dài', false, call('PATCH', 'outbox/m2', owner, { ...mail, body: 'x'.repeat(201) }));
  await expect('chủ xem tin đã soạn', true, call('GET', 'outbox', owner));
  for (const [n, who] of [['người phụ', helper], ['khách', guest], ['chưa đăng nhập', null]]) {
    await expect(`${n} sửa cài đặt`, false, call('PATCH', 'settings/app', who, set));
    await expect(`${n} soạn tin`, false, call('PATCH', 'outbox/m3', who, mail));
    await expect(`${n} xem tin đã soạn`, false, call('GET', 'outbox', who));
    await expect(`${n} xoá tin`, false, call('DELETE', 'outbox/m1', who));
  }
  await expect('chủ huỷ tin', true, call('DELETE', 'outbox/m1', owner));
  await expect('chủ gỡ người phụ', true, call('DELETE', 'admins/phu@vidu.vn', owner));
  await expect('người phụ đã bị gỡ', false, call('PATCH', 'status/sea', helper, sea));
  console.log(bad ? `${bad} chỗ SAI` : 'Tất cả đúng');
  process.exitCode = bad ? 1 : 0;
})();
