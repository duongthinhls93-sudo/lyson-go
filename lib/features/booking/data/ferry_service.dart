import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/language.dart';
import '../../../core/services/storage_service.dart';

class FerryTrip {
  final String depart;
  final String arrive;
  final String from;
  final String to;
  final String boat;
  final String duration;
  final String price;

  /// Số ghế còn lại; 0 là hết chỗ, -1 là trang cảng không ghi.
  final int seats;

  /// "35 phút" và "180.000đ" theo thứ tiếng khách chọn.
  String get durationText => say(duration, duration.replaceAll('phút', 'min').replaceAll('giờ', 'h'));
  String get priceText => say(price, price.replaceAll('.', ',').replaceAll(RegExp(r'\s*(đ|₫|VNĐ)$'), ' VND'));

  const FerryTrip({
    required this.depart,
    required this.arrive,
    required this.from,
    required this.to,
    required this.boat,
    required this.duration,
    required this.price,
    required this.seats,
  });

  factory FerryTrip.fromJson(Map<String, dynamic> json) {
    return FerryTrip(
      depart: _clock(json['depart']),
      arrive: _clock(json['arrive']),
      from: json['from'] as String? ?? '',
      to: json['to'] as String? ?? '',
      boat: json['boat'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      price: json['price'] as String? ?? '',
      seats: json['seats'] as int? ?? -1,
    );
  }

  /// "8:00" thành "08:00", để so giờ và xếp thứ tự không bị lệch.
  static String _clock(Object? time) {
    final t = time is String ? time.trim() : '';
    return RegExp(r'^\d:').hasMatch(t) ? '0$t' : t;
  }
}

class FerryDay {
  final String date;
  final String display;

  /// Ngày hiện cho khách: "24/12/2026" hoặc "24 Dec".
  String get shownDate {
    final d = DateTime.tryParse(date);
    return d == null ? display : say(display, dayMonth(d.day, d.month));
  }

  final List<FerryTrip> ferries;

  /// Cảng Sa Kỳ thông báo không xuất tàu ngày này (đọc từ ảnh thông báo trên cangsaky.com.vn).
  final bool suspended;
  final String? note;
  final String? noteEn;

  const FerryDay({
    required this.date,
    required this.display,
    required this.ferries,
    this.suspended = false,
    this.note,
    this.noteEn,
  });

  factory FerryDay.fromJson(Map<String, dynamic> json) {
    final suspended = json['suspended'] == true;
    return FerryDay(
      date: json['date'] as String? ?? '',
      display: json['display'] as String? ?? '',
      // Ngày bị cấm tàu: không hiện chuyến nào, kể cả khi trang cảng còn để lịch cũ.
      ferries: suspended
          ? const []
          : (json['ferries'] as List<dynamic>?)
                  ?.map((e) => FerryTrip.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              [],
      suspended: suspended,
      note: json['note'] as String?,
      noteEn: json['note_en'] as String?,
    );
  }
}

enum SeaLevel { ok, warning, suspended }

/// Ngày này tàu có bị ngừng không, xem [FerrySchedule.stopOn].
enum FerryStop {
  none,

  /// Cảng báo không xuất tàu ngày này.
  stopped,

  /// Tàu đang ngừng mà cảng chưa chắc ngày chạy lại: ngày này có thể không có tàu.
  unsure,
}

class SeaStatus {
  final SeaLevel level;
  final String message;
  final String detail;
  final String updatedAt;
  final String? suspendedUntil;
  final String? resumeEstimate;

  /// Link ảnh thông báo cảng đăng trên cangsaky.com.vn (nếu có).
  final String? noticeImage;

  /// Bản tiếng Anh do máy chủ soạn cùng lúc. Bản tin admin gõ tay thì không có.
  final String? messageEn;
  final String? detailEn;
  final String? resumeEstimateEn;

  /// Chữ hiện cho khách. Thiếu bản tiếng Anh thì nói chung theo mức độ, kèm nguyên văn tiếng Việt.
  String get title => say(
      message,
      messageEn ??
          switch (level) {
            SeaLevel.ok => 'Ferries are running',
            SeaLevel.warning => 'Ferry warning, please check',
            SeaLevel.suspended => 'Ferries are not running',
          });

  String get body => say(
      detail,
      messageEn != null
          ? detailEn ?? ''
          : 'Please check with Sa Kỳ port before you travel. Original notice, in Vietnamese: '
              '${[message, detail].where((s) => s.isNotEmpty).join('. ')}');

