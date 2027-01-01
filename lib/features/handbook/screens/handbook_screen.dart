import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/utils/contact.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../specialty/data/specialties.dart';
import '../../help/data/help_topics.dart';
import '../data/handbook_data.dart';
import '../widgets/island_stats.dart';
import '../widgets/season_tips.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/section_title.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/home_leading.dart';

class HandbookScreen extends StatelessWidget {
  const HandbookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(child: _buildIntro()),
          SliverToBoxAdapter(child: _buildSectionCards(context)),
          const SliverToBoxAdapter(
            child: Padding(padding: EdgeInsets.fromLTRB(18, 28, 18, 0), child: SeasonTips()),
          ),
          SliverToBoxAdapter(child: _buildEventsSection()),
          SliverToBoxAdapter(child: _buildEmergencySection()),
          const SliverToBoxAdapter(
            child: Padding(padding: EdgeInsets.fromLTRB(18, 28, 18, 0), child: IslandStats()),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(leading: homeLeading(context), pinned: true, title: Text(say('Cẩm nang Lý Sơn', 'Lý Sơn guidebook')));
  }

  Widget _buildIntro() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(color: AppColors.tealLight, borderRadius: AppCard.radius),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.bookOpen, size: 20, color: AppColors.teal),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                say('Những điều nên biết trước khi ra đảo. Mở sẵn một lần để đọc khi sóng yếu.',
                    'Things to know before you go. Open it once in advance so you can read it on a weak signal.'),
                style: const TextStyle(fontSize: 13.5, color: AppColors.tealDark, height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCards(BuildContext context) {
    String count(int n) => say('$n mục', '$n topics');
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: LinkCard([
        LinkRow(LucideIcons.lifeBuoy, say('Trợ giúp, cách dùng app', 'Help and how to use the app'),
            () => context.push('/help'), sub: count(troubleTopics.length + howToTopics.length)),
        LinkRow(LucideIcons.shoppingBasket, say('Đặc sản, quà mang về', 'Specialties to take home'),
            () => context.push('/specialties'), sub: count(specialties.length)),
        for (final s in handbookSections)
          LinkRow(_sectionIcon(s.icon), tr(s.title), () => _openSection(context, s), sub: count(s.items.length)),
      ]),
    );
  }

  Widget _buildEventsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 28, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(say('Lịch sự kiện, mùa du lịch', 'Events and travel seasons')),
          const SizedBox(height: 12),
          for (final event in lySonEvents)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: AppCard.box,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_eventLabel(event.category),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.teal)),
                  const SizedBox(height: 2),
                  Text(tr(event.name), style: const TextStyle(fontSize: 16, height: 1.35, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(tr(event.time),
                      style: const TextStyle(
                          fontSize: 13.5, height: 1.4, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text(tr(event.description), style: const TextStyle(fontSize: 14, color: AppColors.muted, height: 1.45)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmergencySection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(say('Liên hệ khẩn cấp', 'Emergency numbers')),
          const SizedBox(height: 2),
          Text(say('Nhấn để gọi ngay', 'Tap to call'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 12),
          Container(
            decoration: AppCard.box,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (i, c) in [...nationalEmergency, ...islandEmergency, ...portContacts].indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: 64, endIndent: 14, color: AppColors.borderLight),
                  _buildEmergencyItem(c),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyItem(PhoneContact contact) {
    return Builder(
      builder: (context) => Pressable(
        onTap: () => callPhone(context, contact.dial),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              IconTile.danger(contact.icon, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.shownName, style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w600)),
                    Text(contact.shownDescription, style: const TextStyle(fontSize: 13, height: 1.35, color: AppColors.muted)),
                    Text(contact.phone,
                        style: const TextStyle(fontSize: 15, height: 1.4, fontWeight: FontWeight.w700, color: AppColors.redText)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.phone, size: 19, color: AppColors.red),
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
      case 'tradition': return say('Lễ hội', 'Festival');
      case 'agriculture': return say('Nông nghiệp', 'Farming');
      case 'tourism': return say('Du lịch', 'Travel');
      case 'weather': return say('Thời tiết', 'Weather');
      default: return say('Khác', 'Other');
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
        title: Text(tr(section.title)),
        backgroundColor: AppColors.ground,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        itemCount: section.items.length,
        itemBuilder: (context, i) => _buildItem(context, section.items[i], i),
      ),
    );
  }

  Widget _buildItem(BuildContext context, HandbookItem item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppCard.box,
      child: Theme(
        // Chỉ bỏ đường kẻ, phông chữ và màu vẫn theo app.
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          // Có khoá thì cuộn đi rồi quay lại, mục đang mở vẫn mở.
          key: PageStorageKey('${section.title}-$index'),
          initiallyExpanded: index == 0,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          title: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.tealLight,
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
                  tr(item.title),
                  style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          children: [
            Text(
              tr(item.content),
              style: const TextStyle(fontSize: 14.5, color: AppColors.textSecondary, height: 1.55),
            ),
            if (item.warning != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.redBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(LucideIcons.triangleAlert, size: 16, color: AppColors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr(item.warning!),
                        style: const TextStyle(fontSize: 13.5, color: AppColors.redText, height: 1.45),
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
