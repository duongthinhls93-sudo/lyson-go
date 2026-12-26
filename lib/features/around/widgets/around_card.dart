import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/switch_card.dart';
import '../data/around_me.dart';

/// Công tắc "Báo khi gần điểm tham quan", kèm chỗ khách đang đứng.
class AroundCard extends StatefulWidget {
  const AroundCard({super.key});

  @override
  State<AroundCard> createState() => _AroundCardState();
}

class _AroundCardState extends State<AroundCard> {
  final _around = AroundMe.instance;
  String? _error;

  Future<void> _toggle(bool on) async {
    setState(() => _error = null);
    if (!on) return _around.disable();
    final err = await _around.enable();
    if (mounted) setState(() => _error = err);
  }

  String get _text {
    final now = switch (_around.state) {
      AroundState.off => say('Tới gần một điểm tham quan, app tự báo tên nơi đó để bạn xem và nghe thuyết minh. Vị trí chỉ dùng trên máy bạn.',
          'When you get close to a sight, the app tells you what it is so you can read and listen. Your location stays on your phone.'),
      AroundState.searching => say('Đang bật. App đang tìm vị trí của bạn.', 'On. Finding your location.'),
      AroundState.blocked => say(
          'Đang bật, nhưng app chưa dùng được vị trí. Hãy bật định vị và cho phép app dùng vị trí trong cài đặt.',
          'On, but the app cannot use your location. Turn on location and allow it in your settings.'),
      AroundState.away => say('Đang bật. Ra tới đảo, app sẽ tự báo.', 'On. It starts when you reach the island.'),
      AroundState.quiet => say('Đang bật. Quanh bạn chưa có điểm tham quan nào.', 'On. There is no sight close to you now.'),
      AroundState.near => say(
          'Đang bật. ${arrivalTitle(_around.near!.$1)}, cách khoảng ${roughMeters(_around.near!.$2)}.',
          'On. ${arrivalTitle(_around.near!.$1)}, about ${roughMeters(_around.near!.$2)} away.'),
    };
    if (!_around.isOn) return now;
    return [
      now,
      say('App cần đang mở trên màn hình.', 'The app must be open on your screen.'),
      if (!_around.canNotify)
        _around.cannotEverNotify
            ? say('Trình duyệt này chưa hiện được thông báo, app chỉ báo bằng thẻ trong app. Trên iPhone, hãy đưa app ra màn hình chính.',
                'This browser cannot show notifications, so you will see a card in the app. On iPhone, add the app to your home screen.')
            : say('Thông báo đang bị chặn, app chỉ báo bằng thẻ trong app.',
                'Notifications are blocked, so you will see a card in the app.'),
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_around, AppLanguage.changes]),
        builder: (context, _) {
          final on = _around.isOn, near = _around.near;
          return SwitchCard(
            icon: on ? LucideIcons.mapPinCheck : LucideIcons.mapPin,
            title: say('Báo khi gần điểm tham quan', 'Tell me when I am near a sight'),
            text: _text,
            value: on,
            busy: _around.busy,
            onChanged: _toggle,
            error: _error,
            more: near == null
                ? null
                : TextButton(
                    onPressed: () => context.push('/sight/${near.$1.id}'),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
                    child: Text(say('Xem ${near.$1.name}', 'See ${near.$1.english.name}')),
                  ),
          );
        },
      );
}
