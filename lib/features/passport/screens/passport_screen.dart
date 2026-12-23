import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section_title.dart';
import '../../listen/data/audio_guides.dart';
import '../../sights/data/sights.dart';
import '../data/keepsake.dart';
import '../data/passport.dart';

class PassportScreen extends StatelessWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hộ chiếu Lý Sơn')),
      body: ListenableBuilder(
        listenable: Passport.instance,
        builder: (context, _) {
          final stamps = Passport.instance.stamps;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              PassportProgress(count: stamps.length),
              const SizedBox(height: 22),
              const SectionTitle('Con dấu'),
              const SizedBox(height: 12),
              LayoutBuilder(builder: (_, box) {
                final width = (box.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final s in sights)
                      SizedBox(width: width, child: _StampTile(sight: s, at: stamps[s.id])),
                  ],
                );
              }),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => context.push('/scan'),
                icon: const Icon(LucideIcons.scanQrCode, size: 19),
                label: const Text('Quét mã QR để đóng dấu'),
              ),
              const SizedBox(height: 26),
              const SectionTitle('Danh hiệu'),
              const SizedBox(height: 4),
              for (final t in passportTitles) _TitleRow(title: t),
              const SizedBox(height: 22),
              const SectionTitle('Ảnh để chia sẻ'),
              const SizedBox(height: 12),
              for (final kind in KeepsakeKind.values) _KeepsakeRow(kind: kind, stamps: stamps.length),
              const SizedBox(height: 8),
              const Text(
                'Con dấu chỉ lưu trên điện thoại này. Xoá app hoặc dữ liệu trình duyệt thì con dấu cũng mất.',
                style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  final PassportTitle title;
  const _TitleRow({required this.title});

  @override
  Widget build(BuildContext context) {
    final (have, need) = title.progress(Passport.instance);
    final got = have >= need;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            IconTile(
              title.icon,
              color: got ? AppColors.peachText : AppColors.muted,
              background: got ? AppColors.peach : AppColors.borderLight,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(title.how, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              got ? 'Đã đạt' : '$have/$need',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: got ? AppColors.peachText : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeepsakeRow extends StatelessWidget {
  final KeepsakeKind kind;
  final int stamps;
  const _KeepsakeRow({required this.kind, required this.stamps});

  @override
  Widget build(BuildContext context) {
    final missing = kind.need - stamps;
    final open = missing <= 0;
    final card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconTile(
            kind.icon,
            color: open ? AppColors.teal : AppColors.muted,
            background: open ? AppColors.tealLight : AppColors.borderLight,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kind.label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  open ? kind.about : 'Cần thêm $missing con dấu',
                  style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Icon(open ? LucideIcons.chevronRight : LucideIcons.lock, size: 20, color: AppColors.muted),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: open ? Pressable(onTap: () => context.push('/passport/${kind.name}'), child: card) : card,
    );
  }
}

/// Số con dấu, danh hiệu và còn thiếu bao nhiêu để lên bậc sau.
class PassportProgress extends StatelessWidget {
  final int count;
  final VoidCallback? onTap;
  const PassportProgress({super.key, required this.count, this.onTap});

  @override
  Widget build(BuildContext context) {
    final next = passportLevels.where((l) => l.$1 > count).firstOrNull;
    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.tealDark, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  onTap == null ? (levelFor(count) ?? 'Chưa có danh hiệu') : 'Hộ chiếu Lý Sơn',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
              Text('$count/${sights.length}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
              if (onTap != null) ...[
                const SizedBox(width: 6),
                const Icon(LucideIcons.chevronRight, size: 20, color: Colors.white),
              ],
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: count / sights.length,
              minHeight: 8,
              color: const Color(0xFFF2A27E),
              backgroundColor: const Color(0xFF1B5458),
              semanticsLabel: 'Số con dấu đã có',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            next == null
                ? 'Bạn đã đến đủ các điểm trong app.'
                : 'Thêm ${next.$1 - count} con dấu để thành "${next.$2}".',
            style: const TextStyle(fontSize: 13, height: 1.4, color: Color(0xFFC9DEDB)),
          ),
        ],
      ),
    );
    return onTap == null ? card : Pressable(onTap: onTap, child: card);
  }
}

class _StampTile extends StatelessWidget {
  final Sight sight;
  final DateTime? at;
  const _StampTile({required this.sight, required this.at});

  @override
  Widget build(BuildContext context) {
    final got = at != null;
    return Pressable(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.surface,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => _StampSheet(sight: sight),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            StampMark(sightId: sight.id, got: got),
            const SizedBox(height: 10),
            Text(sight.name,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(
              got ? stampDate(at!) : 'Chưa đóng dấu',
              style: TextStyle(fontSize: 13, color: got ? AppColors.peachText : AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hình con dấu: vành kép màu cam đất khi đã có, xám khi chưa.
class StampMark extends StatelessWidget {
  final String sightId;
  final bool got;
  const StampMark({super.key, required this.sightId, required this.got});

  @override
  Widget build(BuildContext context) {
    final color = got ? AppColors.peachText : const Color(0xFFB4C1BD);
    return Transform.rotate(
      angle: got ? -0.14 : 0,
      child: Container(
        width: 76,
        height: 76,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 2.5)),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: got ? AppColors.peach : null,
            border: Border.all(color: color),
          ),
          child: Icon(stampIcons[sightId] ?? LucideIcons.mapPin, size: 30, color: color),
        ),
      ),
    );
  }
}

class _StampSheet extends StatefulWidget {
  final Sight sight;
  const _StampSheet({required this.sight});

  @override
  State<_StampSheet> createState() => _StampSheetState();
}

class _StampSheetState extends State<_StampSheet> {
  bool _checking = false;
  String? _message;

  Future<void> _checkIn() async {
    setState(() {
      _checking = true;
      _message = null;
    });
    final id = widget.sight.id;
    final target = stampPosition(id)!;
    var message = 'Không lấy được vị trí. Hãy cho phép app dùng vị trí rồi thử lại.';
    try {
      final here = await LocationService.getCurrentPosition();
      if (here != null) {
        final away = metersBetween(here, target);
        if (away <= stampRadius(id)) {
          final title = Passport.instance.titleGainedBy(() => Passport.instance.stamp(id));
          message = 'Đã đóng dấu ${widget.sight.name}.';
          if (title != null && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bạn vừa đạt danh hiệu "$title".')));
          }
        } else {
          message = 'Bạn còn cách ${widget.sight.name} khoảng ${formatMeters(away)}. Đến gần hơn rồi thử lại.';
        }
      }
    } catch (_) {
      // Giữ câu báo chung ở trên.
    }
    if (mounted) {
      setState(() {
        _checking = false;
        _message = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sight;
    final at = Passport.instance.stamps[s.id];
    final hasQr = audioGuideFor(s.id) != null;
    final hasPosition = stampPosition(s.id) != null;
    final how = [
      if (hasPosition) 'Đứng tại ${s.name} rồi bấm nút bên dưới. App chỉ dùng vị trí để so khoảng cách, không gửi đi đâu.',
      if (hasQr) '${hasPosition ? 'Hoặc quét' : 'Quét'} mã QR Lý Sơn Go của ${s.name} bằng nút quét trong app.',
    ].join('\n\n');
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: StampMark(sightId: s.id, got: at != null)),
            const SizedBox(height: 12),
            Text(s.name,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              at == null ? how : 'Đã đóng dấu ngày ${stampDate(at)}.',
              textAlign: at == null ? TextAlign.start : TextAlign.center,
              style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
            ),
            if (_message case final m? when at == null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(m, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.peachText)),
              ),
            ],
            const SizedBox(height: 18),
            if (at == null && hasPosition) ...[
              ElevatedButton.icon(
                onPressed: _checking ? null : _checkIn,
                icon: const Icon(LucideIcons.stamp, size: 19),
                label: Text(_checking ? 'Đang tìm vị trí' : 'Tôi đang ở đây'),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton(
              onPressed: () {
                Navigator.pop(context);
                context.push('/sight/${s.id}');
              },
              child: const Text('Xem điểm đến'),
            ),
          ],
        ),
      ),
    );
  }
}