  String? get resume => resumeEstimate == null ? null : say(resumeEstimate!, resumeEstimateEn ?? resumeEstimate!);

  const SeaStatus({
    required this.level,
    required this.message,
    required this.detail,
    required this.updatedAt,
    this.suspendedUntil,
    this.resumeEstimate,
    this.noticeImage,
    this.messageEn,
    this.detailEn,
    this.resumeEstimateEn,
  });

  factory SeaStatus.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const SeaStatus(
        level: SeaLevel.ok,
        message: 'Chưa có dữ liệu',
        detail: '',
        updatedAt: '',
        messageEn: 'No information yet',
      );
    }
    final levelStr = json['level'] as String? ?? 'ok';
    final level = switch (levelStr) {
      'warning' => SeaLevel.warning,
      'suspended' => SeaLevel.suspended,
      _ => SeaLevel.ok,
    };
    return SeaStatus(
      level: level,
      message: json['message'] as String? ?? '',
      // Nút "Xem thông báo" nằm ngay bên dưới nên bỏ câu hướng dẫn bấm.
      detail: (json['detail'] as String? ?? '').replaceAll(RegExp(r'\s*Bấm "Xem thông báo[^"]*" để xem bản gốc\.'), ''),
      updatedAt: json['updated_at'] as String? ?? '',
      suspendedUntil: json['suspended_until'] as String?,
      resumeEstimate: json['resume_estimate'] as String?,
      noticeImage: json['notice_image'] as String?,
      messageEn: json['message_en'] as String?,
      detailEn: json['detail_en'] as String?,
      resumeEstimateEn: json['resume_estimate_en'] as String?,
    );
  }

  bool get isOk => level == SeaLevel.ok;
  bool get isSuspended => level == SeaLevel.suspended;

  DateTime? get updatedTime => DateTime.tryParse(updatedAt);

  /// Bản tin ghi ngày cuối còn ngừng tàu ("Sau ngày 22/12"), không phải ngày chạy lại.
  bool get resumeIsAfter => suspendedUntil != null || RegExp('sau|hết').hasMatch((resumeEstimate ?? '').toLowerCase());

  /// Ngày đầu tiên có thể có tàu lại, đọc từ "Sau ngày 22/12/2026", "Từ ngày 24/12", "Sáng 16/12".
  /// [sure] sai khi mới là dự kiến. Null nếu bản tin không ghi ngày, hoặc ngày đó đã qua.
  ({String date, bool sure})? resumeOn(String today) {
    final now = DateTime.tryParse(today);
    if (now == null) return null;
    ({String date, bool sure})? on(DateTime d, {required bool sure}) {
      final iso = _isoDay(d);
      return iso.compareTo(today) > 0 ? (date: iso, sure: sure) : null;
    }

    if (DateTime.tryParse(suspendedUntil ?? '') case final u?) {
      return on(DateTime(u.year, u.month, u.day + 1), sure: true);
    }
    final text = (resumeEstimate ?? '').toLowerCase();
    final m = RegExp(r'(\d{1,2})\s*[/.-]\s*(\d{1,2})(?:\s*[/.-]\s*(\d{4}))?').firstMatch(text);
    if (m == null) return null;
    final day = int.parse(m[1]!), month = int.parse(m[2]!);
    var d = DateTime(int.tryParse(m[3] ?? '') ?? now.year, month, day);
    if (d.month != month) return null;
    // Cuối tháng 12 báo "chạy lại 2/1" là năm sau.
    if (m[3] == null && now.difference(d).inDays > 180) d = DateTime(now.year + 1, month, day);
    final maybe = RegExp('dự kiến|chờ|có thể|khoảng').hasMatch(text);
    return resumeIsAfter
        ? on(DateTime(d.year, d.month, d.day + 1), sure: !maybe)
        : on(d, sure: !maybe && RegExp(r'từ|kể từ').hasMatch(text));
  }

  Map<String, dynamic> toJson() => {
        'level': level.name,
        'message': message,
        'detail': detail,
        'updated_at': updatedAt,
        'suspended_until': suspendedUntil,
        'resume_estimate': resumeEstimate,
        if (noticeImage != null) 'notice_image': noticeImage,
      };
}

