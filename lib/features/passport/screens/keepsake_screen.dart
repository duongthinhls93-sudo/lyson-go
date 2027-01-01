import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/app_address.dart';
import '../../../core/services/language.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../../core/widgets/pressable.dart';
import '../../sights/data/sights.dart';
import '../data/keepsake.dart';
import '../data/passport.dart';
import '../services/share_image.dart';
import '../../../core/widgets/home_leading.dart';

/// Tạo ảnh kỷ niệm hoặc giấy chứng nhận từ các con dấu, xem trước rồi gửi hoặc lưu.
class KeepsakeScreen extends StatefulWidget {
  final KeepsakeKind kind;
  const KeepsakeScreen({super.key, required this.kind});

  static const nameKey = 'keepsake_name';

  /// Thay được trong bài kiểm tra.
  @visibleForTesting
  static var draw = drawKeepsake;

  @override
  State<KeepsakeScreen> createState() => _KeepsakeScreenState();
}

class _KeepsakeScreenState extends State<KeepsakeScreen> {
  final _name = TextEditingController(text: StorageService.getString(KeepsakeScreen.nameKey) ?? '');
  final _stamps = Map.of(Passport.instance.stamps);
  late final _photos = [
    for (final s in sights)
      if (_stamps.containsKey(s.id)) ...s.photos,
  ];
  late SightPhoto? _photo = _photos.firstOrNull;

  /// Ảnh khách tự chọn; có thì dùng thay ảnh của app.
  Uint8List? _own;
  bool _useOwn = false;

  /// Hỏi một lần lúc mở: nút đổi chỗ giữa chừng sẽ làm ô nhập tên mất con trỏ.
  late final _canShare = canShareImage(Uint8List(1), _fileName);

  Uint8List? _png;
  bool _failed = false;
  String? _photoError;
  Timer? _wait;
  int _turn = 0;

  bool get _isPhoto => widget.kind == KeepsakeKind.photo;
  String get _fileName => _isPhoto ? 'ly-son-ky-niem.jpg' : 'ly-son-chung-nhan.jpg';

  @override
  void initState() {
    super.initState();
    if (_stamps.length >= widget.kind.need) _draw();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _name.dispose();
    super.dispose();
  }

  /// Ảnh luôn được vẽ sẵn, để nút Chia sẻ gửi ngay khi bấm.
  Future<void> _draw() async {
    final turn = ++_turn;
    try {
      final own = _useOwn ? _own : null;
      final photo = !_isPhoto || own != null || _photo == null
          ? own
          : (await rootBundle.load(_photo!.asset)).buffer.asUint8List();
      final png = await KeepsakeScreen.draw(
        kind: widget.kind,
        stamps: _stamps,
        name: _name.text,
        title: Passport.instance.earnedTitles.lastOrNull?.name,
        photo: photo,
        // Ảnh này khách gửi ra ngoài app, nên giấy phép đòi có lối tới tên tác giả. Ảnh phạm vi công cộng thì không.
        credit: own != null || _photo == null || _photo!.license == publicDomain ? null : creditsAddress,
      );
      if (!mounted || turn != _turn) return;
      setState(() {
        _png = png;
        _failed = false;
      });
    } catch (_) {
      if (mounted && turn == _turn) setState(() => _failed = true);
    }
  }

