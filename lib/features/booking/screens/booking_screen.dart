import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../data/ferry_service.dart';
import '../../../core/services/app_refresh.dart';
import '../../ferry/widgets/suspended_day_notice.dart';
import '../data/sample_places.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  /// Mục cần mở khi vào tab Đặt chỗ từ nơi khác: tau, stay, eat, tour, bike.
  static final requestedSegment = ValueNotifier<String?>(null);

  static void open(BuildContext context, String segment) {
    requestedSegment.value = segment;
    context.go('/booking');
  }

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _seg = 'tau';
  int _selectedDay = 0;
  String _routeFilter = 'all';
  String _areaFilter = 'all';
  String _sortBy = 'name';
  FerrySchedule? _schedule;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
    _scheduleMidnightRefresh();
    BookingScreen.requestedSegment.addListener(_applyRequestedSegment);
    _applyRequestedSegment();
  }

  void _applyRequestedSegment() {
    final seg = BookingScreen.requestedSegment.value;
    if (seg == null) return;
    BookingScreen.requestedSegment.value = null;
    _selectSeg(seg);
  }

  void _selectSeg(String seg) {
    setState(() {
      _seg = seg;
      _areaFilter = 'all';
      _sortBy = 'name';
    });
  }

  @override
  void dispose() {
    BookingScreen.requestedSegment.removeListener(_applyRequestedSegment);
    AppRefresh.instance.tick.removeListener(_refreshSilently);
    super.dispose();
  }

  void _scheduleMidnightRefresh() {
    // Làm mới định kỳ, khi quay lại app và lúc qua ngày: do AppRefresh báo.
    AppRefresh.instance.tick.addListener(_refreshSilently);
  }

  Future<void> _refreshSilently() async {
    final schedule = await FerryService.load();
    if (!mounted) return;
    final keepDate = (_schedule != null && _selectedDay < _schedule!.days.length)
        ? _schedule!.days[_selectedDay].date
        : null;
    final idx = schedule.days.indexWhere((d) => d.date == keepDate);
    setState(() {
      _schedule = schedule;
      _selectedDay = idx < 0 ? 0 : idx;
    });
  }

  Future<void> _loadSchedule() async {
    setState(() => _loading = true);
    final schedule = await FerryService.load();
    if (mounted) {
      setState(() {
        _schedule = schedule;
        _loading = false;
        _selectedDay = 0;
      });
    }
  }

  int _countForCategory(String cat) => samplePlaces.where((p) => p.category == cat).length;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
        children: [
          const Text('Đặt chỗ', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          const SizedBox(height: 16),
          _buildSegments(),
          const SizedBox(height: 14),
          if (_seg == 'tau') _buildFerries(),
          if (_seg == 'stay') _buildPlaceSection('stay'),
          if (_seg == 'eat') _buildPlaceSection('eat'),
          if (_seg == 'tour') _buildPlaceSection('tour'),
          if (_seg == 'bike') _buildPlaceSection('bike'),
        ],
      ),
    );
  }

  Widget _buildSegments() {
    final segs = [
      ('tau', 'Tàu', null),
      ('stay', 'Lưu trú', _countForCategory('stay')),
      ('eat', 'Ăn uống', _countForCategory('eat')),
      ('tour', 'Tour', _countForCategory('tour')),
      ('bike', 'Xe máy', _countForCategory('bike')),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          children: segs.map((s) {
            final active = s.$1 == _seg;
            final count = s.$3;
            final label = count != null ? '${s.$2} $count' : s.$2;
            return GestureDetector(
              onTap: () => _selectSeg(s.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: active ? AppColors.teal : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppColors.muted,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _dayLabel(int index) {
    if (_schedule == null || index >= _schedule!.days.length) return '';
    final day = _schedule!.days[index];
    final dt = DateTime.tryParse(day.date);
    if (dt == null) return day.display;
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    final today = DateTime(now.year, now.month, now.day);
    if (dt.isAtSameMomentAs(today)) return 'Hôm nay';
    final tomorrow = today.add(const Duration(days: 1));
    if (dt.isAtSameMomentAs(tomorrow)) return 'Ngày mai';
    final parts = day.date.split('-');
    if (parts.length < 3) return day.display;
    final weekdays = ['', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return '${weekdays[dt.weekday]} ${parts[2]}/${parts[1]}';
  }

  String _scrapedTimeAgo() {
    if (_schedule == null || _schedule!.scrapedAt.isEmpty) return '';
    final scraped = DateTime.tryParse(_schedule!.scrapedAt);
    if (scraped == null) return '';
    final diff = DateTime.now().difference(scraped);
    if (diff.inMinutes < 60) return 'Cập nhật ${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return 'Cập nhật ${diff.inHours} giờ trước';
    return 'Cập nhật ${diff.inDays} ngày trước';
  }

  Widget _buildFerries() {
    if (_loading) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(40),
        child: CircularProgressIndicator(),
      ));
    }

    if (_schedule == null || _schedule!.days.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        alignment: Alignment.center,
        child: Text('Chưa có dữ liệu lịch tàu', style: TextStyle(color: AppColors.muted)),
      );
    }

    final seaStatus = _schedule!.seaStatus;
    final days = _schedule!.days;
    final currentDay = days[_selectedDay.clamp(0, days.length - 1)];
    var ferries = currentDay.ferries;
    if (_routeFilter == 'sk_ls') {
      ferries = ferries.where((f) => f.from == 'Sa Kỳ').toList();
    } else if (_routeFilter == 'ls_sk') {
      ferries = ferries.where((f) => f.from == 'Lý Sơn').toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (seaStatus.isSuspended) ...[
          _buildSeaAlert(seaStatus),
          const SizedBox(height: 12),
        ] else if (seaStatus.level == SeaLevel.warning) ...[
          _buildSeaWarning(seaStatus),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Icon(Icons.verified, size: 14, color: AppColors.teal),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                'Nguồn: ${_schedule!.source}',
                style: TextStyle(fontSize: 12, color: AppColors.teal, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        if (_scrapedTimeAgo().isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(_scrapedTimeAgo(), style: TextStyle(fontSize: 11, color: AppColors.muted)),
        ],
        const SizedBox(height: 12),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final active = i == _selectedDay;
              return GestureDetector(
                onTap: () => setState(() => _selectedDay = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? AppColors.teal : Colors.white,
                    border: Border.all(color: active ? AppColors.teal : AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _dayLabel(i),
                        style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: active ? Colors.white : AppColors.text,
                        ),
                      ),
                      Text(
                        days[i].suspended ? 'Không xuất tàu' : '${days[i].ferries.length} chuyến',
                        style: TextStyle(fontSize: 11, color: active ? Colors.white70 : AppColors.muted),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _filterChip('Tất cả', 'all'),
            const SizedBox(width: 6),
            _filterChip('Sa Kỳ → Lý Sơn', 'sk_ls'),
            const SizedBox(width: 6),
            _filterChip('Lý Sơn → Sa Kỳ', 'ls_sk'),
          ],
        ),
        const SizedBox(height: 12),
        if (currentDay.suspended)
          SuspendedDayNotice(day: currentDay)
        else if (ferries.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            alignment: Alignment.center,
            child: Text('Không có chuyến tàu', style: TextStyle(color: AppColors.muted)),
          )
        else
          ...ferries.map((f) => _buildFerryCard(f, departed: _isDeparted(f, currentDay))),
      ],
    );
  }

  bool _isDeparted(FerryTrip f, FerryDay day) {
    final dt = DateTime.tryParse(day.date);
    if (dt == null) return false;
    final parts = f.depart.split(':');
    if (parts.length < 2) return false;
    final departTime = DateTime.utc(dt.year, dt.month, dt.day, int.parse(parts[0]), int.parse(parts[1]));
    // Giờ tàu là giờ Việt Nam: so với giờ Việt Nam hiện tại, dù máy đặt múi giờ nào.
    return DateTime.now().toUtc().add(const Duration(hours: 7)).isAfter(departTime);
  }

  Widget _buildFerryCard(FerryTrip f, {bool departed = false}) {
    final opacity = departed ? 0.5 : 1.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: opacity,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Column(
                    children: [
                      Text(f.depart, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                      Text(f.arrive, style: TextStyle(fontSize: 13, color: AppColors.muted)),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(f.from, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Icon(Icons.arrow_forward, size: 14, color: AppColors.teal),
                            ),
                            Text(f.to, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${f.boat} · ${f.duration}',
                          style: TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(f.price, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: f.seats > 30
                              ? AppColors.green.withValues(alpha: 0.1)
                              : AppColors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${f.seats} ghế',
                          style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600,
                            color: f.seats > 30 ? AppColors.green : AppColors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: departed
                  ? Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.muted.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text('Đã xuất cảng', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.muted)),
                    )
                  : ElevatedButton.icon(
                      onPressed: () => _bookFerry(f),
                      icon: const Icon(Icons.chat_outlined, size: 16),
                      label: const Text('Đặt vé qua Zalo'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final active = _routeFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _routeFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.teal.withValues(alpha: 0.1) : Colors.transparent,
          border: Border.all(color: active ? AppColors.teal : AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w500,
            color: active ? AppColors.teal : AppColors.muted,
          ),
        ),
      ),
    );
  }

  Future<void> _bookFerry(FerryTrip f) async {
    final port = f.from == 'Sa Kỳ' ? _schedule?.saKyPort : _schedule?.lySonPort;
    final phone = port?.zalo ?? '02553842568';
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-]'), '');
    final url = Uri.parse('https://zalo.me/$cleanPhone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gọi cảng: $phone')),
        );
      }
    }
  }

  Widget _buildSeaAlert(SeaStatus status) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.redBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.red, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  status.message,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.redText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            status.detail,
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B3A26)),
          ),
          if (status.resumeEstimate != null) ...[
            const SizedBox(height: 4),
            Text(
              'Dự kiến chạy lại: ${status.resumeEstimate}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF6B3A26)),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _seg = 'stay'),
                  icon: const Icon(Icons.hotel, size: 16),
                  label: const Text('Gia hạn phòng'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red),
                    minimumSize: const Size(0, 40),
                    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final phone = _schedule?.saKyPort?.phone ?? '02553842568';
                    final uri = Uri(scheme: 'tel', path: phone);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                  icon: const Icon(Icons.phone, size: 16),
                  label: const Text('Gọi cảng Sa Kỳ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red),
                    minimumSize: const Size(0, 40),
                    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSeaWarning(SeaStatus status) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE65100).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.waves, color: Color(0xFFE65100), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.message,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFFE65100)),
                ),
                const SizedBox(height: 2),
                Text(
                  status.detail,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF6D4C00)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Place> _filteredPlaces(String category) {
    var places = samplePlaces.where((p) => p.category == category).toList();
    if (_areaFilter == 'dao_lon') {
      places = places.where((p) => p.area.contains('Đảo Lớn') || p.area.contains('An Vĩnh') || p.area.contains('An Hải') || p.area.contains('Bến Đình')).toList();
    } else if (_areaFilter == 'dao_be') {
      places = places.where((p) => p.area.contains('Đảo Bé') || p.area.contains('An Bình')).toList();
    }
    if (_sortBy == 'name') {
      places.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortBy == 'price_low') {
      places.sort((a, b) => a.priceRange.compareTo(b.priceRange));
    } else if (_sortBy == 'reviews') {
      places.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    }
    return places;
  }

  Widget _buildPlaceSection(String category) {
    final places = _filteredPlaces(category);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAreaFilter(),
        const SizedBox(height: 8),
        _buildSortChips(),
        const SizedBox(height: 12),
        if (places.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Center(child: Text('Không có kết quả', style: TextStyle(color: AppColors.muted))),
          )
        else
          ...places.map((p) => _buildPlaceCard(p)),
      ],
    );
  }

  Widget _buildAreaFilter() {
    return Row(
      children: [
        Icon(Icons.location_on_outlined, size: 16, color: AppColors.muted),
        const SizedBox(width: 6),
        _areaChip('Tất cả', 'all'),
        const SizedBox(width: 6),
        _areaChip('Đảo Lớn', 'dao_lon'),
        const SizedBox(width: 6),
        _areaChip('Đảo Bé', 'dao_be'),
      ],
    );
  }

  Widget _areaChip(String label, String value) {
    final active = _areaFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _areaFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.teal.withValues(alpha: 0.1) : Colors.transparent,
          border: Border.all(color: active ? AppColors.teal : AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: active ? AppColors.teal : AppColors.muted),
        ),
      ),
    );
  }

  Widget _buildSortChips() {
    return Row(
      children: [
        Icon(Icons.sort, size: 16, color: AppColors.muted),
        const SizedBox(width: 6),
        _sortChip('Tên A-Z', 'name'),
        const SizedBox(width: 6),
        _sortChip('Giá thấp', 'price_low'),
      ],
    );
  }

  Widget _sortChip(String label, String value) {
    final active = _sortBy == value;
    return GestureDetector(
      onTap: () => setState(() => _sortBy = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppColors.teal.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? AppColors.teal : AppColors.muted),
        ),
      ),
    );
  }

  Widget _buildPlaceCard(Place p) {
    final hasPhone = p.phone.isNotEmpty && !p.phone.startsWith('[');
    final actionLabel = switch (p.category) {
      'stay' => 'Đặt phòng',
      'eat' => 'Đặt bàn',
      'tour' => 'Đặt tour',
      'bike' => 'Thuê xe',
      _ => 'Liên hệ',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => context.push('/place/${p.id}'),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: AppShadows.card,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 160,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      p.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.placeholder,
                        alignment: Alignment.center,
                        child: Icon(_categoryIcon(p.category), color: AppColors.muted, size: 40),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Mới',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.teal, letterSpacing: 0.3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 14, color: AppColors.muted),
                        const SizedBox(width: 3),
                        Expanded(child: Text(p.area, style: TextStyle(fontSize: 13, color: AppColors.muted))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(p.tags, style: TextStyle(fontSize: 13, color: AppColors.teal, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.priceRange.startsWith('[') ? 'Chưa cập nhật giá' : p.priceRange,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: p.priceRange.startsWith('[') ? AppColors.muted : AppColors.text,
                            ),
                          ),
                        ),
                        if (hasPhone) ...[
                          _quickActionButton(
                            icon: Icons.chat_outlined,
                            label: actionLabel,
                            onTap: () => _openZalo(p.phone),
                          ),
                          const SizedBox(width: 6),
                          _quickActionButton(
                            icon: Icons.phone_outlined,
                            label: 'Gọi',
                            onTap: () => _makeCall(p.phone),
                            outlined: true,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String cat) {
    return switch (cat) {
      'stay' => Icons.hotel_outlined,
      'eat' => Icons.restaurant_outlined,
      'tour' => Icons.sailing_outlined,
      'bike' => Icons.two_wheeler_outlined,
      _ => Icons.place_outlined,
    };
  }

  Widget _quickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool outlined = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : AppColors.teal,
          border: Border.all(color: AppColors.teal),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: outlined ? AppColors.teal : Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: outlined ? AppColors.teal : Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openZalo(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri.parse('https://zalo.me/$cleaned');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _makeCall(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri(scheme: 'tel', path: cleaned);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