String _isoDay(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class PortContact {
  final String name;
  final String phone;
  final String zalo;

  const PortContact(
      {required this.name, required this.phone, required this.zalo});

  factory PortContact.fromJson(Map<String, dynamic> json) {
    return PortContact(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      zalo: json['zalo'] as String? ?? '',
    );
  }
}

class FerrySchedule {
  final String source;
  final String scrapedAt;

  /// Giờ lấy lịch nếu đã quá 3 tiếng (thường do máy mất mạng), để khách không tưởng là tin mới.
  /// Từ lúc đó cảng có thể đã báo ngừng tàu. [vnNow] là giờ Việt Nam.
  String? oldSince(DateTime vnNow) {
    final u = DateTime.tryParse(scrapedAt)?.toUtc().add(const Duration(hours: 7));
    if (u == null) return null;
    final at = DateTime(u.year, u.month, u.day, u.hour, u.minute);
    final now = DateTime(vnNow.year, vnNow.month, vnNow.day, vnNow.hour, vnNow.minute);
    if (now.difference(at) < const Duration(hours: 3)) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    final time = '${two(at.hour)}:${two(at.minute)}', day = dayMonth(at.day, at.month);
    return say('$time ngày $day', '$time on $day');
  }
  final SeaStatus seaStatus;
  final PortContact? saKyPort;
  final PortContact? lySonPort;
  final List<FerryDay> days;

  /// Lệnh ngừng tàu cảng đang đăng, có ghi ngày kết thúc: từ ngày này đến hết ngày này.
  /// Dùng cho những ngày cảng chưa đăng lịch.
  final ({String from, String until})? ban;

  const FerrySchedule({
    required this.source,
    required this.scrapedAt,
    required this.seaStatus,
    this.saKyPort,
    this.lySonPort,
    required this.days,
    this.ban,
  });

  FerrySchedule withSeaStatus(SeaStatus sea) => _with(seaStatus: sea);

  FerrySchedule withDays(List<FerryDay> value) => _with(days: value);

  FerrySchedule _with({SeaStatus? seaStatus, List<FerryDay>? days}) => FerrySchedule(
        source: source,
        scrapedAt: scrapedAt,
        seaStatus: seaStatus ?? this.seaStatus,
        saKyPort: saKyPort,
        lySonPort: lySonPort,
        days: days ?? this.days,
        ban: ban,
      );

  /// Ngày [date] tàu có bị ngừng không. Mọi màn hình hỏi ở đây, để không nơi nào nói khác nơi nào.
  ///
  /// Gộp cả ba nguồn: ngày máy chủ đánh dấu theo thông báo của cảng, lệnh ngừng tàu có ghi ngày
  /// kết thúc, và bản tin tạm dừng do chủ app đăng (không ghi rõ từng ngày).
  FerryStop stopOn(String date, {required String today}) {
    if (date.compareTo(today) < 0) return FerryStop.none;
    if (dayOf(date)?.suspended ?? false) return FerryStop.stopped;
    if (ban case final b? when date.compareTo(b.from) >= 0 && date.compareTo(b.until) <= 0) return FerryStop.stopped;
    if (!seaStatus.isSuspended) return FerryStop.none;
    if (date == today) return FerryStop.stopped;
    final resume = seaStatus.resumeOn(today);
    if (resume == null) return FerryStop.unsure;
    if (date.compareTo(resume.date) < 0) return FerryStop.stopped;
    return resume.sure ? FerryStop.none : FerryStop.unsure;
  }

  FerryDay? dayOf(String date) => days.where((d) => d.date == date).firstOrNull;

  factory FerrySchedule.fromJson(Map<String, dynamic> json) {
    final contacts = json['port_contacts'] as Map<String, dynamic>?;
    return FerrySchedule(
      source: json['source'] as String? ?? '',
      scrapedAt: json['scraped_at'] as String? ?? '',
      seaStatus:
          SeaStatus.fromJson(json['sea_status'] as Map<String, dynamic>?),
      saKyPort: contacts?['sa_ky'] != null
          ? PortContact.fromJson(contacts!['sa_ky'] as Map<String, dynamic>)
          : null,
      lySonPort: contacts?['ly_son'] != null
          ? PortContact.fromJson(contacts!['ly_son'] as Map<String, dynamic>)
          : null,
      days: (json['days'] as List<dynamic>?)
              ?.map((e) => FerryDay.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      ban: switch (json['port_ban']) {
        {'kind': 'ban', 'until': final String until} && final Map<String, dynamic> b => (
            from: b['from'] as String? ?? '',
            until: until,
          ),
        _ => null,
      },
    );
  }
}

class FerryService {
  static FerrySchedule? _cache;
  static DateTime? _fetchedAt;
  static Future<FerrySchedule>? _inflight;

  /// Máy chủ xem trang cảng khoảng 30 phút một lần, app đang mở cũng hỏi lại theo nhịp đó.
  static const refreshEvery = Duration(minutes: 30);

  static const _remoteUrl =
      'https://raw.githubusercontent.com/duongthinhls93-sudo/lyson-go/main/assets/data/ferries.json';

  static const _cacheKey = 'ferry_schedule_cache';

  static DateTime _vnNow() =>
      DateTime.now().toUtc().add(const Duration(hours: 7));

  static String _vnDateStr() {
    final vn = _vnNow();
    return '${vn.year}-${vn.month.toString().padLeft(2, '0')}-${vn.day.toString().padLeft(2, '0')}';
  }

  /// Chỉ giữ hôm nay và các ngày sau (ngày dạng yyyy-mm-dd so sánh được theo chữ).
  static FerrySchedule _fromToday(FerrySchedule s) {
    final today = _vnDateStr();
    final days = s.days.where((d) => d.date.compareTo(today) >= 0).toList();
    return days.length == s.days.length ? s : s.withDays(days);
  }

  static FerrySchedule? _parse(String raw) {
    try {
      return FerrySchedule.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Chọn bản lấy gần nhất (scraped_at dạng ISO nên so sánh được theo chữ).
  static FerrySchedule? _newer(FerrySchedule? a, FerrySchedule? b) {
    if (a == null) return b;
    if (b == null) return a;
    return b.scrapedAt.compareTo(a.scrapedAt) > 0 ? b : a;
  }

  /// Trạng thái biển do admin đăng trên Firestore (status/sea).
  static SeaStatus? _adminSea;
  static DateTime? _adminSeaFetchedAt;
  static const _adminSeaKey = 'admin_sea_status';

  /// Lịch tàu máy chủ ghi kèm bản tin này ngay trước khi gửi thông báo đẩy. File trên GitHub
  /// có thể còn là bản cũ tới 5 phút, nên người bấm thông báo cần bản này mới thấy đúng.
  static String? _live;

  /// Dùng [live] nếu mới hơn [schedule], và lưu lại để mất mạng vẫn còn.
  @visibleForTesting
  static FerrySchedule withLive(FerrySchedule schedule, String? live) {
    final newer = live == null ? null : _parse(live);
    if (newer == null || identical(_newer(schedule, newer), schedule)) return schedule;
    StorageService.setString(_cacheKey, live!);
    return _cache = newer;
  }

  static Future<void>? _adminInflight;

  static Future<void> _refreshAdminSea({bool force = false}) {
    final last = _adminSeaFetchedAt;
    if (!force &&
        last != null &&
        DateTime.now().difference(last) < const Duration(minutes: 2)) {
      return Future.value();
    }
    // Các thẻ trên Trang chủ dùng chung một lần gọi, không chờ lượt riêng.
    return _adminInflight ??= _fetchAdminSea().whenComplete(() => _adminInflight = null);
  }

  static Future<void> _fetchAdminSea() async {
    final doc = await FirestoreRest.getDoc('status/sea');
    if (doc != null) {
      _live = doc['port'] as String?;
      _adminSea = SeaStatus.fromJson(doc);
      _adminSeaFetchedAt = DateTime.now();
      StorageService.setString(_adminSeaKey, jsonEncode(_adminSea!.toJson()));
    } else if (_adminSea == null) {
      final saved = StorageService.getString(_adminSeaKey);
      if (saved != null) {
        try {
          _adminSea =
              SeaStatus.fromJson(jsonDecode(saved) as Map<String, dynamic>);
        } catch (_) {}
      }
    }
  }

  /// Bản tin Cảnh báo/Tạm dừng của admin luôn được ưu tiên cho tới khi admin gỡ;
  /// bản tin "Biển êm" chỉ dùng khi mới hơn dữ liệu tự động từ cảng.
  static FerrySchedule _withLatestSea(FerrySchedule schedule) {
    final admin = _adminSea;
    final adminTime = admin?.updatedTime;
    if (admin == null || adminTime == null) return schedule;
    if (!admin.isOk) return schedule.withSeaStatus(admin);
    final portTime = schedule.seaStatus.updatedTime;
    if (portTime != null && !adminTime.isAfter(portTime)) return schedule;
    return schedule.withSeaStatus(admin);
  }

  /// Quản trị đang đăng bản tin Cảnh báo hoặc Tạm dừng, nên app chưa hiện tin của cảng.
  static bool get hasBulletin => _adminSea != null && !_adminSea!.isOk;

  /// Bản tin để trống với ngày rất cũ: app quay lại theo tin của cảng.
  static const followPort = SeaStatus(level: SeaLevel.ok, message: '', detail: '', updatedAt: '2020-01-01T00:00:00Z');

  /// Gọi sau khi admin vừa đăng bản tin, để app hiện ngay không phải chờ.
  static void setAdminSea(SeaStatus sea) {
    _adminSea = sea;
    _adminSeaFetchedAt = DateTime.now();
    StorageService.setString(_adminSeaKey, jsonEncode(sea.toJson()));
  }

  /// Lấy lịch tàu. Dùng bản trong bộ nhớ nếu vừa tải chưa quá [refreshEvery].
  static Future<FerrySchedule> load({bool forceRefresh = false}) async {
    final results = await Future.wait([
      _loadSchedule(forceRefresh: forceRefresh),
      _refreshAdminSea(force: forceRefresh),
    ]);
    return _withLatestSea(_fromToday(withLive(results[0] as FerrySchedule, _live)));
  }

  static Future<FerrySchedule> _loadSchedule({bool forceRefresh = false}) {
    final last = _fetchedAt;
    final fresh = last != null &&
        DateTime.now().difference(last) < refreshEvery &&
        _vnDateStr() == _dateOf(last);
    if (!forceRefresh && _cache != null && fresh) return Future.value(_cache!);
    // Nhiều thẻ cùng hỏi một lúc thì chỉ tải một lần.
    return _inflight ??= _fetch().whenComplete(() => _inflight = null);
  }

  static String _dateOf(DateTime t) {
    final vn = t.toUtc().add(const Duration(hours: 7));
    return '${vn.year}-${vn.month.toString().padLeft(2, '0')}-${vn.day.toString().padLeft(2, '0')}';
  }

  static Future<FerrySchedule> _fetch() async {
    FerrySchedule? remote;
    try {
      final resp = await http
          .get(Uri.parse(
              // Mỗi lần một địa chỉ khác, để trình duyệt không đưa lại bản đã lưu.
              '$_remoteUrl?t=${DateTime.now().millisecondsSinceEpoch}'))
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200) {
        remote = _parse(utf8.decode(resp.bodyBytes));
        if (remote != null) {
          try {
            await StorageService.setString(
                _cacheKey, utf8.decode(resp.bodyBytes));
          } catch (_) {}
        }
      }
    } catch (e) {
      debugPrint('FerryService: remote fetch failed ($e)');
    }

    var best = _newer(_cache, remote);
    if (remote == null) {
      // Offline: dùng bản đã lưu trên máy hoặc bản đóng gói trong app, lấy bản mới hơn.
      final saved = StorageService.getString(_cacheKey);
      best = _newer(best, saved == null ? null : _parse(saved));
      try {
        best = _newer(best,
            _parse(await rootBundle.loadString('assets/data/ferries.json')));
      } catch (e) {
        debugPrint('FerryService.load error: $e');
      }
    }

    _cache = best ??
        const FerrySchedule(
          source: '',
          scrapedAt: '',
          seaStatus: SeaStatus(
              level: SeaLevel.ok,
              message: 'Chưa có dữ liệu',
              detail: '',
              updatedAt: '',
              messageEn: 'No information yet'),
          days: [],
        );
    // Chỉ đánh dấu "vừa tải" khi tải mạng thành công, để lần sau thử lại sớm.
    _fetchedAt = remote != null ? DateTime.now() : null;
    return _cache!;
  }

  /// Lần [load] tới sẽ hỏi máy chủ. Mất mạng thì vẫn còn bản cũ để hiện.
  static void clearCache() {
    _fetchedAt = null;
  }

  static Duration timeUntilMidnight() {
    final vn = _vnNow();
    final midnight = DateTime.utc(vn.year, vn.month, vn.day + 1)
        .subtract(const Duration(hours: 7));
    return midnight.difference(DateTime.now().toUtc());
  }
}
