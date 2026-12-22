import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../data/ferry_service.dart';
import '../../../core/services/app_refresh.dart';
import '../../ferry/widgets/suspended_day_notice.dart';
import '../data/sample_places.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../ferry/widgets/sea_status_banner.dart';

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
    const segs = [
      ('tau', 'Tàu', Icons.directions_boat_outlined),
      ('stay', 'Lưu trú', Icons.hotel_outlined),
      ('eat', 'Ăn uống', Icons.restaurant_outlined),
      ('tour', 'Tour', Icons.sailing_outlined),
      ('bike', 'Xe máy', Icons.two_wheeler_outlined),
    ];
    // Chia đều năm mục để không mục nào bị khuất ở mép phải.
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          for (final (id, label, icon) in segs)
            Expanded(
              child: Pressable(
                onTap: () => _selectSeg(id),
                selected: id == _seg,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                  decoration: BoxDecoration(
                    color: id == _seg ? AppColors.teal : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(icon, size: 20, color: id == _seg ? Colors.white : AppColors.muted),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: id == _seg ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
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
    final next = nextDayWithTrips(days, _selectedDay);
    var ferries = currentDay.ferries;
    if (_routeFilter == 'sk_ls') {
      ferries = ferries.where((f) => f.from == 'Sa Kỳ').toList();
    } else if (_routeFilter == 'ls_sk') {
      ferries = ferries.where((f) => f.from == 'Lý Sơn').toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (seaStatus.level != SeaLevel.ok) ...[
          SeaStatusBanner(schedule: _schedule, onFindStay: () => _selectSeg('stay')),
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
              return Pressable(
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
        if (currentDay.ferries.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _filterChip('Tất cả', 'all'),
              _filterChip('Sa Kỳ → Lý Sơn', 'sk_ls'),
              _filterChip('Lý Sơn → Sa Kỳ', 'ls_sk'),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (currentDay.suspended)
          SuspendedDayNotice(
            day: currentDay,
            brief: _schedule!.seaStatus.isSuspended && _dayLabel(_selectedDay) == 'Hôm nay',
            nextLabel: next < 0 ? null : 'Xem ${_dayLabel(next).toLowerCase()} (${days[next].ferries.length} chuyến)',
            onNext: next < 0 ? null : () => setState(() => _selectedDay = next),
          )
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
                      onPressed: () => _bookFerry(),
                      icon: const Icon(Icons.chat_outlined, size: 16),
                      label: const Text('Hỏi vé qua Zalo cảng'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        textStyle: const TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, String value) => ChoicePill(
        label: label,
        selected: _routeFilter == value,
        onTap: () => setState(() => _routeFilter = value),
      );

  Future<void> _bookFerry() async {
    final ok = await launchUrl(Uri.parse(PortInfo.zaloUrl), mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không mở được Zalo. Gọi cảng Sa Kỳ: ${PortInfo.saKyPhoneLabel}')),
      );
    }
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
      places.sort(comparePrice);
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
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [_areaChip('Tất cả', 'all'), _areaChip('Đảo Lớn', 'dao_lon'), _areaChip('Đảo Bé', 'dao_be')],
    );
  }

  Widget _areaChip(String label, String value) => ChoicePill(
        label: label,
        selected: _areaFilter == value,
        onTap: () => setState(() => _areaFilter = value),
      );

  Widget _buildSortChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Sắp xếp', style: TextStyle(fontSize: 13, color: AppColors.muted)),
        _sortChip('Tên A–Z', 'name'),
        _sortChip('Giá thấp trước', 'price_low'),
      ],
    );
  }

  Widget _sortChip(String label, String value) => ChoicePill(
        label: label,
        selected: _sortBy == value,
        onTap: () => setState(() => _sortBy = value),
      );

  Widget _buildPlaceCard(Place p) {
    final actionLabel = switch (p.category) {
      'stay' => 'Đặt phòng',
      'eat' => 'Đặt bàn',
      'tour' => 'Đặt tour',
      'bike' => 'Thuê xe',
      _ => 'Liên hệ',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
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
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconTile(_categoryIcon(p.category), size: 52),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(p.area, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                              const SizedBox(height: 4),
                              Text(p.tags, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      p.hasPrice ? p.priceRange : 'Chưa cập nhật giá',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: p.hasPrice ? FontWeight.w700 : FontWeight.w500,
                        color: p.hasPrice ? AppColors.text : AppColors.muted,
                      ),
                    ),
                    if (p.hasPhone) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _quickActionButton(
                              icon: Icons.chat_outlined,
                              label: actionLabel,
                              onTap: () => _openZalo(p.phone),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _quickActionButton(
                              icon: Icons.phone_outlined,
                              label: 'Gọi',
                              onTap: () => _makeCall(p.phone),
                              outlined: true,
                            ),
                          ),
                        ],
                      ),
                    ],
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
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
    );
    final leading = Icon(icon, size: 18);
    return outlined
        ? OutlinedButton.icon(onPressed: onTap, icon: leading, label: Text(label), style: style)
        : ElevatedButton.icon(onPressed: onTap, icon: leading, label: Text(label), style: style);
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
