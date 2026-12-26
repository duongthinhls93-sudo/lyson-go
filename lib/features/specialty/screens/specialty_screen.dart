import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section_title.dart';
import '../../map/data/map_data.dart';
import '../../map/data/map_focus.dart';
import '../../map/data/map_points.dart';
import '../data/specialties.dart';
import '../../../core/widgets/home_leading.dart';

/// Đặc sản Lý Sơn: mua gì, mùa nào, xem hàng ra sao, mua ở đâu.
class SpecialtyScreen extends StatelessWidget {
  const SpecialtyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context), title: Text(say('Đặc sản Lý Sơn', 'Lý Sơn specialties'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          for (final (i, s) in specialties.indexed) _SpecialtyCard(s, open: i == 0),
          const SizedBox(height: 14),
          SectionTitle(say('Mua ở đâu', 'Where to buy')),
          const SizedBox(height: 10),
          ListenableBuilder(listenable: MapPoints.instance, builder: (context, _) => _shops(context)),
          const SizedBox(height: 24),
          SectionTitle(say('Xem sao OCOP', 'OCOP star ratings')),
          const SizedBox(height: 8),
          Text(tr(ocopNote), style: _body),
          const SizedBox(height: 24),
          SectionTitle(say('Không nên mua', 'What not to buy')),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.alertBg,
              border: Border.all(color: AppColors.alertBorder),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, t) in avoidBuying.indexed) ...[
                  if (i > 0) const SizedBox(height: 6),
                  Text(tr(t), style: _body.copyWith(color: AppColors.redText)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(say('Nguồn thông tin', 'Sources'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          for (final s in specialtySources.where((s) => s.isBook))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(s.shownTitle, style: _body),
            ),
          for (final s in specialtySources.where((s) => !s.isBook))
            Semantics(
              link: true,
              child: InkWell(
                onTap: () => launchUrl(Uri.parse(s.url), mode: LaunchMode.externalApplication),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    s.shownTitle,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.teal,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.teal,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            say('Tổng hợp từ báo chí, có thể chưa cập nhật. Mùa vụ thay đổi theo thời tiết từng năm.',
                'Put together from news reports and may be out of date. Seasons shift with the weather each year.'),
            style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _shops(BuildContext context) {
    final shops = MapPoints.instance.all.where((p) => p.category == 'shop').toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in shops) _ShopRow(p),
        Text(
          say('App chưa có cửa hàng nào được kiểm tra nguồn gốc và giá. Bạn nên hỏi giá ở vài nơi trước khi mua.',
              'No shop in the app has been checked for origin and price yet. Ask for prices in a few places before you buy.'),
          style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
        ),
      ],
    );
  }
}

const _body = TextStyle(fontSize: 14.5, height: 1.5);

class _SpecialtyCard extends StatelessWidget {
  final Specialty item;
  final bool open;
  const _SpecialtyCard(this.item, {required this.open});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.surface,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ExpansionTile(
        // Có khoá thì cuộn đi rồi quay lại, mục đang mở vẫn mở.
        key: PageStorageKey(item.id),
        initiallyExpanded: open,
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        iconColor: AppColors.muted,
        collapsedIconColor: AppColors.muted,
        leading: IconTile(item.icon),
        title: Text(tr(item.name),
            style: const TextStyle(fontSize: 16, letterSpacing: 0, fontWeight: FontWeight.w700, color: AppColors.text)),
        subtitle: Text(tr(item.sub), style: const TextStyle(fontSize: 13, letterSpacing: 0, height: 1.4, color: AppColors.muted)),
        children: [
          if (item.season.isNotEmpty) ..._part(say('Mùa', 'Season'), [tr(item.season)]),
          ..._part(say('Nên biết', 'Good to know'), item.about.map(tr).toList()),
          ..._part(say('Khi mua', 'When you buy'), item.buying.map(tr).toList()),
        ],
      ),
    );
  }

  static List<Widget> _part(String title, List<String> lines) => [
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.tealDark)),
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: lines.length == 1
                ? Text(l, style: _body)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  ', style: _body),
                      Expanded(child: Text(l, style: _body)),
                    ],
                  ),
          ),
      ];
}

class _ShopRow extends StatelessWidget {
  final MapPoint point;
  const _ShopRow(this.point);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: () {
          MapFocus.pointId.value = point.id;
          context.go('/map');
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: AppCard.box,
          child: Row(
            children: [
              const IconTile(LucideIcons.shoppingBasket, color: AppColors.sandText, background: AppColors.sand),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(point.shownName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(
                      point.hours.isEmpty ? say('Xem trên bản đồ',
                          'See on the map') : say('${point.hours} · Xem trên bản đồ',
                          '${point.shownHours} · See on the map'),
                      style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
