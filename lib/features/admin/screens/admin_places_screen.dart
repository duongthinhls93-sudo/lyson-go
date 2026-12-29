import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/vi_text.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/home_leading.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../map/data/map_points.dart';
import '../../partner/widgets/place_photo_editor.dart';
import '../../sights/data/sight_photos.dart';
import '../../sights/data/sights.dart';
import '../data/place_gaps.dart';
import '../widgets/admin_access.dart';
import 'admin_place_screen.dart';

/// Mọi cơ sở dịch vụ trong app, chạm vào là sửa được mọi thông tin.
/// Mục cuối là ảnh của các điểm đến.
class AdminPlacesScreen extends StatefulWidget {
  /// Loại mở sẵn: một trong [placeCategories], hoặc [sightTab]. Null là tất cả.
  final String? category;
  const AdminPlacesScreen({super.key, this.category});

  static const sightTab = 'sight';

  @override
  State<AdminPlacesScreen> createState() => _AdminPlacesScreenState();
}

class _AdminPlacesScreenState extends State<AdminPlacesScreen> {
  static const _sight = AdminPlacesScreen.sightTab;
  static const _title = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
  final _search = TextEditingController();
  late String? _category =
      [...placeCategories, _sight].contains(widget.category) ? widget.category : null;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Places.instance.refresh(force: true);
    MapPoints.instance.refresh(force: true);
    Account.instance.refresh();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _restore(Place p) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Places.instance.restore(p.id, await Account.instance.idToken());
    } on FirebaseRestException catch (e) {
      if (mounted) _error = '${p.name}: ${e.messageVi}';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Places.instance, MapPoints.instance, Account.instance]),
        builder: (context, _) {
          final allowed = Account.instance.isAdmin;
          return Scaffold(
            appBar: AppBar(
              leading: homeLeading(context, to: '/admin'),
              title: Text(_category == _sight ? 'Ảnh điểm đến' : 'Cơ sở dịch vụ'),
            ),
            floatingActionButton: Account.instance.isOwner && _category != _sight
                ? FloatingActionButton.extended(
                    onPressed: () => AdminPlaceScreen.open(context, category: _category ?? 'stay'),
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                    icon: const Icon(LucideIcons.plus),
                    label: const Text('Thêm cơ sở'),
                  )
                : null,
            body: allowed ? _list() : const AdminOnly(),
          );
        },
      );

  Widget _list() {
    final photos = _category == _sight, words = foldVi(_search.text).trim();
    final all = allPlaces;
    int count(String c) => all.where((p) => p.category == c).length;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          if (!photos) ...[
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Tìm tên hoặc số điện thoại',
                prefixIcon: const Icon(LucideIcons.search, size: 20),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Xoá chữ đang tìm',
                        onPressed: () => setState(_search.clear),
                        icon: const Icon(LucideIcons.x, size: 18),
                      ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoicePill(
                label: 'Tất cả (${all.length})',
                selected: _category == null,
                onTap: () => setState(() => _category = null),
              ),
              for (final c in placeCategories)
                ChoicePill(
                  label: '${ServiceKind.of(c)!.label} (${count(c)})',
                  selected: c == _category,
                  onTap: () => setState(() => _category = c),
                ),
              ChoicePill(label: 'Ảnh điểm đến', selected: photos, onTap: () => setState(() => _category = _sight)),
            ],
          ),
          const SizedBox(height: 14),
          if (_error case final error?) ...[
            Text(error, style: const TextStyle(fontSize: 14, color: AppColors.red)),
            const SizedBox(height: 12),
          ],
          if (photos) ..._sights() else ..._places(all, words),
        ],
      ),
    );
  }

  bool _matches(Place p, String words) {
    final digits = words.replaceAll(RegExp(r'\D'), '');
    return words.isEmpty ||
        foldVi(p.name).contains(words) ||
        (digits.length >= 3 && p.phone.replaceAll(' ', '').contains(digits));
  }

  List<Widget> _places(List<Place> all, String words) {
    final groups = [
      for (final c in placeCategories)
        if (_category == null || _category == c)
          (c, all.where((p) => p.category == c && _matches(p, words)).toList()..sort((a, b) => a.name.compareTo(b.name))),
    ];
    final removed = [
      for (final p in Places.instance.removed)
        if ((_category == null || _category == p.category) && _matches(p, words)) p,
    ];
    if (groups.every((g) => g.$2.isEmpty) && removed.isEmpty) {
      return [
        Text(words.isEmpty ? 'Chưa có cơ sở nào thuộc loại này.' : 'Không có cơ sở nào khớp với "${_search.text.trim()}".',
            style: const TextStyle(fontSize: 15, height: 1.5)),
      ];
    }
    return [
      const Text('Chạm vào một cơ sở để sửa tên, giá, số điện thoại, giờ, ảnh, vị trí.',
          style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted)),
      for (final (c, list) in groups)
        if (list.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 18, 0, 10),
            child: Text('${ServiceKind.of(c)!.label} (${list.length})', style: _title),
          ),
          for (final p in list) _row(p),
        ],
      if (removed.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 18, 0, 4),
          child: Text('Đã bỏ khỏi app (${removed.length})', style: _title),
        ),
        for (final p in removed)
          Row(
            children: [
              Expanded(child: Text(p.name, style: const TextStyle(fontSize: 15, color: AppColors.muted))),
              TextButton(onPressed: _busy ? null : () => _restore(p), child: const Text('Đưa lại')),
            ],
          ),
      ],
    ];
  }

  Widget _row(Place p) {
    final kind = ServiceKind.of(p.category)!, gaps = gapsOf(p), wrong = wrongPhone(p);
    const small = TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted);
    const alert = TextStyle(fontSize: 13, height: 1.45, fontWeight: FontWeight.w600, color: AppColors.amber);
    return Padding(
      key: ValueKey(p.id),
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: () => AdminPlaceScreen.open(context, id: p.id),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: AppCard.box,
          child: Row(
            children: [
              IconTile(kind.icon, size: 42, color: kind.color, background: kind.background),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    Text(
                      [
                        p.area,
                        if (p.hasPhone && !wrong) p.phone,
                        if (!p.isUtility && p.hasPrice) p.priceRange,
                        if (p.isUtility && p.hasHours) p.hours,
                      ].join(' · '),
                      style: small,
                    ),
                    if (wrong) Text('Số điện thoại sai: ${p.phone}', style: alert),
                    if (gaps.isNotEmpty) Text('Thiếu ${gaps.join(', ')}', style: alert),
                    if (p.verifiedAt != null)
                      Text('Đã xác minh', style: small.copyWith(color: AppColors.teal, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.pencil, size: 18, color: AppColors.teal),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _sights() {
    // Điểm chưa có ảnh xếp trước.
    final bare = sights.where((s) => !showsPhoto(s)).toList();
    return [
      Text(
        Account.instance.cardsReady == false
            ? 'Firebase còn dùng quy tắc cũ nên chưa lưu được ở đây. Chủ app vào trang Quản trị và làm theo thẻ "Cần cập nhật quy tắc bảo mật".'
            : bare.isEmpty
                ? 'Điểm nào cũng đã có ảnh. Bạn có thể thêm ảnh mới hơn.\n${PlacePhotoEditor.sightNote}'
                : 'Còn ${bare.length} điểm chưa có ảnh, xếp ở trên. Thêm xong, khách thấy ảnh trong vòng 30 phút.\n${PlacePhotoEditor.sightNote}',
        style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
      ),
      const SizedBox(height: 14),
      for (final s in [...bare, ...sights.where(showsPhoto)]) _spot(s),
    ];
  }

  Widget _spot(Sight s) => Container(
        key: ValueKey(s.id),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: AppCard.box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.name, style: _title),
            const SizedBox(height: 4),
            Text(s.area, style: const TextStyle(fontSize: 14, height: 1.5)),
            if (s.hasPhoto && ownPhotoAt(s) == null)
              const Text('Đang dùng ảnh có sẵn trong app', style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted)),
            const SizedBox(height: 10),
            PlacePhotoEditor(id: s.id, name: s.name, note: ''),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => context.push('/sight/${s.id}'),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
                child: const Text('Mở trang của điểm này'),
              ),
            ),
          ],
        ),
      );
}
