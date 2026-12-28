# Việc để làm sau

Ghi các việc đã bàn, đã đồng ý hoãn. Muốn làm việc nào thì mở lại mục đó.

## Ảnh 360 tại điểm tham quan

Ngày 27/12/2026: khung xem đã làm xong. Đỉnh Thới Lới có ảnh đầu tiên, chụp từ khu dân cư, xoay được 210 độ. Có ảnh chụp trên đỉnh thì thay tấm này.

**Thêm ảnh cho một nơi**

1. Chụp bằng chế độ Toàn cảnh (Panorama) của điện thoại, quay đủ một vòng. Không cần máy ảnh 360.
2. Đổi ảnh: `python3 tools/pano.py anh.jpg assets/images/sights/ten_360.webp --chan-troi 0.54 --giua 0`. Có nhà riêng trong ảnh thì cắt bằng `--bo`.
3. Thêm `panorama: SightPanorama(...)` vào nơi đó trong `lib/features/sights/data/`, điền ba số vừa in ra và ghi rõ đứng ở đâu mà chụp.
4. Làm 5–6 nơi là đủ: đỉnh Thới Lới (nếu đường đang mở), Cổng Tò Vò, Hang Câu, sân Chùa Hang, ruộng tỏi, bãi biển Đảo Bé.

**Kỹ thuật**

- Phần mềm xem ảnh: Pannellum 2.5.7, giấy phép MIT, chép sẵn trong `web/pano/`, không tải từ trang ngoài.
- Ảnh toàn cảnh của điện thoại nhìn lên xuống được khoảng 58 độ. Muốn thấy cả trời và đất thì cần máy ảnh 360.
- Ảnh rộng 2.576 điểm nặng khoảng 0,1 MB, nhưng phóng to thì mờ. Nên gửi ảnh gốc (dạng tệp), rồi thu về rộng 4.096 điểm.
- Chỉ tải khi khách bấm xem. Máy không xoay được thì hiện ảnh phẳng, kéo ngang.
- Nút "Thêm ảnh thật" của quản trị chỉ nhận ảnh nhỏ, không dùng cho ảnh 360.

**Khi chụp**

- Không vào chỗ đang chặn lối (Chùa Đục, miệng núi Giếng Tiền), chỉ đứng ở nơi được phép.
- Bên trong đình, chùa: hỏi người trông coi trước. Tránh chụp rõ mặt khách.
- Chụp lúc vắng và lặng gió để ảnh ghép không bị lệch.

## Địa chỉ app

Từ 28/12/2026 app nằm ở https://lyson-go.web.app (Firebase Hosting, gói miễn phí). Địa chỉ cũ `duongthinhls93-sudo.github.io/lyson-go` vẫn chạy và mời khách chuyển sang.

Lý do đổi: trên Android, Chrome luôn in địa chỉ trang vào thông báo, kể cả khi app đã đưa ra màn hình chính (mã nguồn Chromium, `StandardNotificationBuilder.setSubText(mOrigin)`). App không tắt được dòng này. Muốn thông báo không có địa chỉ nào thì phải làm app Android cài từ file hoặc Google Play.

- `tools/deploy_web.sh` đưa bản mới lên cả hai nơi. Phần Firebase chạy trong GitHub Actions (`deploy-hosting.yml`).
- Hạn mức miễn phí: 360 MB tải về mỗi ngày. Giọng đọc và bản đồ tải về máy đã lấy từ GitHub Pages để đỡ tốn, nên chưa được tắt trang cũ.
- Đăng nhập Google ở địa chỉ mới cần chủ app thêm `https://lyson-go.web.app/` vào "Authorized redirect URIs" trên Google Cloud.
- Khi không còn máy nào nhận tin ở địa chỉ cũ: đổi `APP_URL` trong `tools/send_push.js`.
- Đông khách thì mua tên miền riêng, hoặc chuyển Firebase sang gói trả theo lượng dùng.
