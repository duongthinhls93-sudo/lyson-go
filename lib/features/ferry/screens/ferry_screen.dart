import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';
import '../widgets/port_notice_button.dart';
import '../../../core/services/push/push_opt_in_card.dart';
import '../widgets/suspended_day_notice.dart';
import '../../../core/services/app_refresh.dart';

class FerryScreen extends StatefulWidget {
  const FerryScreen({super.key});

  @override
  State<FerryScreen> createState() => _FerryScreenState();
}

class _FerryScreenState extends State<FerryScreen> {
  int _selectedDay = 0;
  String _routeFilter = 'all';
  FerrySchedule? _schedule;
  bool _loading = true;
  Timer? _countdownTimer;
  String _countdown = '';
  bool _showTips = false;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
    _scheduleMidnightRefresh();
    _startCountdown();
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_refreshSilently);
    _countdownTimer?.cancel();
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
    _updateCountdown();
  }

  void _startCountdown() {
    _updateCountdown();
    _countdownTimer = Timer.periodic(const Duration(seconds: 30), (_) => _updateCountdown());
  }

  void _updateCountdown() {
    if (_schedule == null || _schedule!.days.isEmpty) {
      setState(() => _countdown = '');
      return;
    }
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    for (final day in _schedule!.days) {
      if (day.date != todayStr) continue;
      for (final f in day.ferries) {
        final parts = f.depart.split(':');
        if (parts.length < 2) continue;
        final departTime = DateTime.utc(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
        final diff = departTime.difference(now);
        if (diff.isNegative) continue;
        final h = diff.inHours;
        final m = diff.inMinutes % 60;
        setState(() {
          _countdown = h > 0 ? '${h}h ${m}p nữa' : '$m phút nữa';
        });
        return;
      }
    }
    setState(() => _countdown = 'Hết chuyến hôm nay');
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
      _updateCountdown();
    }
  }

  FerryTrip? _nextFerry() {
    if (_schedule == null || _schedule!.days.isEmpty) return null;
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    for (final day in _schedule!.days) {
      if (day.date != todayStr) continue;
      for (final f in day.ferries) {
        final parts = f.depart.split(':');
        if (parts.length < 2) continue;
        final departTime = DateTime.utc(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
        if (departTime.isAfter(now)) return f;
      }
    }
    return null;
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
    final weekdays = ['', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    final parts = day.date.split('-');
    if (parts.length < 3) return day.display;
    return '${weekdays[dt.weekday]} ${parts[2]}/${parts[1]}';
  }

  String _scrapedTimeAgo() {
    if (_schedule == null || _schedule!.scrapedAt.isEmpty) return '';
    final scraped = DateTime.tryParse(_schedule!.scrapedAt);
    if (scraped == null) return '';
    final diff = DateTime.now().difference(scraped);
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    return '${diff.inDays} ngày trước';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch tàu cao tốc'),
        actions: [
          IconButton(
            onPressed: _loadSchedule,
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => FerryService.load(forceRefresh: true).then((s) {
                if (mounted) setState(() { _schedule = s; _selectedDay = 0; });
                _updateCountdown();
              }),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _buildSeaStatus(),
                  PortNoticeButton(url: _schedule?.seaStatus.noticeImage),
                  const PushOptInCard(),
                  const SizedBox(height: 14),
                  _buildNextFerry(),
                  const SizedBox(height: 14),
                  _buildSourceInfo(),
                  const SizedBox(height: 12),
                  _buildDayTabs(),
                  const SizedBox(height: 10),
                  _buildRouteFilter(),
                  const SizedBox(height: 12),
                  _buildFerryList(),
                  const SizedBox(height: 20),
                  _buildPortInfo(),
                  const SizedBox(height: 16),
                  _buildTravelTips(),
                ],
              ),
            ),
    );
  }

  Widget _buildSeaStatus() {
    if (_schedule == null) return const SizedBox();
    final status = _schedule!.seaStatus;

    if (status.isSuspended) {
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
                const Icon(Icons.warning_amber_rounded, color: AppColors.red, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status.message,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.redText),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(status.detail, style: const TextStyle(fontSize: 13, color: Color(0xFF6B3A26))),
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
                    onPressed: () async {
                      final phone = _schedule?.saKyPort?.phone ?? '02553842568';
                      final uri = Uri(scheme: 'tel', path: phone);
                      if (await canLaunchUrl(uri)) await launchUrl(uri);
                    },
                    icon: const Icon(Icons.phone, size: 16),
                    label: const Text('Gọi cảng Sa Kỳ'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                      side: const BorderSide(color: AppColors.red),
                      minimumSize: const Size(0, 44),
                      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final phone = _schedule?.lySonPort?.phone ?? '02553862018';
                      final uri = Uri(scheme: 'tel', path: phone);
                      if (await canLaunchUrl(uri)) await launchUrl(uri);
                    },
                    icon: const Icon(Icons.phone, size: 16),
                    label: const Text('Gọi cảng Lý Sơn'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                      side: const BorderSide(color: AppColors.red),
                      minimumSize: const Size(0, 44),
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

    if (status.level == SeaLevel.warning) {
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
                  Text(status.message, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFFE65100))),
                  const SizedBox(height: 2),
                  Text(status.detail, style: const TextStyle(fontSize: 12, color: Color(0xFF6D4C00))),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.greenBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 10, height: 10,
            decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(5)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(status.message, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                if (status.detail.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(status.detail, style: TextStyle(fontSize: 12, color: AppColors.greenText)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextFerry() {
    final next = _nextFerry();
    if (next == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.directions_boat, color: AppColors.teal, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Chuyến tàu kế tiếp', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.teal)),
                const SizedBox(height: 2),
                Text(
                  '${next.depart} · ${next.from} → ${next.to}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${next.boat} · ${next.duration}',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _countdown,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.teal),
              ),
              const SizedBox(height: 2),
              Text(next.price, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSourceInfo() {
    return Row(
      children: [
        Icon(Icons.verified, size: 14, color: AppColors.teal),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            'Nguồn: ${_schedule?.source ?? ''}',
            style: TextStyle(fontSize: 12, color: AppColors.teal, fontWeight: FontWeight.w500),
          ),
        ),
        if (_scrapedTimeAgo().isNotEmpty)
          Text('Cập nhật ${_scrapedTimeAgo()}', style: TextStyle(fontSize: 11, color: AppColors.muted)),
      ],
    );
  }

  Widget _buildDayTabs() {
    if (_schedule == null) return const SizedBox();
    final days = _schedule!.days;
    return SizedBox(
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
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.text),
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
    );
  }

  Widget _buildRouteFilter() {
    return Row(
      children: [
        _filterChip('Tất cả', 'all'),
        const SizedBox(width: 6),
        _filterChip('Sa Kỳ → Lý Sơn', 'sk_ls'),
        const SizedBox(width: 6),
        _filterChip('Lý Sơn → Sa Kỳ', 'ls_sk'),
      ],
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
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: active ? AppColors.teal : AppColors.muted),
        ),
      ),
    );
  }

  Widget _buildFerryList() {
    if (_schedule == null || _schedule!.days.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(child: Text('Chưa có dữ liệu lịch tàu', style: TextStyle(color: AppColors.muted))),
      );
    }

    final days = _schedule!.days;
    final currentDay = days[_selectedDay.clamp(0, days.length - 1)];
    if (currentDay.suspended) return SuspendedDayNotice(day: currentDay);
    var ferries = currentDay.ferries;
    if (_routeFilter == 'sk_ls') {
      ferries = ferries.where((f) => f.from == 'Sa Kỳ').toList();
    } else if (_routeFilter == 'ls_sk') {
      ferries = ferries.where((f) => f.from == 'Lý Sơn').toList();
    }

    if (ferries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(child: Text('Không có chuyến tàu', style: TextStyle(color: AppColors.muted))),
      );
    }

    return Column(
      children: ferries.map((f) => _buildFerryCard(f, departed: _isDeparted(f, currentDay))).toList(),
    );
  }

  Widget _buildFerryCard(FerryTrip f, {bool departed = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: departed ? 0.5 : 1.0,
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
                        Text('${f.boat} · ${f.duration}', style: TextStyle(fontSize: 12, color: AppColors.muted)),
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

  Widget _buildPortInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Thông tin cảng', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _buildPortCard(
          name: 'Cảng Sa Kỳ',
          address: 'Xã Bình Châu, Bình Sơn, Quảng Ngãi',
          phone: _schedule?.saKyPort?.phone ?? '0255 384 2568',
          tips: [
            'Cách TP Quảng Ngãi khoảng 20 km, đi xe khoảng 30 phút',
            'Có bãi giữ xe máy ngay cảng (10.000đ/ngày)',
            'Phòng vé mở lúc 6:00, nên đến sớm 30 phút',
            'Quầy bán đồ ăn sáng và nước ngay cảng',
          ],
        ),
        const SizedBox(height: 10),
        _buildPortCard(
          name: 'Cảng Lý Sơn',
          address: 'Thôn Đông, An Vĩnh, Lý Sơn, Quảng Ngãi',
          phone: _schedule?.lySonPort?.phone ?? '0255 386 2018',
          tips: [
            'Ngay trung tâm đảo Lớn, đi bộ được đến các homestay',
            'Nhiều xe ôm và thuê xe máy ngay cổng cảng',
            'Phòng vé mở lúc 6:30',
            'Nhớ giữ vé để xuất trình khi cần',
          ],
        ),
      ],
    );
  }

  Widget _buildPortCard({
    required String name,
    required String address,
    required String phone,
    required List<String> tips,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.anchor, size: 18, color: AppColors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              GestureDetector(
                onTap: () async {
                  final cleanPhone = phone.replaceAll(RegExp(r'[\s\-]'), '');
                  final uri = Uri(scheme: 'tel', path: cleanPhone);
                  if (await canLaunchUrl(uri)) await launchUrl(uri);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.phone, size: 14, color: AppColors.teal),
                      const SizedBox(width: 4),
                      Text('Gọi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.teal)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 14, color: AppColors.muted),
              const SizedBox(width: 4),
              Expanded(child: Text(address, style: TextStyle(fontSize: 13, color: AppColors.muted))),
            ],
          ),
          const SizedBox(height: 8),
          ...tips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 4, height: 4,
                    decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(tip, style: const TextStyle(fontSize: 13))),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTravelTips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _showTips = !_showTips),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.teal.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, size: 20, color: AppColors.teal),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Mẹo đi tàu cao tốc lần đầu',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(
                  _showTips ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.teal,
                ),
              ],
            ),
          ),
        ),
        if (_showTips) ...[
          const SizedBox(height: 10),
          _buildTipItem(
            icon: Icons.access_time,
            title: 'Đến sớm 30 phút',
            desc: 'Cổng lên tàu đóng 15 phút trước giờ khởi hành. Nên đến sớm để làm thủ tục.',
          ),
          _buildTipItem(
            icon: Icons.confirmation_number_outlined,
            title: 'Mua vé',
            desc: 'Mua tại quầy cảng hoặc đặt qua Zalo. Mùa cao điểm (hè, lễ) nên đặt trước 1-2 ngày.',
          ),
          _buildTipItem(
            icon: Icons.luggage_outlined,
            title: 'Hành lý',
            desc: 'Miễn phí 20kg/người. Hành lý cồng kềnh hoặc quá nặng tính phí thêm.',
          ),
          _buildTipItem(
            icon: Icons.sick_outlined,
            title: 'Say sóng',
            desc: 'Uống thuốc chống say 30 phút trước khi lên tàu. Ngồi giữa tàu ít rung hơn.',
          ),
          _buildTipItem(
            icon: Icons.child_care,
            title: 'Trẻ em',
            desc: 'Trẻ dưới 6 tuổi miễn phí (ngồi chung). Từ 6-11 tuổi mua nửa vé.',
          ),
          _buildTipItem(
            icon: Icons.cloud_outlined,
            title: 'Thời tiết xấu',
            desc: 'Biển động cấp 6+ tàu dừng chạy. Theo dõi app để biết trạng thái mới nhất.',
          ),
          _buildTipItem(
            icon: Icons.directions_car_outlined,
            title: 'Gửi xe',
            desc: 'Bãi giữ xe máy ngay cảng Sa Kỳ. Giá 10.000-15.000đ/ngày. Giữ phiếu cẩn thận.',
          ),
        ],
      ],
    );
  }

  Widget _buildTipItem({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.teal),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(desc, style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
          ],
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gọi cảng: $phone')));
      }
    }
  }
}
