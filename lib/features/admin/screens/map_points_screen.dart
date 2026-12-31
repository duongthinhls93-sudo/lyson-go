import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/close_page.dart';
import '../../../core/utils/open_hours.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart' show Place, utilityCategories;
import '../../map/data/geo_text.dart';
import '../../map/data/map_data.dart';
import '../../map/data/map_focus.dart';
import '../../map/data/map_points.dart';
import '../../map/widgets/place_marker.dart';
import '../../partner/data/partner_access.dart' show phoneProblem;
import '../../sights/data/nearby_sights.dart';
import '../../sights/data/sights.dart';
import '../../../core/widgets/home_leading.dart';
import '../../../core/widgets/unsaved_guard.dart';
import '../widgets/admin_access.dart';

/// Admin xem, thêm, sửa và xoá điểm trên bản đồ.
class MapPointsScreen extends StatefulWidget {
  const MapPointsScreen({super.key});

  @override
  State<MapPointsScreen> createState() => _MapPointsScreenState();
}

class _MapPointsScreenState extends State<MapPointsScreen> {
  final _points = MapPoints.instance;

  @override
  void initState() {
    super.initState();
    if (Account.instance.isSignedIn) _points.refresh(force: true);
  }

  void _edit([MapPoint? point, Place? place, Sight? sight]) => Navigator.of(context).push(
        MaterialPageRoute<void>(
            fullscreenDialog: true, builder: (_) => MapPointForm(point: point, place: place, sight: sight)),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([Account.instance, _points, Places.instance]),
      builder: (context, _) {
        final allowed = Account.instance.isAdmin;
        final missing =
            allPlaces.where((p) => mapLayers.containsKey(p.category) && pointOf(p.id) == null).toList();
        // Ghim của cơ sở đã bỏ thì đưa lại ở trang Cơ sở dịch vụ.
        final hidden = builtInPoints
            .where((p) => _points.isHidden(p.id) && !Places.instance.isHidden(p.placeId ?? ''))
            .toList();
        final noPin = sights.where((s) => sightPoint(s) == null && !_points.isHidden(s.id)).toList();
        return Scaffold(
          appBar: AppBar(leading: homeLeading(context, to: '/admin'), title: const Text('Điểm trên bản đồ')),
          floatingActionButton: allowed
              ? FloatingActionButton.extended(
                  onPressed: _edit,
                  backgroundColor: AppColors.teal,
                  foregroundColor: Colors.white,
                  icon: const Icon(LucideIcons.mapPinPlus),
                  label: const Text('Thêm điểm'),
                )
              : null,
          body: !allowed
              ? const AdminOnly()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 96),
                  children: [
                    if (missing.isNotEmpty) ...[
                      _title('Cơ sở chưa có vị trí (${missing.length})'),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Đến tận nơi, bấm vào tên rồi bấm "Tôi đang đứng ở đây". Khách sẽ chỉ đường được tới đó.',
                          style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
                        ),
                      ),
                      for (final p in missing)
                        ListTile(
                          onTap: () => _edit(null, p),
                          leading: const Icon(LucideIcons.mapPinOff, size: 22, color: AppColors.muted),
                          title: Text(p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          subtitle: Text(p.address, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                          trailing: const Icon(LucideIcons.mapPinPlus, size: 19, color: AppColors.teal),
                        ),
                    ],
                    if (noPin.isNotEmpty) ...[
                      _title('Điểm đến chưa có vị trí (${noPin.length})'),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Ghim xong, trang của điểm đó tự có nút "Xem trên bản đồ" và danh sách điểm gần đây.',
                          style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
                        ),
                      ),
                      for (final s in noPin)
                        ListTile(
                          onTap: () => _edit(null, null, s),
                          leading: Icon(s.group.icon, size: 22, color: AppColors.muted),
                          title: Text(s.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          subtitle: Text(s.area, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                          trailing: const Icon(LucideIcons.mapPinPlus, size: 19, color: AppColors.teal),
                        ),
                    ],
                    for (final e in mapLayers.entries)
                      if (mapPoints.where((p) => p.category == e.key).toList() case final list when list.isNotEmpty) ...[
                        _title('${e.value.label} (${list.length})'),
                        for (final p in list)
                          ListTile(
                            onTap: () => _edit(p),
                            leading: Icon(pointIcon(p), color: e.value.color, size: 22),
                            title: Text(p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              [
                                if (p.phone.isNotEmpty) p.phone else if (e.key != 'sight') 'Chưa có số điện thoại',
                                if (e.key == 'sight' && p.phone.isEmpty) p.description,
                                if (p.hours.isNotEmpty) p.hours,
                              ].join(' · '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, color: AppColors.muted),
                            ),
                            trailing: const Icon(LucideIcons.pencil, size: 18, color: AppColors.muted),
                          ),
                      ],
                    if (hidden.isNotEmpty) ...[
                      _title('Đã ẩn'),
                      for (final p in hidden)
                        ListTile(
                          leading: const Icon(LucideIcons.eyeOff, size: 22, color: AppColors.muted),
                          title: Text(p.name, style: const TextStyle(fontSize: 15)),
                          trailing: TextButton(onPressed: () => _restore(p), child: const Text('Hiện lại')),
                        ),
                    ],
                  ],
                ),
        );
      },
    );
  }

  Future<void> _restore(MapPoint p) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _points.restore(p.id, await Account.instance.idToken());
    } on FirebaseRestException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.messageVi)));
    }
  }

  static Widget _title(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      );
}

