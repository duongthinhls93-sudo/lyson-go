import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/contact.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/home_leading.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../booking/widgets/availability_badge.dart';
import '../../booking/widgets/place_facts.dart' show dateText;
import '../../map/data/map_data.dart';
import '../../map/data/map_points.dart';
import '../../partner/data/partner_access.dart';
import '../../partner/widgets/place_info_fields.dart';
import '../../partner/widgets/place_photo_editor.dart';
import '../../reviews/screens/place_code_screen.dart';
import '../data/place_gaps.dart';
import '../widgets/admin_access.dart';
import 'admin_places_screen.dart';
import 'map_points_screen.dart';

/// Quản trị sửa mọi thứ của một cơ sở ở một chỗ: thông tin, ảnh, vị trí, dấu đã xác minh.
/// [id] null là thêm cơ sở mới.
class AdminPlaceScreen extends StatefulWidget {
  final String? id;
  final String category;
  const AdminPlaceScreen({super.key, this.id, this.category = 'stay'});

  static const _path = '/admin/place';

  static void open(BuildContext context, {String? id, String category = 'stay'}) =>
      context.push(Uri(path: _path, queryParameters: {if (id != null) 'id': id, 'loai': category}).toString());

  /// Trang sửa có đường dẫn riêng, để nút Back của điện thoại chỉ lùi đúng một trang.
  static List<GoRoute> routes(GlobalKey<NavigatorState>? navigator) => [
        GoRoute(
          parentNavigatorKey: navigator,
          path: _path,
          builder: (_, s) => AdminPlaceScreen(
            id: s.uri.queryParameters['id'],
            category: placeCategories.contains(s.uri.queryParameters['loai']) ? s.uri.queryParameters['loai']! : 'stay',
          ),
          onExit: (_, __) => _AdminPlaceScreenState.opened?._mayExit() ?? true,
        ),
        GoRoute(
          parentNavigatorKey: navigator,
          path: '$_path/pin',
          builder: (_, s) {
            final id = s.uri.queryParameters['id'] ?? '', pin = pointOf(id), p = placeById(id);
            // Mở thẳng mà chưa đăng nhập, hoặc mã sai, thì về danh sách.
            if (p == null || !Account.instance.isAdmin) return const AdminPlacesScreen();
            return MapPointForm(point: pin, place: pin == null ? p : null, positionOnly: true);
          },
        ),
      ];

  @override
  State<AdminPlaceScreen> createState() => _AdminPlaceScreenState();
}