  void _nameChanged(String value) {
    // Bỏ ảnh cũ để không gửi nhầm ảnh còn tên cũ.
    setState(() => _png = null);
    StorageService.setString(KeepsakeScreen.nameKey, value.trim());
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 500), _draw);
  }

  void _use({SightPhoto? photo, bool own = false}) {
    setState(() {
      _photo = photo ?? _photo;
      _useOwn = own;
      _photoError = null;
      _png = null;
    });
    _draw();
  }

  Future<void> _pick() async {
    try {
      final bytes = await pickPhoto();
      if (bytes == null || !mounted) return;
      _own = bytes;
      _use(own: true);
    } catch (_) {
      if (mounted) {
        setState(() => _photoError = say('Không mở được ảnh này. Bạn chọn ảnh khác giúp nhé.',
          'This photo could not be opened. Please choose another one.'));
      }
    }
  }

  Future<void> _share(Uint8List png) async {
    try {
      await shareImage(png, _fileName);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(say('Chưa gửi được ảnh. Bạn bấm Lưu ảnh rồi đăng từ máy.',
              'The image was not sent. Tap Save image, then post it from your phone.'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_stamps.length < widget.kind.need) {
      return NotFoundView(
        message: say('Cần ${widget.kind.need} con dấu để tạo ${widget.kind.label.toLowerCase()}',
            'You need ${widget.kind.need} ${widget.kind.need == 1 ? 'stamp' : 'stamps'} to make this'),
        detail: say('Đến điểm tham quan rồi đóng dấu trong Hộ chiếu Lý Sơn.',
            'Visit a sight, then collect its stamp in the Lý Sơn Passport.'),
      );
    }
    final png = _png;
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context), title: Text(widget.kind.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AspectRatio(
                aspectRatio: keepsakeSize.aspectRatio,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ColoredBox(
                    color: AppColors.placeholder,
                    child: _failed
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(say('Chưa tạo được ảnh.',
                                      'The image was not made.'), style: TextStyle(fontSize: 15)),
                                  TextButton(onPressed: _draw, child: Text(say('Thử lại', 'Try again'))),
                                ],
                              ),
                            ),
                          )
                        : png == null
                            ? Center(child: CircularProgressIndicator(semanticsLabel: say('Đang tạo ảnh',
                                'Making the image')))
                            : Image.memory(png,
                                fit: BoxFit.cover, semanticLabel: say('${widget.kind.label}, ${_stamps.length} con dấu',
                                    '${widget.kind.title}, ${_stamps.length} stamps')),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (imageSaveSupported) ...[
            if (_canShare) ...[
              ElevatedButton.icon(
                onPressed: png == null ? null : () => _share(png),
                icon: const Icon(LucideIcons.share2, size: 19),
                label: Text(say('Chia sẻ', 'Share')),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton.icon(
              onPressed: png == null ? null : () => saveImage(png, _fileName),
              icon: const Icon(LucideIcons.download, size: 19),
              label: Text(say('Lưu ảnh', 'Save image')),
            ),
          ] else
            Text(say('Bạn chụp màn hình để giữ ảnh này.',
                'Take a screenshot to keep this image.'), style: TextStyle(fontSize: 14, height: 1.5)),
          const SizedBox(height: 22),
          TextField(
            controller: _name,
            onChanged: _nameChanged,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: say('Tên trên ảnh', 'Name on the image'),
              hintText: _isPhoto ? say('Có thể để trống',
                  'You can leave this empty') : say('Du khách Lý Sơn',
                  'Lý Sơn guest'),
            ),
          ),
          if (_isPhoto) ...[
            const SizedBox(height: 12),
            Text(say('Ảnh nền', 'Background photo'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (_own case final own?)
                  _PhotoChoice(
                    image: MemoryImage(own),
                    label: say('Ảnh của bạn', 'Your photo'),
                    selected: _useOwn,
                    onTap: () => _use(own: true),
                  ),
                for (final (i, p) in _photos.indexed)
                  _PhotoChoice(
                    image: AssetImage(p.asset),
                    label: say('Ảnh đảo số ${i + 1}', 'Island photo ${i + 1}'),
                    selected: !_useOwn && p == _photo,
                    onTap: () => _use(photo: p),
                  ),
              ],
            ),
            if (imageSaveSupported) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pick,
                icon: const Icon(LucideIcons.imagePlus, size: 19),
                label: Text(_own == null ? say('Chọn ảnh của bạn',
                    'Choose your photo') : say('Chọn ảnh khác',
                    'Choose another photo')),
              ),
            ],
            if (_photoError case final e?) ...[
              const SizedBox(height: 10),
              Semantics(
                liveRegion: true,
                child: Text(e, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.redText)),
              ),
            ],
          ],
          const SizedBox(height: 18),
          Text(
            say('Ảnh được tạo ngay trên máy bạn. Tên và ảnh của bạn không gửi đi đâu, cho tới khi bạn tự chia sẻ.',
                'The image is made on your phone. Your name and photo are not sent anywhere until you share them yourself.'),
            style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _PhotoChoice extends StatelessWidget {
  final ImageProvider image;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PhotoChoice({required this.image, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        selected: selected,
        label: label,
        child: Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? AppColors.teal : Colors.transparent, width: 2.5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Image(image: image, fit: BoxFit.cover, excludeFromSemantics: true),
          ),
        ),
      );
}
