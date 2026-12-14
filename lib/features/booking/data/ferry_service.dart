import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/storage_service.dart';

class FerryTrip {
  final String depart;
  final String arrive;
  final String from;
  final String to;
  final String boat;
  final String duration;
  final String price;
  final int seats;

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
      depart: json['depart'] as String? ?? '',
      arrive: json['arrive'] as String? ?? '',
      from: json['from'] as String? ?? '',
      to: json['to'] as String? ?? '',
      boat: json['boat'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      price: json['price'] as String? ?? '',
      seats: json['seats'] as int? ?? 0,
    );
  }
}

class FerryDay {
  final String date;
  final String display;
  final List<FerryTrip> ferries;

  const FerryDay({
    required this.date,
    required this.display,
    required this.ferries,
  });

  factory FerryDay.fromJson(Map<String, dynamic> json) {
    return FerryDay(
      date: json['date'] as String? ?? '',
      display: json['display'] as String? ?? '',
      ferries: (json['ferries'] as List<dynamic>?)
              ?.map((e) => FerryTrip.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

enum SeaLevel { ok, warning, suspended }

class SeaStatus {
  final SeaLevel level;
  final String message;
  final String detail;
  final String updatedAt;
  final String? suspendedUntil;
  final String? resumeEstimate;

  const SeaStatus({
    required this.level,
    required this.message,
    required this.detail,
    required this.updatedAt,
    this.suspendedUntil,
    this.resumeEstimate,
  });

  factory SeaStatus.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const SeaStatus(
        level: SeaLevel.ok,
        message: 'Chưa có dữ liệu',
        detail: '',
        updatedAt: '',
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
      detail: json['detail'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
      suspendedUntil: json['suspended_until'] as String?,
      resumeEstimate: json['resume_estimate'] as String?,
    );
  }

  bool get isOk => level == SeaLevel.ok;
  bool get isSuspended => level == SeaLevel.suspended;

  DateTime? get updatedTime => DateTime.tryParse(updatedAt);

  Map<String, dynamic> toJson() => {
        'level': level.name,
        'message': message,
        'detail': detail,
        'updated_at': updatedAt,
        'suspended_until': suspendedUntil,
        'resume_estimate': resumeEstimate,
      };
}

class PortContact {
  final String name;
  final String phone;
  final String zalo;

  const PortContact({required this.name, required this.phone, required this.zalo});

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
  final SeaStatus seaStatus;
  final PortContact? saKyPort;
  final PortContact? lySonPort;
  final List<FerryDay> days;

  const FerrySchedule({
    required this.source,
    required this.scrapedAt,
    required this.seaStatus,
    this.saKyPort,
    this.lySonPort,
    required this.days,
  });

  FerrySchedule withSeaStatus(SeaStatus sea) => FerrySchedule(
        source: source,
        scrapedAt: scrapedAt,
        seaStatus: sea,
        saKyPort: saKyPort,
        lySonPort: lySonPort,
        days: days,
      );

  factory FerrySchedule.fromJson(Map<String, dynamic> json) {
    final contacts = json['port_contacts'] as Map<String, dynamic>?;
    return FerrySchedule(
      source: json['source'] as String? ?? '',
      scrapedAt: json['scraped_at'] as String? ?? '',
      seaStatus: SeaStatus.fromJson(json['sea_status'] as Map<String, dynamic>?),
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
    );
  }
}

class FerryService {
  static FerrySchedule? _cache;
  static String? _cachedDate;

  static const _remoteUrl =
      'https://raw.githubusercontent.com/duongthinhls93-sudo/lyson-go/main/assets/data/ferries.json';

  static const _cacheKey = 'ferry_schedule_cache';
  static const _cacheDateKey = 'ferry_schedule_cache_date';

  static DateTime _vnNow() =>
      DateTime.now().toUtc().add(const Duration(hours: 7));

  static String _vnDateStr() {
    final vn = _vnNow();
    return '${vn.year}-${vn.month.toString().padLeft(2, '0')}-${vn.day.toString().padLeft(2, '0')}';
  }

  static Future<void> _saveToLocalStorage(String jsonStr) async {
    try {
      await StorageService.setString(_cacheKey, jsonStr);
      await StorageService.setString(_cacheDateKey, _vnDateStr());
    } catch (_) {}
  }

  static Future<FerrySchedule?> _loadFromLocalStorage() async {
    try {
      final cached = StorageService.getString(_cacheKey);
      final cachedDate = StorageService.getString(_cacheDateKey);
      if (cached != null && cachedDate == _vnDateStr()) {
        final json = jsonDecode(cached) as Map<String, dynamic>;
        return FerrySchedule.fromJson(json);
      }
    } catch (_) {}
    return null;
  }

  /// Trạng thái biển do admin đăng trên Firestore (status/sea).
  static SeaStatus? _adminSea;
  static DateTime? _adminSeaFetchedAt;
  static const _adminSeaKey = 'admin_sea_status';

  static Future<void> _refreshAdminSea({bool force = false}) async {
    final last = _adminSeaFetchedAt;
    if (!force && last != null && DateTime.now().difference(last) < const Duration(minutes: 2)) {
      return;
    }
    final doc = await FirestoreRest.getDoc('status/sea');
    if (doc != null) {
      _adminSea = SeaStatus.fromJson(doc);
      _adminSeaFetchedAt = DateTime.now();
      StorageService.setString(_adminSeaKey, jsonEncode(_adminSea!.toJson()));
    } else if (_adminSea == null) {
      final saved = StorageService.getString(_adminSeaKey);
      if (saved != null) {
        try {
          _adminSea = SeaStatus.fromJson(jsonDecode(saved) as Map<String, dynamic>);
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

  /// Gọi sau khi admin vừa đăng bản tin, để app hiện ngay không phải chờ.
  static void setAdminSea(SeaStatus sea) {
    _adminSea = sea;
    _adminSeaFetchedAt = DateTime.now();
    StorageService.setString(_adminSeaKey, jsonEncode(sea.toJson()));
  }

  static Future<FerrySchedule> load({bool forceRefresh = false}) async {
    final results = await Future.wait([
      _loadSchedule(forceRefresh: forceRefresh),
      _refreshAdminSea(force: forceRefresh),
    ]);
    return _withLatestSea(results[0] as FerrySchedule);
  }

  static Future<FerrySchedule> _loadSchedule({bool forceRefresh = false}) async {
    final today = _vnDateStr();

    if (!forceRefresh && _cache != null && _cachedDate == today) {
      return _cache!;
    }

    if (_cachedDate != null && _cachedDate != today) {
      debugPrint('FerryService: ngày mới ($today), xoá cache cũ ($_cachedDate)');
    }

    // Try remote first
    try {
      final resp = await http
          .get(Uri.parse(_remoteUrl))
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200) {
        final json = jsonDecode(resp.body) as Map<String, dynamic>;
        _cache = FerrySchedule.fromJson(json);
        _cachedDate = today;
        await _saveToLocalStorage(resp.body);
        debugPrint('FerryService: đã tải lịch tàu từ remote');
        return _cache!;
      }
    } catch (e) {
      debugPrint('FerryService: remote fetch failed ($e)');
    }

    // Try local cache (works offline)
    final localCached = await _loadFromLocalStorage();
    if (localCached != null) {
      _cache = localCached;
      _cachedDate = today;
      debugPrint('FerryService: dùng cache localStorage');
      return _cache!;
    }

    // Fallback to bundled asset
    try {
      final raw = await rootBundle.loadString('assets/data/ferries.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _cache = FerrySchedule.fromJson(json);
      _cachedDate = today;
      await _saveToLocalStorage(raw);
    } catch (e) {
      debugPrint('FerryService.load error: $e');
      _cache = FerrySchedule(
        source: '',
        scrapedAt: '',
        seaStatus: const SeaStatus(level: SeaLevel.ok, message: 'Chưa có dữ liệu', detail: '', updatedAt: ''),
        days: [],
      );
      _cachedDate = today;
    }
    return _cache!;
  }

  static void clearCache() {
    _cache = null;
    _cachedDate = null;
  }

  static Duration timeUntilMidnight() {
    final vn = _vnNow();
    final midnight = DateTime.utc(vn.year, vn.month, vn.day + 1)
        .subtract(const Duration(hours: 7));
    return midnight.difference(DateTime.now().toUtc());
  }
}
