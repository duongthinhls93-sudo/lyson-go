import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';
import '../../ferry/widgets/port_notice_button.dart';
import '../../../core/services/app_refresh.dart';

class SeaStatusCard extends StatefulWidget {
  const SeaStatusCard({super.key});

  @override
  State<SeaStatusCard> createState() => _SeaStatusCardState();
}

class _SeaStatusCardState extends State<SeaStatusCard> {
  FerrySchedule? _schedule;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    AppRefresh.instance.tick.addListener(_load);
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final schedule = await FerryService.load();
    if (mounted) {
      setState(() {
        _schedule = schedule;
        _loading = false;
      });
    }
  }

  String _todayFerryInfo() {
    if (_schedule == null) return '';
    final vn = DateTime.now().toUtc().add(const Duration(hours: 7));
    final todayStr = '${vn.year}-${vn.month.toString().padLeft(2, '0')}-${vn.day.toString().padLeft(2, '0')}';
    for (final day in _schedule!.days) {
      if (day.date == todayStr) {
        final toLS = day.ferries.where((f) => f.to == 'Lý Sơn').map((f) => f.depart).toSet().toList()..sort();
        if (toLS.isNotEmpty) {
          return 'Sa Kỳ → Lý Sơn: ${toLS.join(' và ')}';
        }
      }
    }
    return 'Cần kiểm tra lại với cảng Sa Kỳ';
  }

  String _statusTimeAgo() {
    if (_schedule == null) return '';
    final raw = _schedule!.seaStatus.updatedAt;
    if (raw.isEmpty) return '';
    final updatedAt = DateTime.tryParse(raw);
    if (updatedAt == null) return '';
    final diff = DateTime.now().toUtc().difference(updatedAt);
    if (diff.isNegative) return 'vừa xong';
    if (diff.inMinutes < 2) return 'vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    return '${diff.inDays} ngày trước';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.greenBg,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final status = _schedule?.seaStatus ??
        const SeaStatus(level: SeaLevel.ok, message: 'Chưa có dữ liệu', detail: '', updatedAt: '');

    final card = status.isSuspended
        ? _buildSuspended(status)
        : status.level == SeaLevel.warning
            ? _buildWarning(status)
            : _buildOk(status);
    if (status.noticeImage == null) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [card, PortNoticeButton(url: status.noticeImage)],
    );
  }

  Widget _buildOk(SeaStatus status) {
    return GestureDetector(
      onTap: () => context.push('/ferry'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.greenBg,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          status.message,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                      ),
                      Icon(Icons.chevron_right, size: 18, color: AppColors.green),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Hôm nay ${_todayFerryInfo()}',
                    style: TextStyle(fontSize: 13, color: AppColors.greenText),
                  ),
                  if (_statusTimeAgo().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Cập nhật ${_statusTimeAgo()}',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarning(SeaStatus status) {
    return GestureDetector(
      onTap: () => context.push('/ferry'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.waves, color: Color(0xFFE65100), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          status.message,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Color(0xFFE65100)),
                        ),
                      ),
                      Icon(Icons.chevron_right, size: 18, color: const Color(0xFFE65100)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status.detail,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF6D4C00)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hôm nay ${_todayFerryInfo()}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6D4C00)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuspended(SeaStatus status) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.redBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.red, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.message,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.redText),
                    ),
                    const SizedBox(height: 4),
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
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Homestay đối tác hỗ trợ:',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.redText),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/ferry'),
                  icon: const Icon(Icons.hotel, size: 16),
                  label: const Text('Gia hạn phòng'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red),
                    minimumSize: const Size(0, 44),
                  ),
                ),
              ),
              const SizedBox(width: 10),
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
                  label: const Text('Gọi cảng'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red),
                    minimumSize: const Size(0, 44),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
