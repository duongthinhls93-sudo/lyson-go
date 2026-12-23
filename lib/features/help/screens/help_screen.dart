import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/contacts.dart';
import '../../../core/router/open_route.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section_title.dart';
import '../data/help_topics.dart';
import '../../../core/widgets/home_leading.dart';

Future<void> _call(BuildContext context, String phone) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await launchUrl(Uri(scheme: 'tel', path: phone.replaceAll(' ', ''))).catchError((_) => false);
  if (!ok) {
    messenger.showSnackBar(SnackBar(content: Text(say('Máy này không gọi được. Số cần gọi: $phone',
      'This device cannot make calls. The number is $phone'))));
  }
}

/// Trợ giúp: số khẩn cấp, cách xử lý sự cố và cách dùng từng chức năng.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context), title: Text(say('Trợ giúp', 'Help'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
        children: [
          SectionTitle(say('Gọi khẩn cấp', 'Emergency calls')),
          const SizedBox(height: 10),
          LayoutBuilder(builder: (context, box) {
            // Chữ phóng to thì mỗi số một hàng.
            final columns = box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 270 ? 1 : 2;
            final width = (box.maxWidth - 10 * (columns - 1)) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [for (final c in nationalEmergency) SizedBox(width: width, child: _EmergencyTile(c))],
            );
          }),
          const SizedBox(height: 16),
          Text(say('Số trên đảo Lý Sơn', 'Numbers on Lý Sơn'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          for (final c in islandEmergency) ...[_EmergencyTile(c, detail: true), const SizedBox(height: 10)],
          Text(
            say('Nói rõ bạn đang ở đảo Lý Sơn, tỉnh Quảng Ngãi, và mốc dễ nhận ra gần đó.',
                'Say that you are on Lý Sơn island, Quảng Ngãi province, and name a landmark near you.'),
            style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          SectionTitle(say('Khi gặp sự cố', 'When something goes wrong')),
          const SizedBox(height: 10),
          const _TopicList(troubleTopics),
          const SizedBox(height: 24),
          SectionTitle(say('Cách dùng app', 'How to use the app')),
          const SizedBox(height: 10),
          const _TopicList(howToTopics),
          const SizedBox(height: 24),
          Text(
            say('Chưa thấy điều bạn cần?', 'Did not find what you need?'),
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => context.push('/chat'),
            icon: const Icon(LucideIcons.circleQuestionMark, size: 18),
            label: Text(say('Hỏi trợ lý Lý Sơn', 'Ask the Lý Sơn assistant')),
          ),
        ],
      ),
    );
  }
}

class _EmergencyTile extends StatelessWidget {
  final PhoneContact contact;

  /// Ghi thêm dòng mô tả, để phân biệt hai số của cùng một nơi.
  final bool detail;
  const _EmergencyTile(this.contact, {this.detail = false});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => _call(context, contact.dial),
      label: say('Gọi ${contact.phone}, ${contact.name}', 'Call ${contact.phone}, ${contact.shownName}'),
      child: Container(
        constraints: BoxConstraints(minHeight: detail ? 64 : 90),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.redBg, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Icon(contact.icon, size: 22, color: AppColors.red),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.phone,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.redText)),
                  Text(detail ? '${contact.shownName} · ${contact.shownDescription}' : contact.shownName,
                      style: const TextStyle(fontSize: 13, height: 1.3, color: AppColors.redBody)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicList extends StatelessWidget {
  final List<HelpTopic> topics;
  const _TopicList(this.topics);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (final (i, t) in topics.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.borderLight),
            _Topic(t),
          ],
        ],
      ),
    );
  }
}

class _Topic extends StatelessWidget {
  final HelpTopic topic;
  const _Topic(this.topic);

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      childrenPadding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      iconColor: AppColors.teal,
      collapsedIconColor: AppColors.muted,
      leading: IconTile(topic.icon, size: 38),
      // Trình đọc màn hình cần biết dòng này bấm được.
      title: Semantics(
        button: true,
        child: Text(
          tr(topic.title),
          style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w600, color: AppColors.text),
        ),
      ),
      children: [
        for (final (i, step) in topic.steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(24),
                  child: Text('${i + 1}.',
                      style: const TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w700, color: AppColors.teal)),
                ),
                Expanded(
                  child: Text(tr(step), style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary)),
                ),
              ],
            ),
          ),
        if (topic.actions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final a in topic.actions)
                  OutlinedButton.icon(
                    onPressed: () => a.phone == null ? openAppRoute(context, a.route!) : _call(context, a.phone!),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    icon: Icon(a.phone == null ? LucideIcons.arrowRight : LucideIcons.phone, size: 17),
                    label: Text(tr(a.label)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
