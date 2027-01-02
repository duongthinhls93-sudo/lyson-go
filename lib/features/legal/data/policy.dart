import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';

/// Nội dung trang "Quyền riêng tư và điều khoản".
///
/// Mỗi câu ở đây phải đúng với việc app thật sự làm. Thêm một nơi lưu, một thứ gửi đi
/// hoặc một dịch vụ mới thì sửa luôn ở đây và đổi [policyUpdated].
/// Quyền của khách theo Điều 4 Luật Bảo vệ dữ liệu cá nhân số 91/2025/QH15, hiệu lực 1/1/2026.
final policyUpdated = DateTime(2027, 1, 2);

class PolicyPart {
  final IconData icon;
  final String title;
  final List<String> lines;
  const PolicyPart(this.icon, this.title, this.lines);
}

List<(IconData, String)> get privacySummary => [
      (LucideIcons.userRoundX, say('Dùng app không cần tài khoản.', 'You can use the app without an account.')),
      (
        LucideIcons.mapPin,
        say('Vị trí chỉ dùng trên máy bạn, không lưu và không gửi đi.',
            'Your location is only used on your phone. It is not saved or sent.')
      ),
      (
        LucideIcons.eyeOff,
        say('Không quảng cáo, không bán dữ liệu, không gắn công cụ theo dõi.',
            'No ads, no selling of data, no tracking tools.')
      ),
      (LucideIcons.trash2, say('Bạn tự xem, sửa và xoá dữ liệu ngay trong app.', 'You can see, change and delete your data in the app.')),
    ];

