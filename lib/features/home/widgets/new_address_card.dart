import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/app_address.dart';
import '../../../core/services/account.dart';
import '../../../core/services/language.dart';
import '../../../core/services/push/push_service.dart';
import '../../../core/theme/app_theme.dart';

/// Mời khách đang dùng địa chỉ cũ chuyển sang địa chỉ mới. Ở địa chỉ mới thì không hiện gì.
class NewAddressCard extends StatefulWidget {
  const NewAddressCard({super.key});

  @visibleForTesting
  static bool? debugOld;

  @override
  State<NewAddressCard> createState() => _NewAddressCardState();
}

class _NewAddressCardState extends State<NewAddressCard> {
  static final _host = Uri.parse(appAddress).host;
  bool _busy = false;

  Future<void> _move() async {
    setState(() => _busy = true);
    // Tắt tin ở trang cũ trước, để máy không báo hai lần cho cùng một tin.
    for (final kind in PushKind.values) {
      if (PushService.instance.state(kind) == PushState.on) await PushService.instance.disable(kind);
    }
    final opened = await launchUrl(Uri.parse('$appAddress#/account'), webOnlyWindowName: '_self').catchError((_) => false);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!opened) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(say('Hãy mở địa chỉ $_host', 'Please open $_host'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!(NewAddressCard.debugOld ?? Uri.base.host == Uri.parse(oldAppAddress).host)) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: AppCard.box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const Icon(LucideIcons.mapPinned, size: 22, color: AppColors.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(say('App có địa chỉ mới', 'The app has a new address'),
                      style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w600)),
                  Text(_host,
                      style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w600, color: AppColors.teal)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Text(
            [
              say('Ở trang mới, hãy bật lại thông báo và đưa app ra màn hình chính. Thông báo ở trang này sẽ tắt để không báo hai lần.',
                  'There, turn alerts on again and add the app to your home screen. Alerts from this page will stop, so you do not get them twice.'),
              Account.instance.isSignedIn
                  ? say('Đăng nhập ở trang mới thì lịch trình và mục đã lưu tự về lại.',
                      'Sign in there and your trip and saved places come back.')
                  : say('Muốn giữ lịch trình và mục đã lưu, hãy đăng nhập ở trang này trước.',
                      'To keep your trip and saved places, sign in on this page first.'),
            ].join(' '),
            style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
            onPressed: _busy ? null : _move,
            child: Text(say('Mở địa chỉ mới', 'Open the new address'), textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
