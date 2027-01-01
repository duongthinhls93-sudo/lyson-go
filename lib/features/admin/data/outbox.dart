import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';

String _two(int n) => '$n'.padLeft(2, '0');
String _clock(DateTime vn) => '${_two(vn.hour)}:${_two(vn.minute)}';

/// Lượt tới máy chủ xem có tin chờ không, theo giờ Việt Nam. Máy chủ được gọi lúc 3:45 (ở lại tới 8:00,
/// 10 phút một lần) và phút 15, 45 từ 7:15 tới 23:45. Xem tools/outbox.js.
String nextSend(DateTime utc, {required bool all}) {
  final vn = utc.add(const Duration(hours: 7));
  final now = vn.hour * 60 + vn.minute;
  if (all && (now < 7 * 60 || now >= 21 * 60 + 45)) return '07:00 sáng';
  if (now >= 23 * 60 + 45 || now < 3 * 60 + 45) return '03:45 sáng';
  if (now < 8 * 60) return _clock(vn.add(const Duration(minutes: 10)));
  final slot = (now - 15) ~/ 30 * 30 + 45;
  return '${_two(slot ~/ 60)}:${_two(slot % 60)}';
}

/// Một tin chủ app soạn.
class OutboxMessage {
  final String id, title, body, state, createdAt;
  final bool all;
  final int reached, devices;
  const OutboxMessage(this.id, this.title, this.body, this.state, this.createdAt, this.all, this.reached, this.devices);

  factory OutboxMessage.fromJson(String id, Map<String, dynamic> j) => OutboxMessage(
      id,
      '${j['title'] ?? ''}',
      '${j['body'] ?? ''}',
      '${j['state'] ?? ''}',
      '${j['created_at'] ?? ''}',
      j['to'] == 'all',
      int.tryParse('${j['reached']}') ?? 0,
      int.tryParse('${j['devices']}') ?? -1);

  bool get waiting => state == 'waiting';
  bool get sent => state == 'sent';
  bool get bad => state == 'failed' || state == 'expired';

  String get madeAt {
    final vn = DateTime.tryParse(createdAt)?.toUtc().add(const Duration(hours: 7));
    return vn == null ? '' : '${_clock(vn)} ngày ${vn.day}/${vn.month}';
  }

  String result(DateTime utc) => switch (state) {
        'waiting' => 'Đang chờ, dự kiến gửi khoảng ${nextSend(utc, all: all)}',
        'sending' => 'Đang gửi',
        'sent' => devices > 0 ? 'Đã gửi, $reached trên $devices máy nhận được' : 'Đã gửi',
        'expired' => 'Không gửi, vì chờ quá lâu',
        'failed' when devices == 0 =>
          all ? 'Chưa gửi được: chưa máy nào bật thông báo' : 'Chưa gửi được: máy của bạn chưa bật nhận tin',
        _ => 'Chưa gửi được. Soạn lại tin nếu vẫn cần gửi',
      };
}

/// Các tin chủ app soạn, nằm ở mục outbox trên Firestore. Máy chủ gửi rồi ghi kết quả vào.
class Outbox {
  static const _path = 'outbox';

  static Future<List<OutboxMessage>> list() async {
    final docs = await FirestoreRest.list(_path, idToken: await Account.instance.idToken());
    if (docs == null) throw const FirebaseRestException('NETWORK');
    return [for (final e in docs.entries) OutboxMessage.fromJson(e.key, e.value)]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<void> add({required String title, required String body, required bool all}) async {
    final now = DateTime.now().toUtc();
    await FirestoreRest.setDoc(
        '$_path/m${now.microsecondsSinceEpoch}',
        {
          'to': all ? 'all' : 'me',
          'title': title,
          'body': body,
          'state': 'waiting',
          'created_at': now.toIso8601String()
        },
        await Account.instance.idToken());
  }

  static Future<void> remove(String id) async =>
      FirestoreRest.deleteDoc('$_path/$id', await Account.instance.idToken());
}