List<PolicyPart> get privacyParts => [
      PolicyPart(LucideIcons.smartphone, say('Dữ liệu nằm trên máy bạn', 'Data on your phone'), [
        say('Địa điểm đã lưu, con dấu, bài đã nghe, chuyến đi, nhật ký, danh sách chuẩn bị, sổ chia tiền, nơi bạn xác nhận đã đến, đánh giá viết dở và tên trên ảnh kỷ niệm.',
            'Saved places, stamps, audio guides you have heard, your trip, diary, packing list, shared expenses, places you confirmed you visited, unfinished reviews and the name on your souvenir photo.'),
        say('Các lựa chọn như ngôn ngữ và giọng đọc.', 'Choices such as the language and the voice.'),
        say('Khi bạn chưa đăng nhập, app không gửi các dữ liệu này đi đâu.', 'While you are signed out, the app does not send any of this anywhere.'),
        say('Mã QR và đường dẫn chia sẻ chuyến đi chứa ngày đi, số người, giờ tàu và các nơi bạn chọn. Ai có đường dẫn đều xem được. Ngân sách và ghi chú không gửi theo.',
            'The QR code and link for sharing a trip hold the dates, number of people, ferry times and the places you chose. Anyone with the link can see them. Your budget and notes are left out.'),
      ]),
      PolicyPart(LucideIcons.circleUserRound, say('Khi bạn tạo tài khoản', 'When you create an account'), [
        say('App lưu tên, email, địa điểm đã lưu, con dấu, bài đã nghe và chuyến đi, kể cả ngân sách và ghi chú. Dữ liệu này để giữ cho bạn khi đổi máy.',
            'The app stores your name, email, saved places, stamps, audio guides you have heard and your trip, including its budget and notes. This keeps your data when you change phones.'),
        say('Email dùng để đăng nhập, xác minh và đặt lại mật khẩu.', 'Your email is used to sign in, verify the account and reset your password.'),
        say('Firebase của Google giữ mật khẩu ở dạng đã mã hoá. Người làm app không xem được mật khẩu của bạn.',
            'Google Firebase keeps your password in scrambled form. The people who run the app cannot see it.'),
        say('Nếu bạn đăng nhập bằng Google, Google chuyển thêm ảnh đại diện. App không dùng ảnh này.',
            'If you sign in with Google, Google also passes on your profile picture. The app does not use it.'),
        say('Nhật ký, sổ chia tiền và danh sách chuẩn bị không gửi lên tài khoản.',
            'Your diary, shared expenses and packing list are not sent to your account.'),
        say('Khách khác không xem được. Chỉ người quản lý Firebase của app có thể xem.',
            "Other guests cannot see it. Only the person who runs the app's Firebase can."),
      ]),
      PolicyPart(LucideIcons.star, say('Khi bạn viết đánh giá', 'When you write a review'), [
        say('Ai cũng đọc được số sao, lời viết, tên bạn chọn để hiện, ngày viết và cách bạn xác nhận đã đến (quét mã hoặc vị trí).',
            'Anyone can read the stars, your words, the name you chose to show, the date and how you confirmed your visit (code or location).'),
        say('Đánh giá gắn với một mã tài khoản ngẫu nhiên, không kèm email.', 'A review is tied to a random account code. Your email is not shown.'),
        say('Tài khoản của bạn có danh sách cơ sở đã đến, để biết đánh giá là thật. App không lưu toạ độ.',
            'Your account keeps a list of the businesses you visited, to show that the review is real. No coordinates are stored.'),
      ]),
      PolicyPart(LucideIcons.bell, say('Khi bạn bật thông báo tàu', 'When you turn on ferry alerts'), [
        say('App lưu mã nhận tin của máy, loại máy và ngày cập nhật, để gửi tin tàu cho bạn. Không kèm tên, email hay tài khoản.',
            'The app stores a message code for your phone, the type of phone and the date, so it can send you ferry news. No name, email or account is attached.'),
        say('Tắt thông báo thì app gỡ mã này.', 'Turning alerts off removes the code.'),
      ]),
      PolicyPart(LucideIcons.mapPin, say('Vị trí và máy ảnh', 'Location and camera'), [
        say('App chỉ dùng vị trí khi bạn cho phép: chỉ đường, tính khoảng cách, đóng dấu, xác nhận đã đến và báo khi gần điểm tham quan.',
            'The app only uses your location if you allow it: for directions, distances, stamps, confirming a visit and telling you when a sight is near.'),
        say('Vị trí chỉ nằm trong bộ nhớ lúc app đang mở. App không lưu và không gửi đi.',
            'Your location stays in memory while the app is open. The app does not save it or send it.'),
        say('Máy ảnh chỉ dùng để quét mã QR. Ảnh kỷ niệm được ghép ngay trên máy bạn, không gửi đi.',
            'The camera is only used to scan QR codes. Souvenir photos are made on your phone and are not sent.'),
      ]),
      PolicyPart(LucideIcons.store, say('Khi bạn là cơ sở dịch vụ', 'When you run a business'), [
        say('Yêu cầu nhận cơ sở gồm tên cơ sở, loại dịch vụ, khu vực, số điện thoại và email của bạn. Chỉ bạn và chủ app xem được.',
            'A request to manage a business holds its name, type, area, phone number and your email. Only you and the app owner can see it.'),
        say('Với cơ sở mới, số điện thoại này hiện cho khách sau khi được duyệt.',
            'For a new business, this phone number is shown to guests once it is approved.'),
        say('Những gì bạn đăng cho cơ sở, như số điện thoại, giá, giờ mở cửa, mô tả và ảnh, thì khách nào cũng xem được.',
            'What you post for the business, such as phone number, prices, hours, description and photo, can be seen by every guest.'),
      ]),
      PolicyPart(LucideIcons.globe, say('Các bên khác', 'Other services'), [
        say('Firebase của Google là nơi đặt app, giữ tài khoản, bản sao lưu, đánh giá và gửi thông báo. Máy chủ có thể nằm ngoài Việt Nam.',
            'Google Firebase hosts the app, holds accounts, backups and reviews, and delivers alerts. Its servers may be outside Vietnam.'),
        say('GitHub giữ lịch tàu, danh sách bài báo về Lý Sơn, giọng đọc để tải về máy và chạy phần tự gửi tin tàu.',
            'GitHub holds the ferry times, the list of news articles about Lý Sơn and the audio downloads, and runs the automatic ferry alerts.'),
        say('Open-Meteo gửi dự báo thời tiết. App chỉ hỏi cho đảo Lý Sơn, không gửi vị trí của bạn.',
            'Open-Meteo sends the weather forecast. The app only asks about Lý Sơn island and does not send your location.'),
        say('Google Maps và Zalo chỉ mở khi bạn bấm, và theo quy định riêng của họ.',
            'Google Maps and Zalo only open when you tap them, and follow their own rules.'),
        say('Giống mọi trang web, các bên này thấy địa chỉ mạng (IP) của máy bạn.',
            'As with any website, these services see the network (IP) address of your phone.'),
      ]),
      PolicyPart(LucideIcons.clock, say('Giữ trong bao lâu', 'How long data is kept'), [
        say('Trên máy: tới khi bạn xoá trong app hoặc xoá dữ liệu trình duyệt.', 'On your phone: until you delete it in the app or clear your browser data.'),
        say('Tài khoản và bản sao lưu: tới khi bạn xoá tài khoản.', 'Account and backup: until you delete your account.'),
        say('Đánh giá: tới khi bạn xoá đánh giá hoặc xoá tài khoản.', 'Reviews: until you delete the review or your account.'),
        say('Mã nhận tin: tới khi bạn tắt thông báo hoặc mã hết hạn.', 'Message code: until you turn alerts off or the code expires.'),
        say('Sau khi xoá, Google có thể còn giữ bản dự phòng thêm một thời gian.', 'After you delete something, Google may keep a safety copy for a while.'),
      ]),
      PolicyPart(LucideIcons.shieldCheck, say('Quyền của bạn', 'Your rights'), [
        say('Luật Bảo vệ dữ liệu cá nhân (số 91/2025/QH15) cho bạn quyền được biết, đồng ý hoặc rút lại đồng ý, xem, sửa, xin bản sao, yêu cầu xoá, hạn chế hoặc phản đối việc dùng dữ liệu của mình. Bạn cũng có quyền khiếu nại.',
            "Vietnam's personal data protection law (no. 91/2025/QH15) gives you the right to be informed, to agree or withdraw your agreement, to see, correct and get a copy of your data, and to ask for it to be deleted, limited or no longer used. You may also file a complaint."),
        say('Rút lại đồng ý bằng cách xoá tài khoản, tắt thông báo, hoặc tắt quyền vị trí trong cài đặt máy.',
            'You can withdraw your agreement by deleting your account, turning alerts off, or turning off location access in your phone settings.'),
        say('Nếu bạn dưới 16 tuổi, hãy hỏi cha mẹ hoặc người giám hộ trước khi tạo tài khoản.',
            'If you are under 16, ask a parent or guardian before you create an account.'),
      ]),
      PolicyPart(LucideIcons.messageCircle, say('Người phụ trách và liên hệ', 'Who runs the app, and contact'), [
        say('Lý Sơn Go do ${AppOwner.name.isEmpty ? 'người dân trên đảo Lý Sơn' : AppOwner.name} làm và vận hành.',
            'Lý Sơn Go is made and run by ${AppOwner.name.isEmpty ? 'people who live on Lý Sơn island' : AppOwner.name}.'),
        if (AppOwner.contact.isEmpty)
          say('Địa chỉ liên hệ đang được bổ sung. Trong lúc chờ, bạn dùng các nút ở mục Tự quản lý dữ liệu để xem, sửa và xoá.',
              'A contact address will be added here. Until then, use the buttons under Manage your data to see, change and delete it.')
        else
          say('Hỏi hoặc yêu cầu về dữ liệu của bạn: ${AppOwner.contact}', 'Questions or requests about your data: ${AppOwner.contact}'),
      ]),
    ];

