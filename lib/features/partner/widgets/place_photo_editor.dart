import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/place_photos.dart';
import '../../booking/data/places.dart';
import '../../booking/widgets/place_facts.dart';
import '../../passport/services/share_image.dart';

/// Đưa ảnh cơ sở hoặc điểm đến lên, đổi hoặc xoá. Dùng chung cho chủ cơ sở và quản trị.
class PlacePhotoEditor extends StatefulWidget {
  final String id, name;

  /// Lời nhắc dưới nút. Để trống khi trang đã nhắc chung ở trên.
  final String note;
  const PlacePhotoEditor({
    super.key,
    required this.id,
    required this.name,
    this.note = 'Dùng ảnh tự chụp tại cơ sở, nằm ngang. App tự cắt và thu nhỏ. Tránh chụp rõ mặt khách.',
  });

  static const sightNote = 'Dùng ảnh bạn tự chụp, hoặc ảnh người chụp đã cho phép. Chụp nằm ngang, tránh chụp rõ mặt người. '
      'App tự cắt và thu nhỏ.';

  @override
  State<PlacePhotoEditor> createState() => _PlacePhotoEditorState();
}

class _PlacePhotoEditorState extends State<PlacePhotoEditor> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await action();
    } on FirebaseRestException catch (e) {
      error = e.messageVi;
    } catch (_) {
      error = 'Không đọc được ảnh này. Chọn ảnh khác, loại JPG hoặc PNG.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _pick() => _run(() async {
        final jpeg = await pickCover(PlacePhotos.width, PlacePhotos.height, PlacePhotos.maxBytes);
        if (jpeg == null) return;
        await PlacePhotos.instance.save(widget.id, jpeg, await Account.instance.idToken());
      });

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá ảnh này?'),
        content: Text('Khách sẽ không còn thấy ảnh này ở trang ${widget.name}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Giữ lại')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xoá ảnh')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _run(() async => PlacePhotos.instance.delete(widget.id, await Account.instance.idToken()));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Places.instance, builder: (_, __) => _editor());

  Widget _editor() {
    final has = Places.instance.photoAt(widget.id) != null;
    const note = TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted);
    if (Account.instance.cardsReady == false) {
      return const Text('Phần ảnh sẽ dùng được sau khi chủ app cập nhật quy tắc bảo mật.', style: note);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (has) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AspectRatio(
              aspectRatio: PlacePhotos.width / PlacePhotos.height,
              child: StoredPhoto(widget.id, widget.name, empty: const ColoredBox(color: AppColors.placeholder)),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (!imageSaveSupported)
          const Text('Mở Lý Sơn Go trên trình duyệt để đưa ảnh lên.', style: note)
        else
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _pick,
                  icon: const Icon(LucideIcons.imagePlus, size: 18),
                  label: Text(_busy
                      ? 'Đang làm'
                      : has
                          ? 'Đổi ảnh'
                          : 'Thêm ảnh thật'),
                ),
              ),
              if (has)
                IconButton(
                  tooltip: 'Xoá ảnh',
                  onPressed: _busy ? null : _delete,
                  icon: const Icon(LucideIcons.trash2, size: 20, color: AppColors.red),
                ),
            ],
          ),
        const SizedBox(height: 6),
        if (widget.note.isNotEmpty) Text(widget.note, style: note),
        if (_error case final error?) ...[
          const SizedBox(height: 6),
          Text(error, style: const TextStyle(fontSize: 14, color: AppColors.red)),
        ],
      ],
    );
  }
}
