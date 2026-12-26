import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/here.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../listen/data/audio_guides.dart';
import '../../sights/data/sights.dart';
import '../../sights/widgets/sight_thumb.dart';
import '../data/around_me.dart';

/// Bọc ngoài mọi trang: hiện thẻ "Bạn đang ở gần …" ở phía dưới, trên thanh tab.
class AroundHost extends StatefulWidget {
  final GoRouter router;
  final Widget child;
  const AroundHost({super.key, required this.router, required this.child});

  @override
  State<AroundHost> createState() => _AroundHostState();
}

class _AroundHostState extends State<AroundHost> {
  /// Thẻ tự ẩn sau chừng này, trừ khi khách dùng trình đọc màn hình.
  static const _stay = Duration(seconds: 25);

  final _around = AroundMe.instance;
  Timer? _hide;
  bool _inviting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _around.openPage = () {
      final pages = widget.router.routerDelegate.currentConfiguration;
      return pages.isEmpty ? '' : pages.last.matchedLocation;
    };
    _around.arrival.addListener(_arrived);
    widget.router.routerDelegate.addListener(_moved);
  }

  @override
  void dispose() {
    _hide?.cancel();
    _around.arrival.removeListener(_arrived);
    widget.router.routerDelegate.removeListener(_moved);
    super.dispose();
  }

  /// Khách mở trang của nơi đó bằng cách khác, ví dụ bấm vào thông báo: cất thẻ đi.
  void _moved() => scheduleMicrotask(() {
        if (_around.isOpen(_around.arrival.value?.$1.id)) _around.closeArrival();
      });

  void _arrived() {
    _hide?.cancel();
    if (_around.arrival.value == null) return;
    HapticFeedback.mediumImpact();
    if (MediaQuery.accessibleNavigationOf(context)) return;
    _hide = Timer(_stay, _around.closeArrival);
  }

  void _open(String route, {Object? extra}) {
    _around.closeArrival();
    widget.router.push(route, extra: extra);
  }

  Future<void> _accept() async {
    setState(() {
      _inviting = true;
      _error = null;
    });
    final err = await _around.enable();
    if (mounted) {
      setState(() {
        _inviting = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(child: widget.child),
          ListenableBuilder(
            listenable: Listenable.merge([_around, _around.arrival, Here.instance, AppLanguage.changes]),
            builder: (context, _) {
              final hit = _around.arrival.value;
              final card = hit != null
                  ? _arrivalCard(hit.$1, hit.$2)
                  : _around.shouldInvite || _inviting
                      ? _inviteCard()
                      : null;
              final still = MediaQuery.disableAnimationsOf(context);
              return Positioned(
                left: 12,
                right: 12,
                // Chừa thanh tab, để khách vẫn chuyển trang được khi thẻ đang hiện.
                bottom: MediaQuery.viewPaddingOf(context).bottom + 78,
                child: AnimatedSwitcher(
                  duration: still ? Duration.zero : const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(a),
                      child: child,
                    ),
                  ),
                  child: card == null
                      ? const SizedBox.shrink()
                      : Align(
                          key: ValueKey(hit?.$1.id ?? 'invite'),
                          alignment: Alignment.bottomCenter,
                          heightFactor: 1,
                          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: card),
                        ),
                ),
              );
            },
          ),
        ],
      );

  Widget _arrivalCard(Sight s, double meters) => _Card(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(width: 60, height: 60, child: SightThumb(s)),
        ),
        small: s.id == 'sight_daobe'
            ? say('Bạn đang ở', 'You are on')
            : say('Bạn đang ở gần · khoảng ${roughMeters(meters)}', 'You are near · about ${roughMeters(meters)}'),
        title: s.shownName,
        text: s.notice == null ? s.shownSub : say('Có lưu ý an toàn, hãy đọc trước khi vào.', 'There is a safety notice. Read it first.'),
        warn: s.notice != null,
        onClose: _around.closeArrival,
        actions: [
          if (audioGuideFor(s.id) != null)
            ElevatedButton.icon(
              onPressed: () => _open('/listen/${s.id}', extra: listenFromApp),
              icon: const Icon(LucideIcons.headphones, size: 18),
              label: Text(say('Nghe', 'Listen')),
            ),
          OutlinedButton(
            onPressed: () => _open('/sight/${s.id}'),
            child: Text(say('Xem nơi này', 'See this place')),
          ),
        ],
      );

  Widget _inviteCard() => _Card(
        leading: const IconTile(LucideIcons.mapPinCheck, size: 48),
        title: say('Bạn đang ở Lý Sơn', 'You are on Lý Sơn'),
        text: _error ??
            say('Để app báo khi bạn đến gần điểm tham quan nhé? Vị trí chỉ dùng trên máy bạn.',
                'Want the app to tell you when you are near a sight? Your location stays on your phone.'),
        warn: _error != null,
        onClose: _around.decline,
        actions: [
          ElevatedButton(
            onPressed: _inviting ? null : _accept,
            child: Text(_inviting ? say('Đang bật', 'Turning on') : say('Bật', 'Turn on')),
          ),
          OutlinedButton(onPressed: _around.decline, child: Text(say('Không cần', 'No thanks'))),
        ],
      );
}

class _Card extends StatelessWidget {
  final Widget leading;
  final String? small;
  final String title, text;
  final bool warn;
  final VoidCallback onClose;
  final List<Widget> actions;

  const _Card({
    required this.leading,
    this.small,
    required this.title,
    required this.text,
    required this.warn,
    required this.onClose,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: AppCard.radius, boxShadow: AppShadows.elevated),
          child: Material(
            color: AppColors.surface,
            shape: const RoundedRectangleBorder(borderRadius: AppCard.radius, side: AppCard.line),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      leading,
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (small != null)
                              Text(small!, style: const TextStyle(fontSize: 13, height: 1.35, color: AppColors.muted)),
                            Text(title, style: const TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(
                              text,
                              style: TextStyle(
                                  fontSize: 14, height: 1.4, color: warn ? AppColors.redText : AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Pressable(
                        onTap: onClose,
                        label: say('Đóng', 'Close'),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(LucideIcons.x, size: 20, color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Row(
                      children: [
                        for (final (i, a) in actions.indexed) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(child: a),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
