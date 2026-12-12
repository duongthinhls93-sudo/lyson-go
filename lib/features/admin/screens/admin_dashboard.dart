import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_service.dart';
import '../../booking/data/ferry_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  FerrySchedule? _schedule;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final s = await FerryService.load();
    if (mounted) setState(() => _schedule = s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Quản trị'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _sectionTitle('Trạng thái biển'),
            const SizedBox(height: 10),
            _buildSeaStatusCard(),
            const SizedBox(height: 20),
            _sectionTitle('Quản lý nội dung'),
            const SizedBox(height: 10),
            _buildMenuGrid(),
            const SizedBox(height: 20),
            _sectionTitle('Thống kê nhanh'),
            const SizedBox(height: 10),
            _buildStatsRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.teal, Color(0xFF0A5A63)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(24),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AuthService.instance.user?.name ?? 'Admin',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  'Quản trị viên Lý Sơn Go',
                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));
  }

  Widget _buildSeaStatusCard() {
    final sea = _schedule?.seaStatus;
    if (sea == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final Color bg;
    final Color fg;
    final IconData icon;
    final String label;
    switch (sea.level) {
      case SeaLevel.ok:
        bg = AppColors.greenBg;
        fg = AppColors.green;
        icon = Icons.check_circle;
        label = 'Biển êm — Tàu hoạt động bình thường';
      case SeaLevel.warning:
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFE65100);
        icon = Icons.warning_amber;
        label = 'Cảnh báo — ${sea.message}';
      case SeaLevel.suspended:
        bg = AppColors.redBg;
        fg = AppColors.red;
        icon = Icons.dangerous;
        label = 'Tạm dừng — ${sea.message}';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: fg, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: fg)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () => _showUpdateSeaStatus(context),
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('Cập nhật trạng thái'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid() {
    final items = [
      _AdminMenuItem(Icons.place, 'Địa điểm', '14 cơ sở', AppColors.teal),
      _AdminMenuItem(Icons.rate_review, 'Đánh giá', '[chờ duyệt]', const Color(0xFFE65100)),
      _AdminMenuItem(Icons.directions_boat, 'Lịch tàu', '${_schedule?.days.length ?? 0} ngày', AppColors.green),
      _AdminMenuItem(Icons.notifications_active, 'Thông báo', 'Gửi TB', const Color(0xFF5C6BC0)),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: items.map((item) => _buildMenuItem(item)).toList(),
    );
  }

  Widget _buildMenuItem(_AdminMenuItem item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(item.icon, color: item.color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              Text(item.sub, style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _statCard('Lượt xem hôm nay', '[số]', Icons.visibility),
        const SizedBox(width: 12),
        _statCard('Đặt chỗ tháng này', '[số]', Icons.bookmark_added),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.muted, size: 20),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }

  void _showUpdateSeaStatus(BuildContext context) {
    var selectedLevel = _schedule?.seaStatus?.level ?? SeaLevel.ok;
    final msgCtrl = TextEditingController(text: _schedule?.seaStatus?.message ?? '');
    final detailCtrl = TextEditingController(text: _schedule?.seaStatus?.detail ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Cập nhật trạng thái biển', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              const Text('Trạng thái', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: SeaLevel.values.map((level) {
                  final selected = level == selectedLevel;
                  final String label;
                  final Color color;
                  switch (level) {
                    case SeaLevel.ok:
                      label = 'Biển êm';
                      color = AppColors.green;
                    case SeaLevel.warning:
                      label = 'Cảnh báo';
                      color = const Color(0xFFE65100);
                    case SeaLevel.suspended:
                      label = 'Tạm dừng';
                      color = AppColors.red;
                  }
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    selectedColor: color.withValues(alpha: 0.15),
                    labelStyle: TextStyle(color: selected ? color : AppColors.text, fontWeight: selected ? FontWeight.w600 : FontWeight.normal),
                    side: BorderSide(color: selected ? color : AppColors.border),
                    onSelected: (_) => setSheetState(() => selectedLevel = level),
                  );
                }).toList(),
              ),
              if (selectedLevel != SeaLevel.ok) ...[
                const SizedBox(height: 16),
                const Text('Thông báo ngắn', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: msgCtrl,
                  decoration: const InputDecoration(hintText: 'VD: Sóng lớn, gió mạnh cấp 6-7'),
                ),
                const SizedBox(height: 12),
                const Text('Chi tiết (không bắt buộc)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: detailCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Thêm thông tin cho du khách'),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _applySeaStatus(selectedLevel, msgCtrl.text, detailCtrl.text);
                  },
                  child: const Text('Lưu thay đổi'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _applySeaStatus(SeaLevel level, String msg, String detail) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(level == SeaLevel.ok
            ? 'Đã cập nhật: Biển êm'
            : 'Đã cập nhật: ${level == SeaLevel.warning ? "Cảnh báo" : "Tạm dừng"} — $msg'),
        backgroundColor: AppColors.teal,
      ),
    );
    _loadData();
  }
}

class _AdminMenuItem {
  final IconData icon;
  final String label;
  final String sub;
  final Color color;
  const _AdminMenuItem(this.icon, this.label, this.sub, this.color);
}
