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
import '../../booking/widgets/place_facts.dart' show dateText;
import '../../partner/widgets/place_photo_editor.dart';
import '../../reviews/screens/place_code_screen.dart';
import '../../sights/data/sight_photos.dart';
import '../../sights/data/sights.dart';
import '../widgets/admin_access.dart';

/// Quản trị gọi kiểm tra từng cơ sở, đánh dấu đã xác minh và đưa ảnh lên.
/// Điểm đến thì chỉ có phần ảnh.
class AdminPlacesScreen extends StatefulWidget {
  const AdminPlacesScreen({super.key});

  @override
  State<AdminPlacesScreen> createState() => _AdminPlacesScreenState();
}

class _AdminPlacesScreenState extends State<AdminPlacesScreen> {
  static const _sight = 'sight';
  String _category = 'stay';
  String? _busy, _error;

  @override
  void initState() {
    super.initState();
    Places.instance.refresh(force: true);
    Account.instance.refresh();
  }

  Future<void> _set(Place p, bool verified) async {
    if (verified && !await _sure(p)) return;
    setState(() {
      _busy = p.id;
      _error = null;
    });
    try {
      await Places.instance.setVerified(p.id, verified, await Account.instance.idToken());
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = '${p.name}: ${e.messageVi}');
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<bool> _sure(Place p) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Bạn đã kiểm tra chưa?'),
          content: Text('Chỉ đánh dấu khi bạn đã gọi hoặc đến ${p.name}, và hỏi đúng ba điều này:\n\n'
              '· Tên: ${p.name}\n'
              '· Số điện thoại: ${p.hasPhone ? p.phone : 'chưa có'}\n'
              '${p.isUtility ? '· Giờ mở cửa: ${p.hasHours ? p.hours : 'chưa có'}' : '· Giá: ${p.hasPrice ? p.priceRange : 'chưa có'}'}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Chưa')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Đã kiểm tra')),
          ],
        ),
      ) ==
      true;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(leading: homeLeading(context, to: '/admin'), title: const Text('Xác minh và ảnh')),
        body: ListenableBuilder(
          listenable: Listenable.merge([Places.instance, Account.instance]),
          builder: (context, _) => switch (Account.instance.role) {
            AccountRole.owner || AccountRole.helper => _list(),
            _ => const AdminOnly(),
          },
        ),
      );

  Widget _list() {
    final places = allPlaces.where((p) => p.category == _category).toList()..sort((a, b) => a.name.compareTo(b.name));
    // Điểm chưa có ảnh xếp trước.
    final bare = sights.where((s) => !showsPhoto(s)).toList();
    final spots = _category == _sight ? [...bare, ...sights.where(showsPhoto)] : const <Sight>[];
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            Account.instance.cardsReady == false
                ? 'Firebase còn dùng quy tắc cũ nên chưa lưu được ở đây. Chủ app vào trang Quản trị và làm theo thẻ "Cần cập nhật quy tắc bảo mật".'
                : _category == _sight
                    ? bare.isEmpty
                        ? 'Điểm nào cũng đã có ảnh. Bạn có thể thêm ảnh mới hơn.\n${PlacePhotoEditor.sightNote}'
                        : 'Còn ${bare.length} điểm chưa có ảnh, xếp ở trên. Thêm xong, khách thấy ảnh trong vòng 30 phút.\n${PlacePhotoEditor.sightNote}'
                    : 'Gọi hỏi tên, số điện thoại, ${utilityCategories.contains(_category) ? 'giờ mở cửa' : 'giá'}. Đúng thì đánh dấu, khách sẽ thấy chữ "Đã xác minh".',
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in placeCategories)
                ChoicePill(
                  label: ServiceKind.of(c)!.label,
                  selected: c == _category,
                  onTap: () => setState(() => _category = c),
                ),
              ChoicePill(
                label: 'Điểm đến',
                selected: _category == _sight,
                onTap: () => setState(() => _category = _sight),
              ),
            ],
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 12),
            Text(error, style: const TextStyle(fontSize: 14, color: AppColors.red)),
          ],
          const SizedBox(height: 14),
          for (final p in places) _card(p),
          for (final s in spots) _spot(s),
        ],
      ),
    );
  }

  Widget _spot(Sight s) => Container(
        key: ValueKey(s.id),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: AppCard.box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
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

  Widget _card(Place p) {
    final at = p.verifiedAt;
    const text = TextStyle(fontSize: 14, height: 1.5);
    return Container(
      key: ValueKey(p.id),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: AppCard.box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
              p.isUtility
                  ? (p.hasHours ? p.hours : 'Chưa có giờ mở cửa')
                  : p.hasPrice
                      ? p.priceRange
                      : 'Chưa có giá',
              style: text),
          Text(at == null ? 'Chưa xác minh' : 'Đã xác minh ngày ${dateText(at)}',
              style: text.copyWith(color: at == null ? AppColors.muted : AppColors.teal, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          if (p.hasPhone)
            OutlinedButton.icon(
              onPressed: () => callPhone(context, p.phone),
              icon: const Icon(LucideIcons.phone, size: 18),
              label: Text('Gọi ${p.phone}'),
            )
          else
            const Text('Chưa có số điện thoại', style: text),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _busy != null || Account.instance.cardsReady == false ? null : () => _set(p, true),
            child: Text(_busy == p.id ? 'Đang lưu' : at == null ? 'Đánh dấu đã xác minh' : 'Vừa kiểm tra lại hôm nay'),
          ),
          if (at != null)
            TextButton(onPressed: _busy != null ? null : () => _set(p, false), child: const Text('Bỏ dấu xác minh')),
          const Divider(height: 28),
          if (Account.instance.reviewsReady != false && !p.isUtility) ...[
            OutlinedButton.icon(
              onPressed: () => PlaceCodeScreen.open(context, p),
              icon: const Icon(LucideIcons.qrCode, size: 18),
              label: const Text('Mã để khách đánh giá'),
            ),
            const SizedBox(height: 10),
          ],
          PlacePhotoEditor(id: p.id, name: p.name),
        ],
      ),
    );
  }
}
