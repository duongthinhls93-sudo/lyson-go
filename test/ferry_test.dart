import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';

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
}
