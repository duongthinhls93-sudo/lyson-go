import 'dart:convert';
import 'dart:math';
import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/services/storage_service.dart';
import '../../listen/data/stories.dart';
import '../../map/data/map_data.dart';
import '../../sights/data/sights.dart';

/// Con dấu điện tử của từng điểm đến. Lưu trên máy; khách đăng nhập thì có thêm bản sao trong tài khoản.
class Passport extends ChangeNotifier {
  Passport._();
  static final instance = Passport._();
  static const _key = 'passport_v1';

  static const _heardKey = 'stories_heard_v1';

  Map<String, DateTime>? _stamps;
  Set<String>? _heard;

  /// Các bài đã nghe tới cuối: điểm tham quan và câu chuyện của đảo.
  Set<String> get heard => _heard ??= decodeHeard(StorageService.getString(_heardKey));

  /// Danh hiệu chỉ tính câu chuyện của đảo.
  int get storiesHeard => heard.where((id) => storyById(id) != null).length;

  static bool _hasGuide(String id) => storyById(id) != null || sightById(id) != null;

  void hear(String id) {
    if (!_hasGuide(id) || !heard.add(id)) return;
    notifyListeners();
    StorageService.setString(_heardKey, heard.join(','));
  }

  /// Làm một việc rồi cho biết danh hiệu vừa đạt được, null nếu không có.
  String? titleGainedBy(void Function() act) {
    final before = earnedTitles;
    act();
    return earnedTitles.where((t) => !before.contains(t)).lastOrNull?.name;
  }

  List<PassportTitle> get earnedTitles => [
        for (final t in passportTitles)
          if (t.progress(this) case (final have, final need) when have >= need) t,
      ];

  Map<String, DateTime> get stamps => _stamps ??= decodeStamps(StorageService.getString(_key));

  /// Đóng dấu một điểm. Trả về false nếu đã có dấu từ trước.
  bool stamp(String sightId, {DateTime? at}) {
    if (!stampIcons.containsKey(sightId) || stamps.containsKey(sightId)) return false;
    stamps[sightId] = at ?? DateTime.now();
    notifyListeners();
    _saveStamps();
    return true;
  }

  void _saveStamps() => StorageService.setString(_key, encodeStamps(stamps));

  static String encodeStamps(Map<String, DateTime> stamps) =>
      jsonEncode({for (final e in stamps.entries) e.key: e.value.toIso8601String()});

  static Map<String, DateTime> decodeStamps(String? raw) {
    try {
      return {
        for (final e in (jsonDecode(raw ?? '{}') as Map<String, dynamic>).entries)
          if (stampIcons.containsKey(e.key)) e.key: DateTime.parse(e.value as String),
      };
    } catch (_) {
      return {};
    }
  }

  static Set<String> decodeHeard(String? raw) => {
        for (final id in (raw ?? '').split(','))
          if (_hasGuide(id)) id,
      };

  /// Thay toàn bộ bằng bản lấy từ tài khoản.
  void replace({required Map<String, DateTime> stamps, required Set<String> heard}) {
    _stamps = {...stamps};
    _heard = {...heard};
    notifyListeners();
    _saveStamps();
    StorageService.setString(_heardKey, heard.join(','));
  }

  @visibleForTesting
  void reload() => _stamps = _heard = null;
}

/// Danh hiệu theo số con dấu. Số điểm có con dấu là [passportSights].length.
const passportLevels = [(3, 'Người khám phá'), (6, 'Nhà thám hiểm')];

String? levelFor(int count) {
  String? name;
  for (final (need, title) in passportLevels) {
    if (count >= need) name = tr(title);
  }
  return name;
}

/// Danh hiệu khách tự đạt được trong app. [progress] trả về (đã có, cần có).
class PassportTitle {
  final String _name;
  final String Function() _how;
  final IconData icon;
  final (int, int) Function(Passport) progress;
  const PassportTitle(this._name, this._how, this.icon, this.progress);

  String get name => tr(_name);
  String get how => _how();
}

final List<PassportTitle> passportTitles = [
  for (final (need, name) in passportLevels)
    PassportTitle(
      name,
      () => say('Đóng dấu $need điểm', 'Collect $need stamps'),
      need == passportLevels.first.$1 ? LucideIcons.compass : LucideIcons.binoculars,
      (p) => (min(p.stamps.length, need), need),
    ),
  PassportTitle(
    'Sứ giả biển đảo',
    () => say('Đóng dấu 3 điểm và nghe trọn ${stories.length} câu chuyện của đảo',
        'Collect 3 stamps and listen to all ${stories.length} island stories'),
    LucideIcons.sailboat,
    (p) => (min(p.stamps.length, 3) + p.storiesHeard, 3 + stories.length),
  ),
  PassportTitle(
    'Đại sứ Lý Sơn',
    () => tr('Đạt cả ba danh hiệu trên'),
    LucideIcons.crown,
    (p) => (passportTitles.take(3).where((t) => t.progress(p).$1 >= t.progress(p).$2).length, 3),
  ),
];

/// Những điểm có con dấu. Điểm đến mới thêm chưa có dấu, để khách đang giữ hộ chiếu không bị tụt danh hiệu.
final passportSights = [for (final s in sights) if (stampIcons.containsKey(s.id)) s];

const stampIcons = {
  'sight_daobe': LucideIcons.palmtree,
  'sight_tovo': LucideIcons.sunset,
  'sight_chuahang': LucideIcons.landmark,
  'sight_thoiloi': LucideIcons.mountain,
  'sight_toi': LucideIcons.sprout,
  'sight_hangcau': LucideIcons.waves,
};

String stampDate(DateTime d) => say('${d.day}/${d.month}/${d.year}', '${dayMonth(d.day, d.month)} ${d.year}');

/// Điểm có vị trí trên bản đồ mới đóng dấu bằng định vị được.
LatLng? stampPosition(String sightId) => mapPoints.where((p) => p.id == sightId).firstOrNull?.position;

/// Phải đứng trong khoảng này (mét). Đảo Bé và Thới Lới là cả một vùng rộng.
int stampRadius(String sightId) => switch (sightId) {
      'sight_daobe' => 1000,
      'sight_thoiloi' => 500,
      _ => 250,
    };

double metersBetween(LatLng a, LatLng b) => const Distance().as(LengthUnit.Meter, a, b);

String formatMeters(double m) => m < 1000 ? '${m.round()} m' : '${(m / 1000).toStringAsFixed(1).replaceAll('.', say(',', '.'))} km';
