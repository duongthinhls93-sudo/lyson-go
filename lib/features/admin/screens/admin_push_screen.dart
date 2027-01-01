import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/push/push_opt_in_card.dart';
import '../../../core/services/push/push_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/home_leading.dart';
import '../data/outbox.dart';
import '../widgets/admin_access.dart';

/// Chủ app soạn tin gửi vào điện thoại khách, và xem tin đã gửi tới đâu.
class AdminPushScreen extends StatefulWidget {
  const AdminPushScreen({super.key});

  @override
  State<AdminPushScreen> createState() => _AdminPushScreenState();
}

class _AdminPushScreenState extends State<AdminPushScreen> {
  final _title = TextEditingController(), _body = TextEditingController();
  bool _all = false, _busy = false, _failed = false;
  String? _error;
  List<OutboxMessage>? _messages;

  @override
  void initState() {
    super.initState();
    _load();
    AppRefresh.instance.tick.addListener(_load);
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    List<OutboxMessage>? got;
    try {
      got = await Outbox.list();
    } on FirebaseRestException catch (_) {}
    if (!mounted) return;
    setState(() {
      _failed = got == null;
      if (got != null) _messages = got;
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      await _load();
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    final body = _body.text.trim();
    if (body.isEmpty) return setState(() => _error = 'Nhập nội dung tin.');
    if (_all) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Gửi cho mọi khách?'),
          content: Text('Mọi máy đã bật thông báo sẽ nhận tin này:\n\n$body'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Thôi')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Gửi')),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    await _run(() async {
      await Outbox.add(title: _title.text.trim(), body: body, all: _all);
      _title.clear();
      _body.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    const soft = TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted);
    final messages = _messages;
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context, to: '/admin'), title: const Text('Gửi thông báo')),
      body: !Account.instance.isOwner
          ? const AdminOnly(owner: true)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                const Text(
                  'Khách bật thông báo để nhận tin tàu. Chỉ nên gửi tin về tàu, thời tiết và an toàn.',
                  style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _title,
                  maxLength: 30,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Tiêu đề (không bắt buộc)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _body,
                  maxLength: 200,
                  minLines: 2,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: 'Nội dung tin', errorText: _error, errorMaxLines: 3),
                ),
                const SizedBox(height: 12),
                const Text('Gửi cho ai', style: label),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoicePill(
                        label: 'Chỉ máy của tôi, để thử', selected: !_all, onTap: () => setState(() => _all = false)),
                    ChoicePill(
                        label: 'Mọi khách đã bật thông báo', selected: _all, onTap: () => setState(() => _all = true)),
                  ],
                ),
                if (!_all) ...[
                  const SizedBox(height: 12),
                  const Text('Máy này phải bật công tắc dưới đây thì mới nhận được tin thử.', style: soft),
                  const SizedBox(height: 8),
                  const PushOptInCard(kind: PushKind.requests),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _busy ? null : _send,
                  child: Text(_busy
                      ? 'Đang lưu'
                      : _all
                          ? 'Gửi cho mọi khách'
                          : 'Gửi thử về máy tôi'),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tin không đi ngay. Máy chủ xem 30 phút một lần, lượt tới khoảng ${nextSend(DateTime.now().toUtc(), all: _all)}.'
                  '${_all ? ' Từ 22 giờ tới 7 giờ sáng thì để tới 7 giờ mới gửi.' : ''}',
                  style: soft,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                        child: Text('Tin đã soạn', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                    IconButton(
                      tooltip: 'Tải lại',
                      onPressed: _busy ? null : _load,
                      icon: const Icon(LucideIcons.refreshCw, size: 20, color: AppColors.teal),
                    ),
                  ],
                ),
                if (_failed && messages == null)
                  TextButton(onPressed: _load, child: const Text('Chưa tải được danh sách. Bấm để thử lại'))
                else if (messages == null)
                  const Center(child: CircularProgressIndicator(strokeWidth: 2))
                else if (messages.isEmpty)
                  const Text('Chưa có tin nào.', style: TextStyle(fontSize: 15))
                else
                  for (final m in messages) _message(m),
              ],
            ),
    );
  }

  Widget _message(OutboxMessage m) => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        decoration: AppCard.box,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (m.title.isNotEmpty)
                    Text(m.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  Text(m.body, style: const TextStyle(fontSize: 15, height: 1.45)),
                  const SizedBox(height: 4),
                  Text(
                    '${m.all ? 'Mọi khách' : 'Máy của tôi'}, soạn lúc ${m.madeAt}\n${m.result(DateTime.now().toUtc())}',
                    style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: m.bad
                            ? AppColors.red
                            : m.sent
                                ? AppColors.greenDark
                                : AppColors.muted),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: m.waiting ? 'Huỷ, không gửi nữa' : 'Xoá khỏi danh sách',
              onPressed: _busy || m.state == 'sending' ? null : () => _run(() => Outbox.remove(m.id)),
              icon: const Icon(LucideIcons.trash2, size: 20, color: AppColors.muted),
            ),
          ],
        ),
      );
}
