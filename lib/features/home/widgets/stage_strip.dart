import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../trip/data/trip_plan.dart';
import '../data/home_stage.dart';

/// Năm chặng của chuyến đi trên một đường. Chặng hiện tại có tên; bấm để đổi.
class StageStrip extends StatelessWidget {
  final HomeStage stage;
  final DateTime now;
  const StageStrip({super.key, required this.stage, required this.now});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => showStageSheet(context, now),
      label: say('Trang chủ cho chặng: ${stage.title}. Bấm để đổi', 'Home page for: ${stage.title}. Tap to change'),
      child: ExcludeSemantics(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: SizedBox(
            height: 48,
            child: LayoutBuilder(builder: (_, box) {
              final step = box.maxWidth < 320 ? 26.0 : 32.0;
              return Row(
                children: [
                  for (final s in HomeStage.values) ...[
                    if (s.index > 0)
                      Expanded(
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 4),
                          height: 2,
                          color: s.index <= stage.index ? AppColors.teal : AppColors.border,
                        ),
                      ),
                    if (s == stage)
                      // Chữ to trên máy nhỏ thì thu lại cho vừa hàng.
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: box.maxWidth - (step + 4) * (HomeStage.values.length - 1)),
                        child: FittedBox(fit: BoxFit.scaleDown, child: _current(s)),
                      )
                    else
                      _step(s, step),
                  ],
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _step(HomeStage s, double size) {
    final passed = s.index < stage.index;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: passed ? AppColors.tealLight : AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: passed ? AppColors.teal : AppColors.border),
      ),
      child: Icon(s.icon, size: size / 2, color: passed ? AppColors.teal : AppColors.muted),
    );
  }

  Widget _current(HomeStage s) => Container(
        height: 40,
        padding: const EdgeInsets.only(left: 12, right: 8),
        decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(s.icon, size: 17, color: Colors.white),
            const SizedBox(width: 7),
            Text(s.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(width: 3),
            const Icon(LucideIcons.chevronDown, size: 16, color: Colors.white),
          ],
        ),
      );
}

Future<void> showStageSheet(BuildContext context, DateTime now) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(child: SingleChildScrollView(child: _StageSheet(now))),
    );

class _StageSheet extends StatefulWidget {
  final DateTime now;
  const _StageSheet(this.now);

  @override
  State<_StageSheet> createState() => _StageSheetState();
}

class _StageSheetState extends State<_StageSheet> {
  bool _locating = false, _failed = false;

  Future<void> _location(bool on) async {
    final store = HomeStageStore.instance;
    if (!on) return store.forgetLocation();
    setState(() {
      _locating = true;
      _failed = false;
    });
    final ok = await store.useLocation();
    // Vị trí chỉ có tác dụng khi để app tự nhận biết.
    if (ok) store.choose(null, TripStore.instance.plan, widget.now);
    if (!mounted) return;
    setState(() {
      _locating = false;
      _failed = !ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = HomeStageStore.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([store, TripStore.instance]),
      builder: (context, _) {
        final plan = TripStore.instance.plan;
        final chosen = store.chosen(plan, widget.now);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Text(say('Bạn đang ở chặng nào?', 'Where are you in your trip?'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            _tile(
              icon: LucideIcons.sparkles,
              title: say('App tự nhận biết', 'Let the app decide'),
              about: say(
                  'Hiện là: ${store.automatic(plan, widget.now).title}', 'Right now: ${store.automatic(plan, widget.now).title}'),
              selected: chosen == null,
              onTap: () => _pick(null),
            ),
            for (final s in HomeStage.values)
              _tile(icon: s.icon, title: s.title, about: s.about, selected: chosen == s, onTap: () => _pick(s)),
            const Divider(height: 17, color: AppColors.border),
            SwitchListTile(
              value: store.byLocation,
              onChanged: _locating ? null : _location,
              activeColor: AppColors.teal,
              contentPadding: const EdgeInsets.symmetric(horizontal: 18),
              title: Text(say('Dùng vị trí để biết bạn đã tới đảo', 'Use my location to know when I am on the island'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              subtitle: Text(
                _locating
                    ? say('Đang lấy vị trí…', 'Finding your location…')
                    : _failed
                        ? say('Chưa lấy được vị trí. Hãy bật định vị rồi thử lại.',
                            'Could not get your location. Turn on location and try again.')
                        : say('Không bật thì app dựa vào lịch chuyến đi. Vị trí chỉ dùng trên máy, không gửi đi đâu.',
                            'If this is off, the app follows your trip plan. Your location stays on this phone.'),
                style: TextStyle(fontSize: 13, height: 1.45, color: _failed ? AppColors.redText : AppColors.muted),
              ),
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }

  void _pick(HomeStage? s) {
    HomeStageStore.instance.choose(s, TripStore.instance.plan, widget.now);
    Navigator.pop(context);
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String about,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      ListTile(
        onTap: onTap,
        selected: selected,
        selectedTileColor: AppColors.tealLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18),
        leading: Icon(icon, size: 22, color: AppColors.teal),
        title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text)),
        subtitle: Text(about, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
        trailing: selected ? const Icon(LucideIcons.check, size: 20, color: AppColors.teal) : null,
      );
}
