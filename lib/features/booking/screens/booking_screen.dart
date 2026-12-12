import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../data/ferry_service.dart';
import '../data/sample_places.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _seg = 'tau';
  int _selectedDay = 0;
  String _routeFilter = 'all';
  FerrySchedule? _schedule;
  bool _loading = true;
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
    _scheduleMidnightRefresh();
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    super.dispose();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final wait = FerryService.timeUntilMidnight() + const Duration(seconds: 30);
    _midnightTimer = Timer(wait, () {
      FerryService.clearCache();
      _loadSchedule();
      _scheduleMidnightRefresh();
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
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          const Text('Đặt chỗ', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          _buildSegments(),
          const SizedBox(height: 14),
          if (_seg == 'tau') _buildFerries(),
          if (_seg == 'stay') _buildPlaceCards('stay'),
          if (_seg == 'eat') _buildPlaceCards('eat'),
          if (_seg == 'tour') _buildPlaceCards('tour'),
          if (_seg == 'bike') _buildPlaceCards('bike'),
        ],
      ),
    );
  }

  Widget _buildSegments() {
    final segs = [
      ('tau', 'Tàu'),
      ('stay', 'Lưu trú'),
      ('eat', 'Ăn uống'),
      ('tour', 'Tour'),
      ('bike', 'Xe máy'),
    ];
    return Wrap(
      spacing: 8,
      children: segs.map((s) {
        final active = s.$1 == _seg;
        return ChoiceChip(
          label: Text(s.$2),
          selected: active,
          onSelected: (_) => setState(() => _seg = s.$1),
          selectedColor: AppColors.teal,
          labelStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.text,
          ),
          backgroundColor: Colors.white,
          side: active ? BorderSide.none : const BorderSide(color: AppColors.border),
          showCheckmark: false,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        );
      }).toList(),
    );
  }

  String _dayLabel(int index) {
    if (_schedule == null || index >= _schedule!.days.length) return '';
    final day = _schedule!.days[index];
    final dt = DateTime.tryParse(day.date);
    if (dt == null) return day.display;
    final now = DateTime.now();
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
                        '${days[i].ferries.length} chuyến',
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
        if (ferries.isEmpty)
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
    final departTime = DateTime(dt.year, dt.month, dt.day, int.parse(parts[0]), int.parse(parts[1]));
    return DateTime.now().isAfter(departTime);
  }

  Widget _buildFerryCard(FerryTrip f, {bool departed = false}) {
    final opacity = departed ? 0.5 : 1.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: opacity,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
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

  Widget _buildPlaceCards(String category) {
    final places = samplePlaces.where((p) => p.category == category).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return Column(
      children: places.map((p) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GestureDetector(
          onTap: () => context.push('/place/${p.id}'),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: Image.asset(
                    p.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.placeholder,
                      alignment: Alignment.center,
                      child: Icon(Icons.image, color: AppColors.muted, size: 40),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF5A623)),
                              const SizedBox(width: 2),
                              Text(
                                '${p.rating}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                ' (${p.reviewCount})',
                                style: TextStyle(fontSize: 12, color: AppColors.muted),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 14, color: AppColors.muted),
                          const SizedBox(width: 3),
                          Text(p.area, style: TextStyle(fontSize: 13, color: AppColors.muted)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(p.tags, style: TextStyle(fontSize: 13, color: AppColors.teal, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            p.priceRange,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          if (p.phone.isNotEmpty) ...[
                            Icon(Icons.phone_outlined, size: 14, color: AppColors.teal),
                            const SizedBox(width: 3),
                            Text(p.phone, style: TextStyle(fontSize: 12, color: AppColors.teal)),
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
      )).toList(),
    );
  }
}
