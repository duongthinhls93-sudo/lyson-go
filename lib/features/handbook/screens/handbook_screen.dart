import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../specialty/data/specialties.dart';
import '../../help/data/help_topics.dart';
import '../data/handbook_data.dart';
import '../widgets/island_stats.dart';
import '../widgets/season_tips.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/icon_tile.dart';
import 'package:go_router/go_router.dart';

class HandbookScreen extends StatelessWidget {
  const HandbookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(child: _buildIntro()),
          SliverToBoxAdapter(child: _buildSectionCards(context)),
          const SliverToBoxAdapter(
            child: Padding(padding: EdgeInsets.fromLTRB(16, 24, 16, 0), child: SeasonTips()),
          ),
          SliverToBoxAdapter(child: _buildEventsSection()),
          SliverToBoxAdapter(child: _buildEmergencySection()),
          const SliverToBoxAdapter(
            child: Padding(padding: EdgeInsets.fromLTRB(16, 24, 16, 0), child: IslandStats()),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return const SliverAppBar(pinned: true, title: Text('Cẩm nang Lý Sơn'));
  }

  Widget _buildIntro() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.teal.withValues(alpha: 0.06),
          border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.bookOpen, size: 20, color: AppColors.teal),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Những điều nên biết trước khi ra đảo. Mở sẵn một lần để đọc khi sóng yếu.',
                style: TextStyle(fontSize: 13, color: AppColors.teal, height: 1.3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCards(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          (icon: LucideIcons.lifeBuoy, title: 'Trợ giúp, cách dùng app', count: troubleTopics.length + howToTopics.length, open: () => context.push('/help')),
          (icon: LucideIcons.shoppingBasket, title: 'Đặc sản, quà mang về', count: specialties.length, open: () => context.push('/specialties')),
          for (final s in handbookSections)
            (icon: _sectionIcon(s.icon), title: s.title, count: s.items.length, open: () => _openSection(context, s)),
        ].map((section) {
          return Pressable(
            onTap: section.open,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  IconTile(section.icon),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${section.count} mục',
                          style: TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  Icon(LucideIcons.chevronRight, color: AppColors.muted, size: 20),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEventsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.calendarDays, size: 20, color: AppColors.teal),
              SizedBox(width: 8),
              Expanded(child: Text(
                'Lịch sự kiện & mùa du lịch',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              )),
            ],
          ),
          const SizedBox(height: 12),
          ...lySonEvents.map((event) => Container(
            margin: const EdgeInsets.only(bottom: 10),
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.tealLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _eventLabel(event.category),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.tealDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        event.time,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  event.name,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  event.description,
                  style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.4),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildEmergencySection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.siren, size: 20, color: AppColors.red),
              SizedBox(width: 8),
              Expanded(child: Text(
                'Liên hệ khẩn cấp',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              )),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Nhấn để gọi ngay',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          ...[...nationalEmergency, ...portContacts].map(_buildEmergencyItem),
          const Text(
            localEmergencyNote,
            style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyItem(PhoneContact contact) {
    return Builder(
      builder: (context) => Pressable(
        onTap: () => _callPhone(context, contact.dial),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  contact.icon,
                  color: AppColors.red,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      contact.description,
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    contact.phone,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.red,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Icon(LucideIcons.phone, size: 16, color: AppColors.red),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSection(BuildContext context, HandbookSection section) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SectionDetailPage(section: section),
      ),
    );
  }

  Future<void> _callPhone(BuildContext context, String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể gọi $phone')),
        );
      }
    }
  }

  IconData _sectionIcon(String icon) {
    switch (icon) {
      case 'luggage': return LucideIcons.luggage;
      case 'waves': return LucideIcons.waves;
      case 'eco': return LucideIcons.leaf;
      case 'water_drop': return LucideIcons.droplet;
      case 'info': return LucideIcons.info;
      default: return LucideIcons.fileText;
    }
  }

  String _eventLabel(String cat) {
    switch (cat) {
      case 'tradition': return 'Lễ hội';
      case 'agriculture': return 'Nông nghiệp';
      case 'tourism': return 'Du lịch';
      case 'weather': return 'Thời tiết';
      default: return 'Khác';
    }
  }
}

class _SectionDetailPage extends StatelessWidget {
  final HandbookSection section;
  const _SectionDetailPage({required this.section});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        title: Text(section.title),
        backgroundColor: AppColors.ground,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: section.items.length,
        itemBuilder: (_, i) => _buildItem(section.items[i], i),
      ),
    );
  }

  Widget _buildItem(HandbookItem item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: index == 0,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          title: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teal,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          children: [
            Text(
              item.content,
              style: TextStyle(fontSize: 14, color: AppColors.text, height: 1.5),
            ),
            if (item.warning != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.06),
                  border: Border.all(color: AppColors.red.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(LucideIcons.triangleAlert, size: 16, color: AppColors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.warning!,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.red,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