List<(IconData, String)> get termsSummary => [
      (
        LucideIcons.info,
        say('App miễn phí và chỉ cung cấp thông tin. App không bán vé, không thu tiền.',
            'The app is free and only gives information. It does not sell tickets or take payments.')
      ),
      (
        LucideIcons.ship,
        say('Giờ tàu cần kiểm tra lại với cảng Sa Kỳ trước khi đi.', 'Please check with Sa Kỳ port for ferry times before you go.')
      ),
      (
        LucideIcons.phone,
        say('Hỏi lại cơ sở về giá, phòng trống và giờ mở cửa.', 'Ask the business about prices, free rooms and opening hours.')
      ),
      (
        LucideIcons.triangleAlert,
        say('Làm theo biển báo và người có trách nhiệm tại chỗ.', 'Follow the signs and the people in charge on site.')
      ),
    ];

List<PolicyPart> get termsParts => [
      PolicyPart(LucideIcons.ship, say('Giờ tàu và thời tiết', 'Ferry times and weather'), [
        say('Lịch tàu lấy từ trang cangsaky.com.vn và có thể cập nhật chậm. Luôn cần kiểm tra lại với cảng Sa Kỳ.',
            'Ferry times come from cangsaky.com.vn and may be updated late. Please check with Sa Kỳ port.'),
        say('Thời tiết và sóng là số dự báo của Open-Meteo, không thay cho bản tin chính thức.',
            'Weather and waves are forecasts from Open-Meteo. They do not replace the official bulletin.'),
        say('Tin "Có thể cấm tàu" là dự báo theo sóng, không phải thông báo của cảng. Tàu có chạy hay không do cảng Sa Kỳ quyết định.',
            'The alert "Ferries may stop" is a wave forecast, not a notice from the port. Sa Kỳ port decides if ferries run.'),
        say('Thông báo có thể tới muộn, hoặc không tới khi máy mất mạng.', 'Alerts can arrive late, or not at all when your phone is offline.'),
      ]),
      PolicyPart(LucideIcons.handshake, say('Đặt chỗ và giá', 'Booking and prices'), [
        say('Bạn gọi hoặc nhắn thẳng cho cơ sở. Đặt chỗ, trả tiền, đổi và huỷ là thoả thuận giữa bạn và cơ sở.',
            'You call or message the business directly. Booking, payment, changes and cancellations are between you and the business.'),
        say('Giá trong app để tham khảo và có thể đã thay đổi.', 'Prices in the app are for reference and may have changed.'),
      ]),
      PolicyPart(LucideIcons.lifeBuoy, say('An toàn', 'Safety'), [
        say('Bản đồ và chỉ đường có thể sai, hoặc chưa có đường vừa đóng.', 'The map and directions can be wrong, or miss a road that has just closed.'),
        say('Nếu app nói khác biển báo hoặc cơ quan chức năng, hãy làm theo tại chỗ.',
            'If the app says something different from the signs or the authorities, follow what you are told on site.'),
        say('Khẩn cấp: gọi 112, 113, 114 hoặc 115.', 'In an emergency call 112, 113, 114 or 115.'),
      ]),
      PolicyPart(LucideIcons.star, say('Viết đánh giá', 'Writing reviews'), [
        say('Chỉ viết cho nơi bạn đã đến, và viết đúng điều bạn gặp.', 'Only review places you have been to, and write what really happened.'),
        say('Không xúc phạm, không quảng cáo, không đưa thông tin riêng của người khác.',
            "No insults, no advertising, and no private details about other people."),
        say('Quản trị viên gỡ đánh giá vi phạm. Cơ sở không tự gỡ được đánh giá về mình.',
            'Administrators remove reviews that break these rules. A business cannot remove reviews about itself.'),
      ]),
      PolicyPart(LucideIcons.store, say('Cơ sở dịch vụ', 'Businesses'), [
        say('Đưa đúng số điện thoại, giá và giờ mở cửa. Ảnh phải do bạn chụp hoặc được phép dùng.',
            'Give the correct phone number, prices and hours. Photos must be your own or used with permission.'),
        say('Chủ app có thể sửa hoặc gỡ thông tin sai.', 'The app owner can correct or remove wrong information.'),
      ]),
      PolicyPart(LucideIcons.copyright, say('Nội dung và bản quyền', 'Content and copyright'), [
        say('Bài về di tích, lịch sử và văn hoá dựa theo sách Địa chí huyện Lý Sơn (NXB Khoa học xã hội, 2024) và các nguồn ghi ở trang Nguồn ảnh và bản quyền.',
            'Articles on monuments, history and culture are based on the book Địa chí huyện Lý Sơn (2024) and the sources listed on the Photo and data credits page.'),
        say('Ảnh lấy từ nguồn mở. Tác giả và giấy phép của từng ảnh ghi ở trang Nguồn ảnh và bản quyền.',
            'Photos come from open sources. The author and license of each photo are on the Photo and data credits page.'),
        say('Bản đồ do app tự vẽ từ dữ liệu mở của những người đóng góp OpenStreetMap, Overture Maps Foundation và Google Open Buildings.',
            'The app draws its own map from open data by OpenStreetMap contributors, Overture Maps Foundation and Google Open Buildings.'),
        say('Lời thuyết minh do máy đọc.', 'The audio guides are read by a computer voice.'),
      ]),
      PolicyPart(LucideIcons.scale, say('Trách nhiệm', 'Responsibility'), [
        say('Người làm app cố gắng giữ thông tin đúng, nhưng không bảo đảm mọi thông tin luôn mới hoặc app luôn chạy.',
            'The people behind the app try to keep the information correct, but cannot promise that everything is always up to date or that the app always works.'),
        say('Các quyền mà pháp luật Việt Nam dành cho bạn vẫn giữ nguyên.', 'You keep all the rights that Vietnamese law gives you.'),
        say('Khi nội dung trang này thay đổi, ngày ở đầu trang đổi theo.', 'When this page changes, the date at the top changes too.'),
      ]),
    ];