class MapPointForm extends StatefulWidget {
  final MapPoint? point;

  /// Thêm vị trí cho một cơ sở đã có trong app: điền sẵn tên, loại, số điện thoại.
  final Place? place;

  /// Thêm vị trí cho một điểm đến đã có bài viết: ghim lấy luôn mã của điểm đó.
  final Sight? sight;

  /// Mở từ trang sửa cơ sở: chỉ hỏi vị trí, vì tên, số điện thoại, giờ đã sửa ở trang đó.
  final bool positionOnly;
  const MapPointForm({super.key, this.point, this.place, this.sight, this.positionOnly = false});

  @override
  State<MapPointForm> createState() => _MapPointFormState();
}

class _MapPointFormState extends State<MapPointForm> {
  late final _old = widget.point;
  late String _category = _old?.category ?? widget.place?.category ?? (widget.sight == null ? 'util' : 'sight');
  late String? _placeId = _old?.placeId;
  late LatLng? _position = _old?.position;
  late final _name = TextEditingController(text: _old?.name ?? widget.sight?.name);
  late final _where = TextEditingController(text: _old == null ? '' : _format(_old.position));
  late final _phone = TextEditingController(text: _old?.phone);
  late final _hours = TextEditingController(text: _old?.hours);
  late final _note = TextEditingController(text: _old?.description);
  bool _busy = false;
  bool _locating = false;
  String? _whereNote;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.place case final place?) _pickPlace(place.id);
    _before;
  }

  late final _fields = [_name, _where, _phone, _hours, _note];
  late final _before = _filled;
  String get _filled => [_category, _placeId, for (final c in _fields) c.text].join('|');

  static String _format(LatLng p) => '${p.latitude.toStringAsFixed(6)}, ${p.longitude.toStringAsFixed(6)}';

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  void _readWhere(String text) => setState(() {
        _position = parseLatLng(text);
        _whereNote = null;
      });

  Future<void> _useMyPosition() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    try {
      final p = await LocationService.getPosition();
      if (!mounted) return;
      if (p == null) {
        _error = 'Máy chưa cho app dùng vị trí. Hãy cho phép rồi thử lại.';
      } else {
        _position = LatLng(p.latitude, p.longitude);
        _where.text = _format(_position!);
        _whereNote = 'Sai số khoảng ${p.accuracy.round()} m.'
            '${p.accuracy > 30 ? ' Hơi lớn: hãy ra chỗ thoáng rồi bấm lại.' : ''}';
      }
    } catch (_) {
      _error = LocationService.problem;
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _pickPlace(String? id) => setState(() {
        _placeId = id;
        final p = id == null ? null : placeById(id);
        if (p == null) return;
        _name.text = p.name;
        if (p.hasPhone && phoneProblem(p.phone) == null) _phone.text = p.phone;
        if (parseHours(p.hours) != null) _hours.text = p.hours;
      });

  String? _problem() {
    final p = _position;
    if (_name.text.trim().isEmpty) return 'Nhập tên địa điểm.';
    if (p == null) {
      return isShortMapLink(_where.text)
          ? 'Đường dẫn rút gọn không có toạ độ. Trong Google Maps, nhấn giữ vào đúng chỗ đó, '
              'rồi sao chép dãy số hiện ra.'
          : 'Chưa có vị trí. Bấm "Tôi đang đứng ở đây" hoặc dán toạ độ.';
    }
    if (!MapConfig.contains(p)) return 'Vị trí này nằm ngoài đảo Lý Sơn. Kiểm tra lại dãy số.';
    // Số tổng đài như 1900 xxxx vẫn nhận, chỉ chặn số di động thiếu hoặc dư chữ số.
    if (!widget.positionOnly && RegExp(r'^\s*0[35789]').hasMatch(_phone.text)) {
      if (phoneProblem(_phone.text) case final wrong?) return wrong;
    }
    if (_hours.text.trim().isNotEmpty && parseHours(_hours.text) == null) {
      return 'Giờ mở cửa ghi như sau: 07:00 – 21:00 hoặc 24/24.';
    }
    return null;
  }

  Future<void> _run(Future<void> Function(String token) action, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(await Account.instance.idToken());
      if (mounted) closePage(context);
      messenger.showSnackBar(SnackBar(content: Text(done), backgroundColor: AppColors.green));
    } on FirebaseRestException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.messageVi;
      });
    }
  }

  void _save() {
    final problem = _problem();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final point = MapPoint(
      id: _old?.id ?? widget.sight?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      category: _category,
      position: _position!,
      description: _note.text.trim(),
      placeId: _placeId,
      needsBoat: MapConfig.onSmallIsland(_position!),
      phone: _phone.text.trim(),
      hours: _hours.text.trim(),
      area: _old?.area ?? '',
      address: _old?.address ?? '',
      tags: _old?.tags ?? '',
    );
    _run((t) => MapPoints.instance.save(point, t), 'Đã lưu. Khách sẽ thấy trong vòng 6 giờ.');
  }

  Future<void> _delete() async {
    final old = _old!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Bỏ "${old.name}" khỏi bản đồ?'),
        content: Text(MapPoints.isBuiltIn(old.id)
            ? 'Điểm này sẽ ẩn với khách. Bạn có thể cho hiện lại sau.'
            : 'Điểm này sẽ bị xoá hẳn.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Giữ lại')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Bỏ khỏi bản đồ'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      await _run((t) => MapPoints.instance.remove(old, t), 'Đã bỏ khỏi bản đồ.');
    }
  }

  @override
  Widget build(BuildContext context) => UnsavedGuard(
        fields: Listenable.merge(_fields),
        changed: () => !_busy && _filled != _before,
        child: _page(context),
      );

  Widget _page(BuildContext context) {
    // Chỉ những cơ sở chưa ghim, để một cơ sở không có hai vị trí.
    final places = allPlaces
        .where((p) => p.category == _category && (p.id == _old?.placeId || pointOf(p.id) == null))
        .toList();
    final p = _position;
    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context, to: '/admin/places'),
        title: Text(widget.positionOnly ? 'Vị trí trên bản đồ' : _old == null ? 'Thêm điểm' : 'Sửa điểm'),
        actions: [
          // Cơ sở chỉ có trên bản đồ thì cái ghim chính là cơ sở, bỏ ở trang sửa cơ sở.
          if (_old != null && !(widget.positionOnly && _old.placeId == null))
            IconButton(
              tooltip: 'Bỏ khỏi bản đồ',
              onPressed: _busy ? null : _delete,
              icon: const Icon(LucideIcons.trash2, size: 20, color: AppColors.red),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (widget.positionOnly)
              Text((_old == null ? widget.place : placeOf(_old))?.name ?? _name.text,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))
            else ...[
              _label('Loại địa điểm'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in mapLayers.entries)
                    // Firebase còn quy tắc cũ thì chưa lưu được hai loại mới.
                    if (Account.instance.kindsReady != false || !utilityCategories.contains(e.key) || e.key == _category)
                      ChoicePill(
                      label: e.value.label,
                      selected: e.key == _category,
                      onTap: () => setState(() {
                        if (_category != e.key) _placeId = null;
                        _category = e.key;
                      }),
                    ),
                ],
              ),
              if (places.isNotEmpty) ...[
                _label('Cơ sở đã có trong app (nếu đúng)'),
                DropdownButtonFormField<String?>(
                  key: ValueKey(_category),
                  value: places.any((p) => p.id == _placeId) ? _placeId : null,
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(child: Text('Không, đây là nơi khác')),
                    for (final p in places)
                      DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: _pickPlace,
                ),
              ],
              _label('Tên'),
              TextField(
                controller: _name,
                maxLength: 60,
                decoration: const InputDecoration(hintText: 'VD: ATM Agribank'),
              ),
            ],
            _label('Vị trí', top: 4),
            OutlinedButton.icon(
              onPressed: _locating ? null : _useMyPosition,
              icon: _locating
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(LucideIcons.locateFixed, size: 18),
              label: const Text('Tôi đang đứng ở đây'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _where,
              onChanged: _readWhere,
              decoration: const InputDecoration(hintText: 'Hoặc dán toạ độ, VD: 15.3754, 109.1196'),
            ),
            const SizedBox(height: 8),
            Text(
              p == null
                  ? 'Lấy toạ độ: mở Google Maps, nhấn giữ vào đúng chỗ, rồi sao chép dãy số hiện ra.'
                  : MapConfig.contains(p)
                      ? 'Đã có vị trí trên ${MapConfig.onSmallIsland(p) ? 'Đảo Bé' : 'Đảo Lớn'}. ${_whereNote ?? ''}'
                      : 'Vị trí này nằm ngoài đảo Lý Sơn.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: p == null
                    ? AppColors.muted
                    : MapConfig.contains(p)
                        ? AppColors.greenDark
                        : AppColors.red,
              ),
            ),
            if (!widget.positionOnly) ...[
              _label('Số điện thoại (không bắt buộc)'),
              TextField(controller: _phone, keyboardType: TextInputType.phone, maxLength: 20),
              _label('Giờ mở cửa (không bắt buộc)', top: 4),
              TextField(
                controller: _hours,
                maxLength: 20,
                decoration: const InputDecoration(hintText: '07:00 – 21:00 hoặc 24/24'),
              ),
              _label('Ghi chú cho khách (không bắt buộc)', top: 4),
              TextField(controller: _note, maxLines: 3, maxLength: 200),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: Text(_error!, style: const TextStyle(fontSize: 14, height: 1.4, color: AppColors.red)),
              ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _busy ? null : _save,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Lưu lên bản đồ'),
            ),
            if (_old != null)
              TextButton(
                onPressed: () {
                  MapFocus.pointId.value = _old.id;
                  Navigator.of(context).pop();
                  context.go('/map');
                },
                child: const Text('Xem trên bản đồ'),
              ),
          ],
        ),
      ),
    );
  }

  static Widget _label(String text, {double top = 18}) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      );
}
