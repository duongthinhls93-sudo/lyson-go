import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../map/data/map_data.dart';
import '../../map/data/map_focus.dart';
import '../data/sample_places.dart';
import '../../../core/widgets/not_found_view.dart';

class PlaceDetailScreen extends StatelessWidget {
  final String placeId;
  const PlaceDetailScreen({super.key, required this.placeId});

  @override
  Widget build(BuildContext context) {
    final place = samplePlaces.where((p) => p.id == placeId).firstOrNull;
    if (place == null) {
      return const NotFoundView(message: 'Cơ sở này không còn nữa');
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(pinned: true, backgroundColor: AppColors.ground),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  _categoryBadge(place.category),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(LucideIcons.messageSquareText, size: 18, color: AppColors.muted),
                      const SizedBox(width: 6),
                      Text(
                        'Chưa có đánh giá',
                        style: TextStyle(fontSize: 14, color: AppColors.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _infoRow(LucideIcons.mapPin, place.address),
                  if (place.hasPhone) ...[
                    const SizedBox(height: 10),
                    _infoRow(LucideIcons.phone, place.phone),
                  ],
                  const SizedBox(height: 10),
                  _infoRow(LucideIcons.clock, place.hours),
                  const SizedBox(height: 10),
                  _infoRow(LucideIcons.banknote, place.hasPrice ? place.priceRange : 'Chưa cập nhật giá'),
                  if (mapPoints.where((p) => p.placeId == place.id).firstOrNull case final point?) ...[
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () {
                        MapFocus.pointId.value = point.id;
                        context.go('/map');
                      },
                      icon: const Icon(LucideIcons.map, size: 18),
                      label: const Text('Xem trên bản đồ'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Giới thiệu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(
                          place.description,
                          style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.text),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: place.tags.split(' · ').map((tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(tag, style: TextStyle(fontSize: 13, color: AppColors.teal, fontWeight: FontWeight.w500)),
                    )).toList(),
                  ),
                  const SizedBox(height: 24),
                  if (place.hasPhone) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _openZalo(context, place.phone),
                        icon: const Icon(LucideIcons.messageCircle, size: 18),
                        label: Text('${_actionLabel(place.category)} qua Zalo'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _makeCall(context, place.phone),
                        icon: const Icon(LucideIcons.phone, size: 18),
                        label: Text('Gọi ${place.phone}'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: AppColors.teal),
                          foregroundColor: AppColors.teal,
                          textStyle: const TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ] else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Chưa có số liên hệ đã xác nhận. Thông tin đang được bổ sung.',
                        style: TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryBadge(String cat) {
    final kind = ServiceKind.of(cat);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.teal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(kind?.icon ?? LucideIcons.mapPin, size: 14, color: AppColors.teal),
          const SizedBox(width: 4),
          Text(kind?.label ?? cat, style: TextStyle(fontSize: 12, color: AppColors.teal, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4))),
      ],
    );
  }

  Future<void> _makeCall(BuildContext context, String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri.parse('tel:$cleaned');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gọi $phone'), backgroundColor: AppColors.teal),
      );
    }
  }

  Future<void> _openZalo(BuildContext context, String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'\s+'), '');
    final zaloUri = Uri.parse('https://zalo.me/$cleaned');
    if (await canLaunchUrl(zaloUri)) {
      await launchUrl(zaloUri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mở Zalo: $phone'), backgroundColor: AppColors.teal),
      );
    }
  }

  String _actionLabel(String cat) {
    switch (cat) {
      case 'stay': return 'Đặt phòng';
      case 'eat': return 'Đặt bàn';
      case 'tour': return 'Đặt tour';
      case 'bike': return 'Thuê xe';
      default: return 'Liên hệ';
    }
  }
}
