import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../theme/app_theme.dart';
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
                ? say('Đã bật. App sẽ báo khi cảng thông báo tàu ngừng chạy, đổi lịch hoặc chạy lại.',
                    'On. You will be told when ferries stop, change times or start again.')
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
                'bấm Chia sẻ → "Thêm vào MH chính", rồi mở app từ biểu tượng đó.',
            'This browser cannot get alerts yet. On iPhone: open in Safari, tap Share, '
                'then "Add to Home Screen", and open the app from that icon.');
      case PushState.blocked:
        sub = say('Thông báo đang bị chặn. Hãy cho phép thông báo cho trang này trong cài đặt trình duyệt.',
            'Alerts are blocked. Allow notifications for this page in your browser settings.');
      case PushState.on:
        sub = _ferry
            ? say('Đang bật. App sẽ báo khi cảng Sa Kỳ thông báo không xuất tàu, đổi lịch hoặc tàu chạy lại.',
                'On. You will be told when Sa Kỳ port stops ferries, changes the times or starts them again.')
            : 'Đang bật trên máy này. Bạn nhận tin trong khoảng 30 phút sau khi có yêu cầu. Yêu cầu gửi ban đêm thì 7 giờ sáng báo.';
      case PushState.off:
        sub = _ferry
            ? say('Nhận thông báo trên điện thoại khi cảng Sa Kỳ thông báo không xuất tàu, đổi lịch hoặc tàu chạy lại.',
                'Get an alert on your phone, in English, when Sa Kỳ port stops ferries, changes the times or starts them again.')
            : 'Nhận tin trên điện thoại này khi có nhà nghỉ, quán ăn, tour hoặc nơi cho thuê xe gửi yêu cầu.';
    }
    final canToggle = !_push.busy && (state == PushState.on || state == PushState.off);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  state == PushState.on ? LucideIcons.bellRing : LucideIcons.bell,
                  color: AppColors.teal,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_ferry ? say('Báo khi tàu ngừng chạy', 'Tell me when ferries stop') : 'Báo khi có yêu cầu mới',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(sub, style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: _push.busy
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : Switch(
                        value: state == PushState.on,
                        activeColor: AppColors.teal,
                        onChanged: canToggle ? _toggle : null,
                      ),
              ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 32, right: 6),
              child: Text(_error!, style: const TextStyle(fontSize: 12.5, color: AppColors.red)),
            ),
        ],
      ),
    );
  }
}
