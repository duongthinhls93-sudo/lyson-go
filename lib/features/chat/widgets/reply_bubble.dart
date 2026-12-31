import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/router/open_route.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/contact.dart';
import '../../../core/widgets/pressable.dart';
import '../data/chat_reply.dart';
import '../data/chat_service.dart';

/// Huy hiệu tròn "LS" của trợ lý.
class AssistantBadge extends StatelessWidget {
  final double size;
  const AssistantBadge({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.teal, shape: BoxShape.circle),
          child: Text('LS',
              textScaler: TextScaler.noScaling,
              style: TextStyle(color: Colors.white, fontSize: size * 0.38, fontWeight: FontWeight.w700)),
        ),
      );
}

/// Hình của nút theo trang sẽ mở: bản đồ, chỗ ngủ, lịch trình.
IconData _iconOf(String route) {
  final uri = Uri.parse(route);
  return switch (uri.path) {
    '/map' => LucideIcons.map,
    '/trip/edit' => LucideIcons.calendarPlus,
    '/booking' => ServiceKind.of(uri.queryParameters['seg'] == 'tau' ? 'ferry' : uri.queryParameters['seg'] ?? '')?.icon ?? LucideIcons.arrowUpRight,
    _ => LucideIcons.arrowUpRight,
  };
}

/// Một câu trả lời: ý chính trước, danh sách thẳng hàng, lưu ý chữ nhạt, rồi các nút.
class ReplyBubble extends StatelessWidget {
  final ChatMessage message;
  const ReplyBubble(this.message, {super.key});

  static const _urgent = {'112', '113', '114', '115'};

  @override
  Widget build(BuildContext context) {
    final note = message.note;
    // Đang gặp chuyện thì nút gọi đứng trước, màu đỏ.
    final urgent = message.calls.any((c) => _urgent.contains(c.phone));
    final open = [
      for (final route in message.routes.take(4))
        _ReplyButton(routeLabel(route), icon: _iconOf(route), onTap: () => openAppRoute(context, route)),
    ];
    final calls = [
      for (final c in message.calls.take(3))
        _ReplyButton(c.label,
            icon: LucideIcons.phone, call: true, urgent: _urgent.contains(c.phone), onTap: () => callPhone(context, c.phone)),
    ];
    final buttons = urgent ? [...calls, ...open] : [...open, ...calls];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.only(top: 2), child: AssistantBadge()),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  container: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.border),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(18),
                        bottomLeft: Radius.circular(18),
                        bottomRight: Radius.circular(18),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...replyLines(message.body),
                        if (note != null) ...[
                          const SizedBox(height: 10),
                          Text(note, style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted)),
                        ],
                      ],
                    ),
                  ),
                ),
                if (buttons.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(spacing: 8, runSpacing: 8, children: buttons),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _bodyStyle = TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.text);

/// Giữ số điện thoại và "đ / đêm" trên cùng một dòng.
String _keepTogether(String s) => s
    .replaceAllMapped(RegExp(r'((ĐT|phone|call) )?0\d{2,3} \d{3} \d{3,4}'), (m) => m[0]!.replaceAll(' ', '\u00a0'))
    .replaceAllMapped(RegExp(r'(đ|VND) / '), (m) => '${m[1]}\u00a0/\u00a0');

/// Dòng "• …" thành gạch đầu dòng thụt lề đúng hàng, dòng thụt vào ngay sau nó là chi tiết chữ nhạt.
List<Widget> replyLines(String body) {
  final out = <Widget>[];
  var gap = false;
  for (final line in body.split('\n')) {
    if (line.trim().isEmpty) {
      gap = out.isNotEmpty;
      continue;
    }
    if (gap) out.add(const SizedBox(height: 10));
    gap = false;
    if (line.startsWith('# ')) {
      out.add(Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Semantics(
          header: true,
          child: Text(line.substring(2), style: _bodyStyle.copyWith(fontWeight: FontWeight.w700, color: AppColors.tealDark)),
        ),
      ));
    } else if (line.startsWith('•')) {
      out.add(Padding(
        padding: EdgeInsets.only(top: out.isEmpty || out.last is SizedBox ? 0 : 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ExcludeSemantics(child: SizedBox(width: 16, child: Text('•', style: TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.teal)))),
            Expanded(child: Text(_keepTogether(line.substring(1).trim()), style: _bodyStyle)),
          ],
        ),
      ));
    } else if (line.startsWith(' ')) {
      out.add(Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Text(_keepTogether(line.trim()), style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.muted)),
      ));
    } else {
      out.add(Text(_keepTogether(line), style: _bodyStyle));
    }
  }
  return out;
}

class _ReplyButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool call, urgent;
  final VoidCallback onTap;
  const _ReplyButton(this.text, {required this.icon, required this.onTap, this.call = false, this.urgent = false});

  @override
  Widget build(BuildContext context) {
    final ink = urgent ? Colors.white : AppColors.teal;
    return Pressable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: urgent ? AppColors.red : (call ? Colors.white : AppColors.tealLight),
          border: call && !urgent ? Border.all(color: AppColors.outline) : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: ink),
            const SizedBox(width: 7),
            Flexible(child: Text(text, style: TextStyle(fontSize: 13.5, color: ink, fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}
