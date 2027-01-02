import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../widgets/switch_card.dart';
import '../language.dart';
import 'push_service.dart';

/// Thẻ bật/tắt thông báo đẩy: tin tàu cho khách, hoặc tin có yêu cầu mới cho chủ app.
class PushOptInCard extends StatefulWidget {
  final PushKind kind;
  const PushOptInCard({super.key, this.kind = PushKind.ferry});

  @override
  State<PushOptInCard> createState() => _PushOptInCardState();
}

class _PushOptInCardState extends State<PushOptInCard> {
  final _push = PushService.instance;
  String? _error;

  bool get _ferry => widget.kind == PushKind.ferry;

  @override
  void initState() {
    super.initState();
    _push.addListener(_changed);
  }

  @override
  void dispose() {
    _push.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _toggle(bool on) async {
    setState(() => _error = null);
    if (on) {
      final err = await _push.enable(widget.kind);
      if (mounted) setState(() => _error = err);
      if (err == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_ferry
                ? say('Đã bật. App sẽ báo khi cảng báo tàu ngừng chạy, đổi lịch, chạy lại, và báo trước khi sóng lớn có thể cấm tàu.',
                    'On. You will be told when ferries stop, change times or start again, and when rough sea may stop them.')
                : 'Đã bật. Có cơ sở gửi yêu cầu thì điện thoại này sẽ báo.'),
          ),
        );
      }
    } else {
      final err = await _push.disable(widget.kind);
      if (mounted) setState(() => _error = err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _push.state(widget.kind);
    final String sub;
    switch (state) {
      case PushState.unsupported:
        sub = say(
            'Trình duyệt này chưa nhận được thông báo. Trên iPhone: mở bằng Safari, '
                'bấm Chia sẻ, chọn "Thêm vào MH chính", rồi mở app từ biểu tượng đó.',
            'This browser cannot get alerts yet. On iPhone: open in Safari, tap Share, '
                'then "Add to Home Screen", and open the app from that icon.');
      case PushState.blocked:
        sub = say('Thông báo đang bị chặn. Hãy cho phép thông báo cho trang này trong cài đặt trình duyệt.',
            'Alerts are blocked. Allow notifications for this page in your browser settings.');
      case PushState.on:
        sub = _ferry
            ? say('Đang bật. App sẽ báo khi cảng Sa Kỳ thông báo không xuất tàu, đổi lịch hoặc tàu chạy lại, và báo trước tới 3 ngày khi dự báo sóng lớn có thể cấm tàu.',
                'On. You will be told when Sa Kỳ port stops ferries, changes the times or starts them again, and up to 3 days ahead when rough sea may stop them.')
            : 'Đang bật trên máy này. Bạn nhận tin trong khoảng 30 phút sau khi có yêu cầu. Yêu cầu gửi ban đêm thì 7 giờ sáng báo.';
      case PushState.off:
        sub = _ferry
            ? say('Nhận thông báo trên điện thoại khi cảng Sa Kỳ thông báo không xuất tàu, đổi lịch hoặc tàu chạy lại, và khi dự báo sóng lớn có thể cấm tàu.',
                'Get an alert on your phone, in English, when Sa Kỳ port stops ferries, changes the times or starts them again, and when rough sea may stop them.')
            : 'Nhận tin trên điện thoại này khi có nhà nghỉ, quán ăn, tour hoặc nơi cho thuê xe gửi yêu cầu.';
    }
    final canToggle = !_push.busy && (state == PushState.on || state == PushState.off);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SwitchCard(
        icon: state == PushState.on ? LucideIcons.bellRing : LucideIcons.bell,
        title: _ferry ? say('Báo khi tàu ngừng chạy', 'Tell me when ferries stop') : 'Báo khi có yêu cầu mới',
        text: sub,
        value: state == PushState.on,
        busy: _push.busy,
        onChanged: canToggle ? _toggle : null,
        error: _error,
      ),
    );
  }
}
