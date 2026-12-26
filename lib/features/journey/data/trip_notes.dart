import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/language.dart';
import '../../../core/services/storage_service.dart';
import '../../trip/data/departure.dart' show vnNow;
import '../../trip/data/trip_plan.dart';

/// Một việc cần nhớ. [done] khác null là app tự biết đã xong hay chưa.
class CheckItem {
  final String id;
  final String title;
  final String hint;
  final bool? done;

  /// Nơi làm việc này trong app: đường dẫn, hoặc "stay" để mở mục Lưu trú.
  final String? route;
  const CheckItem(this.id, this.title, this.hint, {this.done, this.route});
}

/// Trước khi ra đảo. Lời khuyên lấy từ mục "Chuẩn bị hành lý" của Cẩm nang.
List<CheckItem> packingList(TripPlan? p) => [
      if (p != null)
        CheckItem('ferry', say('Chọn tàu đi và tàu về', 'Choose both ferries'),
            say('App sẽ báo nếu cảng đổi chuyến', 'The app will tell you if the port changes them'),
            done: p.out != null && p.back != null, route: '/trip'),
      if (p == null || p.nights > 0)
        CheckItem('room', say('Giữ phòng', 'Book a room'), say('Gọi hỏi giá và còn phòng không', 'Call to ask about price and rooms'),
            route: 'stay'),
      CheckItem('papers', say('Giấy tờ tuỳ thân', 'Passport or ID'),
          say('Bắt buộc khi mua vé tàu', 'You must have it to buy ferry tickets')),
      CheckItem('cash', say('Tiền mặt', 'Cash'), say('ATM trên đảo ít, có nơi chỉ nhận tiền mặt', 'There are few ATMs and some places only take cash')),
      CheckItem('medicine', say('Thuốc say sóng, thuốc cá nhân', 'Seasickness pills, your medicine'),
          say('Uống thuốc say sóng trước 30 phút lên tàu', 'Take the pills 30 minutes before boarding')),
      CheckItem('sun', say('Kem chống nắng, mũ, áo dài tay', 'Sunscreen, hat, long sleeves'),
          say('Nắng gắt nhất từ 10 giờ đến 15 giờ', 'The sun is strongest from 10:00 to 15:00')),
      CheckItem('shoes', say('Giày dép bám tốt', 'Shoes with a good grip'), say('Để leo Thới Lới và đi trên đá', 'For Thới Lới and the rocks')),
      CheckItem('power', say('Sạc dự phòng, túi chống nước', 'Power bank, waterproof bag'), say('Có nơi sóng yếu, máy nhanh hết pin', 'Weak signal drains the battery in some places')),
    ];

/// Trước khi rời đảo.
List<CheckItem> leavingList(TripPlan? p) => [
      if (p == null || p.vehicle == Vehicle.motorbike)
        CheckItem('return_bike', say('Trả xe', 'Return the motorbike'),
            say('Trả trước giờ có mặt ở cảng, nhớ lấy lại giấy tờ nếu có gửi', 'Before you go to the port. Take back any papers you left')),
      if (p == null || p.nights > 0)
        CheckItem('checkout', say('Trả phòng, tính tiền', 'Check out and pay'), say('Xem lại ổ điện, phòng tắm', 'Check the sockets and bathroom')),
      CheckItem('gifts', say('Mua đặc sản', 'Buy local food and gifts'), say('Hỏi rõ giá theo kg trước khi mua', 'Ask the price per kilo before you buy'),
          route: '/specialties'),
      CheckItem('back_papers', say('Giấy tờ, điện thoại, sạc', 'Papers, phone, charger'), say('Cần giấy tờ khi mua vé tàu', 'You need your ID to buy ferry tickets')),
    ];

/// Các việc đã đánh dấu và nhật ký chuyến đi. Chỉ lưu trên máy này.
class TripNotes extends ChangeNotifier {
  TripNotes._();
  static final instance = TripNotes._();
  static const _checkKey = 'trip_checks_v1', _diaryKey = 'trip_diary_v1';

  /// Lâu không đụng tới thì là của chuyến trước, bắt đầu lại từ đầu.
  static const _keep = Duration(days: 60);

  Set<String>? _checked;

  /// Ngày ra đảo của chuyến mà các dấu này thuộc về; null nếu đánh dấu lúc chưa lập chuyến.
  String? _checkedFor;
  Map<String, String>? _diary;

  Set<String> get checked {
    final all = _checked ??= _readChecks();
    final trip = TripStore.instance.plan?.startIso;
    // Chuyến trước đã đi rồi mà giờ là chuyến khác: bắt đầu danh sách mới.
    if (_checkedFor != null && trip != null && trip != _checkedFor && _checkedFor!.compareTo(isoDate(vnNow())) < 0) {
      _checkedFor = trip;
      return _checked = {};
    }
    return all;
  }

  Set<String> _readChecks() {
    try {
      final j = jsonDecode(StorageService.getString(_checkKey) ?? '{}') as Map<String, dynamic>;
      final at = DateTime.tryParse('${j['at']}');
      if (at == null || DateTime.now().difference(at) > _keep) return {};
      _checkedFor = j['trip'] as String?;
      return {...(j['done'] as List).cast<String>()};
    } catch (_) {
      return {};
    }
  }

  bool isDone(CheckItem i) => i.done ?? checked.contains(i.id);

  void toggle(CheckItem i) {
    if (i.done != null) return;
    if (!checked.remove(i.id)) checked.add(i.id);
    _checkedFor = TripStore.instance.plan?.startIso;
    notifyListeners();
    StorageService.setString(
        _checkKey, jsonEncode({'trip': _checkedFor, 'at': DateTime.now().toIso8601String(), 'done': checked.toList()}));
  }

  Map<String, String> get _entries {
    if (_diary case final d?) return d;
    try {
      return _diary = (jsonDecode(StorageService.getString(_diaryKey) ?? '{}') as Map<String, dynamic>).cast<String, String>();
    } catch (_) {
      return _diary = {};
    }
  }

  /// Mỗi chuyến một trang, phân biệt theo ngày ra đảo.
  static String _page(TripPlan? p) => p?.startIso ?? 'khac';

  String diaryOf(TripPlan? p) => _entries[_page(p)] ?? '';

  void write(TripPlan? p, String text) {
    final all = {..._entries};
    text.trim().isEmpty ? all.remove(_page(p)) : all[_page(p)] = text;
    _diary = all;
    StorageService.setString(_diaryKey, jsonEncode(all));
  }

  /// Xoá các dấu và mọi trang nhật ký khỏi máy.
  void clear() {
    _checked = {};
    _checkedFor = null;
    _diary = {};
    StorageService.remove(_checkKey);
    StorageService.remove(_diaryKey);
    notifyListeners();
  }

  @visibleForTesting
  void reload() {
    _checked = null;
    _checkedFor = null;
    _diary = null;
  }
}
