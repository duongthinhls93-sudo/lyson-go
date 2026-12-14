import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/firebase_rest.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';

void main() {
  test('bản tin biển ghi lên Firestore rồi đọc lại giữ nguyên', () {
    const sea = SeaStatus(
      level: SeaLevel.suspended,
      message: 'Tàu tạm dừng do biển động',
      detail: 'Sóng 3m',
      updatedAt: '2026-12-14T02:00:00.000Z',
      resumeEstimate: 'Sáng 16/12',
    );
    final fields = FirestoreRest.encodeFields(sea.toJson());
    expect(fields['level'], {'stringValue': 'suspended'});
    expect(fields['suspended_until'], {'nullValue': null});

    final back = SeaStatus.fromJson(FirestoreRest.decodeFields(fields));
    expect(back.level, SeaLevel.suspended);
    expect(back.message, sea.message);
    expect(back.resumeEstimate, 'Sáng 16/12');
    expect(back.suspendedUntil, isNull);
    expect(back.updatedTime, DateTime.utc(2026, 12, 14, 2));
  });

  test('báo lỗi bằng tiếng Việt', () {
    expect(const FirebaseRestException('INVALID_LOGIN_CREDENTIALS').messageVi, 'Sai email hoặc mật khẩu.');
    expect(const FirebaseRestException('PERMISSION_DENIED Missing or insufficient permissions.').messageVi,
        contains('chưa có quyền admin'));
  });
}