class _AdminPlaceScreenState extends State<AdminPlaceScreen> {
  static const _label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
  static const _hint = TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted);

  /// Cơ sở mới thì giữ một mã từ đầu, để bấm Lưu hai lần không ra hai cơ sở.
  late final _id = widget.id ?? 'c${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';
  late PlaceInfoInput _info;
  late TextEditingController _name, _address, _tags;
  late String _category, _area;
  Availability? _status;
  bool _busy = false, _removing = false;

  /// Lời báo ở phần thông tin, phần xác minh và phần dưới cùng.
  String? _error, _verifyError, _removeError;

  /// Trang đang mở, để hỏi trước khi khách bấm nút Back của điện thoại.
  static _AdminPlaceScreenState? opened;
  bool _leaving = false;
  Future<bool>? _asking;

  Place? get _place => placeById(_id);

  @override
  void initState() {
    super.initState();
    opened = this;
    _fill();
  }

  void _fill() {
    final p = _place;
    _info = PlaceInfoInput(p);
    _name = TextEditingController(text: p?.name);
    _address = TextEditingController(text: p == null || p.address == p.area ? '' : p.address);
    _tags = TextEditingController(text: p?.tags);
    _category = p?.category ?? widget.category;
    _area = p?.area ?? placeAreas.first;
    _status = p?.availability;
    for (final c in [_name, _address, _tags]) {
      c.addListener(_changed);
    }
    _info.changes.addListener(_changed);
  }

  void _changed() => setState(() => _error = null);

  void _clear() {
    _info.dispose();
    for (final c in [_name, _address, _tags]) {
      c.dispose();
    }
  }

  @override
  void dispose() {
    if (opened == this) opened = null;
    _clear();
    super.dispose();
  }

  bool get _onMapOnly => Places.isOnMap(_id);

  /// Tên, loại, khu vực: chủ app sửa mọi nơi, người phụ chỉ sửa được nơi nằm trên bản đồ.
  bool get _mayRename => Account.instance.isOwner || _onMapOnly;

  /// Địa chỉ và điểm nổi bật cần quy tắc bảo mật mới, trừ nơi chỉ có trên bản đồ.
  bool get _mayDetail => _onMapOnly || Account.instance.editsReady == true;

  String get _tagText =>
      _tags.text.split(RegExp(r'[·,;\n]')).map((t) => t.trim()).where((t) => t.isNotEmpty).join(' · ');

  bool get _profileChanged {
    final p = _place;
    if (p == null) return true;
    return p.name != _name.text.trim() ||
        p.category != _category ||
        p.area != _area ||
        (_mayDetail &&
            ((p.address == p.area ? '' : p.address) != _address.text.trim() || p.tags != _tagText));
  }

  bool get _infoChanged {
    final p = _place, now = _info.read(_category);
    final old = p == null ? placeInfo() : infoOf(p);
    return now.entries.any((e) => old[e.key] != e.value) || p?.availability != _status;
  }

  bool get _dirty => _place == null
      ? _name.text.trim().isNotEmpty || _infoChanged
      : (_mayRename && _profileChanged) || _infoChanged;

  Future<void> _save() async {
    final name = _name.text.trim();
    // Số cũ đang sai mà chỉ sửa tên hay khu vực thì vẫn cho lưu.
    final wrong = name.isEmpty ? 'Nhập tên cơ sở.' : (_infoChanged ? _info.problem(_category) : null);
    if (wrong != null) return setState(() => _error = wrong);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) => messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: AppColors.green));
    if (!_dirty) return say('Chưa có gì thay đổi.');
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final token = await Account.instance.idToken();
      final before = _place, now = DateTime.now().toUtc().toIso8601String();
      final profile = _mayRename && _profileChanged, info = _infoChanged;
      if (profile) {
        await Places.instance.saveProfile(
          _id, token,
          name: name, category: _category, area: _area,
          address: _mayDetail ? _address.text.trim() : null, tags: _mayDetail ? _tagText : null, //
        );
      }
      if (info) {
        final same = before?.availability == _status;
        await Places.instance.saveInfo(
          _id,
          {
            ...placeInfo(
              // Không đụng tới tình trạng thì giữ đúng giờ cơ sở đã báo.
              status: _status?.name ?? '',
              statusAt: _status == null ? '' : (same ? before?.statusAt?.toIso8601String() ?? now : now),
            ),
            ..._info.read(_category),
          },
          token,
        );
      }
      if (!mounted) return;
      final old = (_info, [_name, _address, _tags]);
      _fill();
      // Ô nhập đang hiện còn giữ bộ cũ tới khi vẽ lại xong.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        old.$1.dispose();
        for (final c in old.$2) {
          c.dispose();
        }
      });
      say(before == null ? 'Đã thêm $name. Giờ bạn thêm ảnh và vị trí ở dưới.' : 'Đã lưu. Khách thấy trong vòng 30 phút.');
    } on FirebaseRestException catch (e) {
      if (mounted) _error = e.messageVi;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _ask(String title, String text, String no, String yes, {bool danger = false}) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(no)),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: danger ? TextButton.styleFrom(foregroundColor: AppColors.red) : null,
              child: Text(yes),
            ),
          ],
        ),
      ) ==
      true;

  /// Việc bấm một nút là xong, không cần bấm Lưu. Trả về lời báo lỗi, null nếu xong.
  Future<String?> _run(Future<void> Function(String token) action) async {
    setState(() {
      _busy = true;
      _verifyError = _removeError = null;
    });
    try {
      await action(await Account.instance.idToken());
      return null;
    } on FirebaseRestException catch (e) {
      return e.messageVi;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify(Place p, bool verified) async {
    if (verified &&
        !await _ask(
            'Bạn đã kiểm tra chưa?',
            'Chỉ đánh dấu khi bạn đã gọi hoặc đến ${p.name}, và hỏi đúng ba điều này:\n\n'
                '· Tên: ${p.name}\n'
                '· Số điện thoại: ${p.hasPhone ? p.phone : 'chưa có'}\n'
                '${p.isUtility ? '· Giờ mở cửa: ${p.hasHours ? p.hours : 'chưa có'}' : '· Giá: ${p.hasPrice ? p.priceRange : 'chưa có'}'}',
            'Chưa',
            'Đã kiểm tra')) {
      return;
    }
    final error = await _run((t) => Places.instance.setVerified(p.id, verified, t));
    if (mounted) setState(() => _verifyError = error);
  }

  /// Nơi ghi sẵn trong app thì chỉ ẩn, đưa lại được. Nơi thêm sau thì xoá hẳn.
  bool get _onlyHides => Places.isBuiltIn(_id) || (_onMapOnly && MapPoints.isBuiltIn(_id));

  bool get _mayRemove => _onMapOnly || (Account.instance.isOwner && (!Places.isBuiltIn(_id) || _mayDetail));

  Future<void> _remove(Place p) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await _ask(
        'Bỏ ${p.name} khỏi app?',
        _onlyHides
            ? 'Khách sẽ không còn thấy cơ sở này. Bạn đưa lại được ở cuối trang Cơ sở dịch vụ.'
            : 'Thông tin, ảnh và vị trí của cơ sở này sẽ bị xoá hẳn, không lấy lại được.',
        'Giữ lại',
        _onlyHides ? 'Bỏ khỏi app' : 'Xoá hẳn',
        danger: true)) {
      return;
    }
    final hides = _onlyHides;
    _removing = true;
    final error = await _run((t) async {
      if (Account.instance.isOwner && !hides) await PartnerAdmin.forget(p.id);
      await Places.instance.remove(p.id, t);
    });
    if (error != null) {
      if (mounted) {
        setState(() {
          _removing = false;
          _removeError = error;
        });
      }
      return;
    }
    if (mounted) _close();
    messenger.showSnackBar(SnackBar(content: Text('Đã bỏ ${p.name}.'), backgroundColor: AppColors.green));
  }

  bool get _allowed => _place == null ? Account.instance.isOwner : Account.instance.isAdmin;

  bool get _mayGo => _leaving || _busy || _removing || !_allowed || !_dirty;

  Future<bool> _askToLeave() => _asking ??=
      _ask('Bạn chưa bấm Lưu', 'Những chỗ vừa sửa sẽ mất.', 'Ở lại', 'Bỏ thay đổi', danger: true)
          .whenComplete(() => _asking = null);

  /// Bấm mũi tên ở đầu trang.
  Future<void> _leave() async {
    if (!await _askToLeave() || !mounted) return;
    _leaving = true;
    _close();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/admin/places');

  /// Bấm nút Back của trình duyệt hay điện thoại.
  FutureOr<bool> _mayExit() async {
    if (_mayGo || await _askToLeave()) return true;
    // Trình duyệt đã lùi một bước rồi. Ghi lại trang này, để lần bấm Back sau không lùi hai bước.
    if (mounted) Router.navigate(context, () {});
    return false;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Places.instance, MapPoints.instance, Account.instance]),
        builder: (context, _) {
          final p = _place, allowed = _allowed;
          return PopScope(
            canPop: _mayGo,
            onPopInvokedWithResult: (popped, _) {
              if (!popped) _leave();
            },
            child: Scaffold(
              appBar: AppBar(
                leading: homeLeading(context, to: '/admin/places'),
                title: Text(p == null && !_removing ? 'Thêm cơ sở' : 'Sửa cơ sở'),
              ),
              body: _removing
                  ? const Center(child: CircularProgressIndicator())
                  : !allowed
                      ? AdminOnly(owner: p == null)
                      : SafeArea(
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                            children: [
                              _form(p),
                              if (p != null) ...[
                                _box('Ảnh', [PlacePhotoEditor(id: p.id, name: p.name)]),
                                if (mapLayers.containsKey(p.category)) _position(p),
                                _check(p),
                                _more(p),
                              ],
                            ],
                          ),
                        ),
            ),
          );
        },
      );

  Widget _box(String? title, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: AppCard.box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
            ],
            ...children,
          ],
        ),
      );

  Widget _form(Place? p) {
    const gap = SizedBox(height: 18), small = SizedBox(height: 8);
    final wrong = p != null && wrongPhone(p);
    final areas = {...placeAreas, _area};
    // Bản đồ không có lớp tour, nên nơi đã ghim thì không đổi sang tour được.
    final kinds = [
      for (final c in placeCategories)
        if (c == _category || c != 'tour' || pointOf(_id) == null) c,
    ];
    return _box(null, [
      if (wrong) ...[
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.amberBg, borderRadius: BorderRadius.circular(12)),
          child: Text('Số ${p.phone} đang sai nên khách gọi không được. ${phoneProblem(p.phone)}',
              style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.amber)),
        ),
        gap,
      ],
      if (_mayRename) ...[
        const Text('Tên', style: _label),
        small,
        TextField(controller: _name, maxLength: 60, textCapitalization: TextCapitalization.words),
        small,
        const Text('Loại dịch vụ', style: _label),
        small,
        _pills([
          for (final c in kinds) (ServiceKind.of(c)!.label, c == _category, () => _category = c),
        ]),
        gap,
        const Text('Khu vực', style: _label),
        small,
        _pills([for (final a in areas) (a, a == _area, () => _area = a)]),
        gap,
        if (_mayDetail) ...[
          const Text('Địa chỉ', style: _label),
          small,
          TextField(
            controller: _address,
            maxLength: 120,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Để trống thì hiện khu vực'),
          ),
          small,
          const Text('Điểm nổi bật', style: _label),
          small,
          TextField(
            controller: _tags,
            maxLength: 120,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Gần cảng, Có bữa sáng'),
          ),
          const Text('Mỗi ý cách nhau bằng dấu phẩy.', style: _hint),
          gap,
        ] else ...[
          const Text('Địa chỉ, điểm nổi bật và nút Bỏ khỏi app cần cập nhật quy tắc bảo mật. Xem thẻ vàng ở trang Quản trị.',
              style: _hint),
          gap,
        ],
      ] else ...[
        Text(p!.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text('Tên, loại và khu vực do chủ app sửa.', style: _hint),
        gap,
      ],
      PlaceInfoFields(_info, category: _category),
      gap,
      const Text('Tình trạng', style: _label),
      small,
      _pills([
        for (final a in availabilitiesOf(_category))
          (availabilityText(a, _category), a == _status, () => _status = a == _status ? null : a),
      ]),
      const SizedBox(height: 6),
      const Text('Bấm lại để bỏ chọn. "Đang tạm nghỉ" giữ tới khi bạn bỏ, mục khác chỉ hiện trong hôm nay.',
          style: _hint),
      if (_error case final note?) _problem(note),
      const SizedBox(height: 16),
      ElevatedButton(
        onPressed: _busy ? null : _save,
        child: Text(_busy ? 'Đang lưu' : p == null ? 'Thêm cơ sở' : 'Lưu thay đổi'),
      ),
    ]);
  }

  Widget _pills(List<(String, bool, VoidCallback)> items) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (label, selected, pick) in items)
            ChoicePill(
              label: label,
              selected: selected,
              onTap: () => setState(() {
                pick();
                _error = null;
              }),
            ),
        ],
      );

  Widget _position(Place p) {
    final pin = pointOf(p.id);
    return _box('Vị trí trên bản đồ', [
      Text(
        pin == null
            ? 'Chưa có vị trí nên khách chưa chỉ đường tới được.'
            : 'Đã ghim trên ${pin.needsBoat || MapConfig.onSmallIsland(pin.position) ? 'Đảo Bé' : 'Đảo Lớn'}.',
        style: const TextStyle(fontSize: 14, height: 1.5),
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: () => context.push('${AdminPlaceScreen._path}/pin?id=${p.id}'),
        icon: Icon(pin == null ? LucideIcons.mapPinPlus : LucideIcons.mapPin, size: 18),
        label: Text(pin == null ? 'Ghim vị trí' : 'Sửa vị trí'),
      ),
    ]);
  }

  Widget _check(Place p) {
    final at = p.verifiedAt;
    return _box('Xác minh', [
      Text(at == null ? 'Chưa xác minh' : 'Đã xác minh ngày ${dateText(at)}',
          style: TextStyle(
              fontSize: 14, height: 1.5, fontWeight: FontWeight.w600, color: at == null ? AppColors.muted : AppColors.teal)),
      Text('Gọi hỏi tên, số điện thoại, ${p.isUtility ? 'giờ mở cửa' : 'giá'}. Đúng thì đánh dấu, khách sẽ thấy chữ "Đã xác minh".',
          style: _hint),
      const SizedBox(height: 10),
      if (p.hasPhone && !wrongPhone(p)) ...[
        OutlinedButton.icon(
          onPressed: () => callPhone(context, p.phone),
          icon: const Icon(LucideIcons.phone, size: 18),
          label: Text('Gọi ${p.phone}'),
        ),
        const SizedBox(height: 8),
      ],
      OutlinedButton.icon(
        onPressed: _busy || Account.instance.cardsReady == false ? null : () => _verify(p, true),
        icon: const Icon(LucideIcons.badgeCheck, size: 18),
        label: Text(at == null ? 'Đánh dấu đã xác minh' : 'Vừa kiểm tra lại hôm nay'),
      ),
      if (at != null) TextButton(onPressed: _busy ? null : () => _verify(p, false), child: const Text('Bỏ dấu xác minh')),
      if (_verifyError case final note?) _problem(note),
    ]);
  }

  Widget _more(Place p) => _box('Khác', [
        OutlinedButton.icon(
          onPressed: () => context.push('/place/${p.id}'),
          icon: const Icon(LucideIcons.eye, size: 18),
          label: const Text('Xem như khách thấy'),
        ),
        if (Account.instance.reviewsReady != false && !p.isUtility) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => PlaceCodeScreen.open(context, p),
            icon: const Icon(LucideIcons.qrCode, size: 18),
            label: const Text('Mã để khách đánh giá'),
          ),
        ],
        if (_mayRemove) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _remove(p),
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
            icon: const Icon(LucideIcons.trash2, size: 18),
            label: const Text('Bỏ khỏi app'),
          ),
        ],
        if (_removeError case final note?) _problem(note),
      ]);

  Widget _problem(String text) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4, color: AppColors.red)),
      );
}
