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

## Đổi địa chỉ app

Chờ chủ app chọn. Trên Android, Chrome luôn in địa chỉ trang vào thông báo, kể cả khi app đã đưa ra màn hình chính (đọc trong mã nguồn Chromium, `StandardNotificationBuilder.setSubText(mOrigin)`). App không tắt được dòng này, chỉ đổi được địa chỉ cho dễ nhận ra. iPhone chỉ hiện tên app.

- Cách 1: tên miền riêng, trỏ về GitHub Pages.
- Cách 2: lập một tổ chức trên GitHub mang tên app, miễn phí.
- Nên đổi trước khi in mã QR và mời khách, vì khách phải bật lại thông báo và đưa app ra màn hình chính lần nữa. Dữ liệu chỉ lưu trong máy không tự chuyển sang địa chỉ mới.
- Nơi cần sửa: `git grep github.io`, đường dẫn gốc trong `tools/build_web.sh`, tên miền được phép đăng nhập trong Firebase, trang chuyển hướng ở địa chỉ cũ.
