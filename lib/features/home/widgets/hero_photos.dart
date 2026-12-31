import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../sights/data/sights.dart';

/// Một ảnh ở đầu Trang chủ và điểm đến của nó.
class HeroPhoto {
  final String sightId, asset;

  /// Phần ảnh giữ lại khi cắt cho vừa khung ngang.
  final Alignment align;
  const HeroPhoto(this.sightId, this.asset, this.align);

  Sight get sight => sightById(sightId)!;
  SightPhoto get photo => sight.photos.firstWhere((p) => p.asset == asset);

  /// Dòng chữ nhỏ trên tên trang.
  String get place =>
      sightId == 'sight_daobe' ? say('ĐẢO BÉ / AN BÌNH', 'ĐẢO BÉ ISLET') : sight.shownName.toUpperCase();
}

/// Các ảnh đổi lần lượt. Chỉ chọn ảnh ngang, rõ cảnh; không lấy ảnh tàu, công trình, người chụp đã nhiều năm.
const heroPhotos = [
  HeroPhoto('sight_daobe', 'assets/images/sights/daobe_1.webp', Alignment(0, 0.9)),
  HeroPhoto('sight_thoiloi', 'assets/images/sights/thoiloi_2.webp', Alignment(0, -0.2)),
  HeroPhoto('sight_tovo', 'assets/images/sights/tovo_1.webp', Alignment(0, 0.2)),
  HeroPhoto('sight_toi', 'assets/images/sights/toi_2.webp', Alignment(0, 0.3)),
  HeroPhoto('sight_chuahang', 'assets/images/sights/chuahang_3.webp', Alignment(0, 0.3)),
];

/// Tự đổi ảnh sau mỗi [every]. Ngừng khi khách đang ở trang khác hay tắt màn hình, khi khách bấm dừng,
/// và khi máy đặt giảm chuyển động hoặc đang dùng trình đọc màn hình.
class HeroSlides extends StatefulWidget {
  final Widget Function(BuildContext context, HeroPhoto shown, Widget background, Widget control) builder;
  const HeroSlides({super.key, required this.builder});

  static const every = Duration(seconds: 6), fade = Duration(milliseconds: 900);

  @override
  State<HeroSlides> createState() => _HeroSlidesState();
}

class _HeroSlidesState extends State<HeroSlides> {
  static const _memory = 'home-hero';

  int _index = 0;

  /// Ảnh vừa rời đi, nằm dưới cho tới khi ảnh mới hiện hết.
  int? _under;

  /// Khách đã bấm dừng hoặc cho chạy tiếp. Null là chưa bấm, theo cài đặt của máy.
  bool? _paused;
  bool _still = false, _loading = false;
  Timer? _next;

  bool get _stopped => _paused ?? _still;

  @override
  void initState() {
    super.initState();
    // Cuộn xuống rồi cuộn lại, hoặc đổi thứ tiếng: giữ đúng ảnh đang xem.
    final kept = PageStorage.maybeOf(context)?.readState(context, identifier: _memory);
    if (kept is int) _index = kept % heroPhotos.length;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context) || MediaQuery.accessibleNavigationOf(context);
    _wait();
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  void _wait([Duration time = HeroSlides.every]) {
    _next?.cancel();
    if (!_stopped) _next = Timer(time, _turn);
  }

  void _turn() {
    final life = WidgetsBinding.instance.lifecycleState;
    final away = life == AppLifecycleState.hidden || life == AppLifecycleState.paused;
    if (away || !TickerMode.getNotifier(context).value) return _wait();
    _move(1, byItself: true);
  }

  /// Sang ảnh kế ([step] là 1) hoặc lùi một ảnh (-1). Tải xong mới đổi; ảnh nào mất mạng không tải được thì bỏ qua.
  Future<void> _move(int step, {bool byItself = false}) async {
    if (_loading) return;
    _loading = true;
    _next?.cancel();
    var found = false;
    for (var n = 1; n < heroPhotos.length && !found; n++) {
      final to = (_index + step * n) % heroPhotos.length;
      found = true;
      await precacheImage(AssetImage(heroPhotos[to].asset), context, onError: (_, __) => found = false);
      if (!mounted) return;
      if (!found) continue;
      if (byItself && _stopped) break; // Khách vừa bấm dừng trong lúc ảnh đang tải.
      setState(() {
        _under = _index;
        _index = to;
      });
      PageStorage.maybeOf(context)?.writeState(context, to, identifier: _memory);
    }
    _loading = false;
    _wait(found ? HeroSlides.every : const Duration(minutes: 1));
  }

  void _toggle() {
    setState(() => _paused = !_stopped);
    // Bấm cho chạy tiếp thì đổi ảnh ngay, để thấy là đã nhận.
    _stopped ? _next?.cancel() : _move(1);
  }

  Widget _image(int i) => Image.asset(
        heroPhotos[i].asset,
        key: ValueKey(i),
        fit: BoxFit.cover,
        alignment: heroPhotos[i].align,
        excludeFromSemantics: true,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const SizedBox.expand(),
      );

  @override
  Widget build(BuildContext context) {
    final background = ColoredBox(
      color: AppColors.tealDark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_under case final under?) _image(under),
          TweenAnimationBuilder<double>(
            key: ValueKey(_index),
            tween: Tween(begin: _under == null ? 1 : 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : HeroSlides.fade,
            curve: Curves.easeInOut,
            onEnd: () {
              if (mounted && _under != null) setState(() => _under = null);
            },
            builder: (_, shown, child) => Opacity(opacity: shown, child: child),
            child: _image(_index),
          ),
        ],
      ),
    );
    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final speed = d.primaryVelocity ?? 0;
        if (speed.abs() > 150) _move(speed < 0 ? 1 : -1);
      },
      child: widget.builder(context, heroPhotos[_index], background, _control()),
    );
  }

  /// Dấu chấm cho biết đang ở ảnh thứ mấy. Chạm vào để dừng hoặc cho chạy tiếp.
  Widget _control() => Pressable(
        onTap: _toggle,
        label:
            _stopped ? say('Tự đổi ảnh', 'Play the photo slideshow') : say('Dừng đổi ảnh', 'Pause the photo slideshow'),
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              Icon(_stopped ? LucideIcons.play : LucideIcons.pause, size: 13, color: Colors.white),
              for (var i = 0; i < heroPhotos.length; i++)
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 300),
                  width: i == _index ? 14 : 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: i == _index ? Colors.white : Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ),
      );
}
