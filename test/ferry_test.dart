import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ngày cảng thông báo không xuất tàu thì không hiện chuyến nào', () {
    final s = FerrySchedule.fromJson({
      'sea_status': {
        'level': 'suspended',
        'message': 'Cảng thông báo không xuất tàu',
        'detail': '',
        'updated_at': '2026-12-19T22:39:56Z',
        'notice_image': 'https://cangsaky.com.vn/uploads/banners/x.png',
      },
      'days': [
        {
          'date': '2026-12-20',
          'display': '20/12/2026',
          'suspended': true,
          'note': 'Không xuất tàu theo thông báo của cảng Sa Kỳ',
          'ferries': [
            {'depart': '08:00', 'from': 'Sa Kỳ', 'to': 'Lý Sơn'},
          ],
        },
        {
          'date': '2026-12-21',
          'display': '21/12/2026',
          'ferries': [
            {'depart': '08:00', 'from': 'Sa Kỳ', 'to': 'Lý Sơn'},
          ],
        },
      ],
    });
    expect(s.seaStatus.isSuspended, isTrue);
    expect(s.seaStatus.noticeImage, endsWith('x.png'));
    expect(s.days[0].suspended, isTrue);
    expect(s.days[0].ferries, isEmpty);
    expect(s.days[1].suspended, isFalse);
    expect(s.days[1].ferries.length, 1);
  });

  test('bấm thông báo đẩy: dùng lịch máy chủ vừa ghi nếu mới hơn file trên GitHub', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    String schedule(String at, String level) => jsonEncode({
          'scraped_at': at,
          'sea_status': {'level': level, 'message': 'm', 'detail': '', 'updated_at': at},
          'days': [],
        });
    final old = FerrySchedule.fromJson(jsonDecode(schedule('2026-12-29T00:00:00.000Z', 'ok')) as Map<String, dynamic>);
    final live = schedule('2026-12-29T00:02:00.000Z', 'suspended');
    expect(FerryService.withLive(old, live).seaStatus.isSuspended, isTrue);
    expect(StorageService.getString('ferry_schedule_cache'), live);
    // Bản ghi từ hôm trước, chưa có, hoặc hỏng: giữ lịch đang có.
    expect(FerryService.withLive(old, schedule('2026-12-28T00:00:00.000Z', 'suspended')), same(old));
    expect(FerryService.withLive(old, null), same(old));
    expect(FerryService.withLive(old, '{'), same(old));
  });
}
