import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../data/handbook_data.dart';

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
          SliverToBoxAdapter(child: _buildEventsSection()),
          SliverToBoxAdapter(child: _buildEmergencySection()),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: AppColors.teal,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0B6E78), Color(0xFF085A62)],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 30),
                Icon(Icons.menu_book, color: Colors.white.withValues(alpha: 0.3), size: 56),
                const SizedBox(height: 8),
                Text(
                  'Mọi thứ cần biết trước khi ra đảo',
                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
        ),
        title: const Text(
          'Cẩm nang Lý Sơn',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
    );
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
            Icon(Icons.offline_bolt, size: 20, color: AppColors.teal),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Cẩm nang này đọc được cả khi không có mạng. Lưu sẵn trước khi ra đảo!',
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
        children: handbookSections.map((section) {
          return GestureDetector(
            onTap: () => _openSection(context, section),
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
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _sectionColor(section.color).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _sectionIcon(section.icon),
                      color: _sectionColor(section.color),
                      size: 22,
                    ),
                  ),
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
                          '${section.items.length} mục',
                          style: TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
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
              Icon(Icons.event, size: 20, color: AppColors.teal),
              SizedBox(width: 8),
              Text(
                'Lịch sự kiện & mùa du lịch',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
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
                        color: _eventColor(event.category).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _eventLabel(event.category),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _eventColor(event.category),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.calendar_today, size: 12, color: AppColors.muted),
                    const SizedBox(width: 4),
                    Text(
                      event.time,
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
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
              Icon(Icons.emergency, size: 20, color: AppColors.red),
              SizedBox(width: 8),
              Text(
                'Liên hệ khẩn cấp',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Nhấn để gọi ngay',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          ...emergencyContacts.map((contact) => _buildEmergencyItem(contact)),
        ],
      ),
    );
  }

  Widget _buildEmergencyItem(EmergencyContact contact) {
    return Builder(
      builder: (context) => GestureDetector(
        onTap: () => _callPhone(context, contact.phone),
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
                  _emergencyIcon(contact.icon),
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
                  Icon(Icons.phone, size: 16, color: AppColors.red),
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

  Color _sectionColor(String color) {
    switch (color) {
      case 'teal': return AppColors.teal;
      case 'blue': return const Color(0xFF3498DB);
      case 'green': return AppColors.green;
      case 'orange': return const Color(0xFFE67E22);
      case 'purple': return const Color(0xFF7B4B94);
      default: return AppColors.teal;
    }
  }

  IconData _sectionIcon(String icon) {
    switch (icon) {
      case 'luggage': return Icons.luggage;
      case 'waves': return Icons.waves;
      case 'eco': return Icons.eco;
      case 'water_drop': return Icons.water_drop;
      case 'info': return Icons.info_outline;
      default: return Icons.article;
    }
  }

  Color _eventColor(String cat) {
    switch (cat) {
      case 'tradition': return const Color(0xFF7B4B94);
      case 'agriculture': return AppColors.green;
      case 'tourism': return AppColors.teal;
      case 'weather': return const Color(0xFFE67E22);
      default: return AppColors.muted;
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

  IconData _emergencyIcon(String icon) {
    switch (icon) {
      case 'police': return Icons.local_police;
      case 'medical': return Icons.medical_services;
      case 'hospital': return Icons.local_hospital;
      case 'boat': return Icons.sailing;
      case 'shield': return Icons.shield;
      case 'port': return Icons.anchor;
      default: return Icons.phone;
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
                    Icon(Icons.warning_amber, size: 16, color: AppColors.red),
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
