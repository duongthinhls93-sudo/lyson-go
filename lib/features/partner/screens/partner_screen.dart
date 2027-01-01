import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/close_page.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../auth/widgets/login_form.dart';
import '../../auth/widgets/verify_email.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../booking/widgets/availability_badge.dart';
import '../../reviews/screens/place_code_screen.dart';
import '../widgets/place_photo_editor.dart';
import '../data/partner_access.dart';
import 'partner_edit_screen.dart';

const _muted = TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted);
const _title = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);

/// Dành cho chủ nhà nghỉ, quán ăn, tour, cho thuê xe, tiệm thuốc tây, cây xăng: đăng nhập, nhận cơ sở, cập nhật.
class PartnerScreen extends StatefulWidget {
  const PartnerScreen({super.key});

  @override
  State<PartnerScreen> createState() => _PartnerScreenState();
}

class _PartnerScreenState extends State<PartnerScreen> {
  final _account = Account.instance, _access = PartnerAccess.instance;
  bool _busy = false;
  String? _note;

  @override
  void initState() {
    super.initState();
    _access.start();
    _refresh();
  }

  Future<void> _refresh() async {
    await Future.wait([_account.refresh(), Places.instance.refresh(force: true)]);
    await _access.refresh();
  }

  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _note = null;
    });
    String? note;
    try {
      note = await action();
    } on FirebaseRestException catch (e) {
      note = e.messageVi;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _note = note;
      });
    }
  }

  Future<void> _setStatus(Place p, Availability status) => _run(() async {
        final info = {
          ...infoOf(p),
          'status': status.name,
          'status_at': DateTime.now().toUtc().toIso8601String(),
        };
        await Places.instance.saveInfo(p.id, info, await _account.idToken());
        return null;
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/account')),
          title: const Text('Dành cho cơ sở dịch vụ'),
        ),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([_account, _access, Places.instance]),
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                ..._content(),
                if (_note case final note?) ...[
                  const SizedBox(height: 12),
                  Text(note, style: const TextStyle(fontSize: 14, color: AppColors.red)),
                ],
                if (_account.isSignedIn) ...[
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => context.push('/profile'),
                    child: Text('Đang dùng ${_account.email}. Đổi tài khoản', textAlign: TextAlign.center),
                  ),
                ],
              ],
            ),
          ),
        ),
      );

  List<Widget> _content() {
    if (!_account.isSignedIn) return _signIn();
    if (_account.partnersReady == false) {
      return const [
        Text('Phần này chưa mở', style: _title),
        SizedBox(height: 8),
        Text('Chủ app đang chuẩn bị. Bạn quay lại sau nhé.', style: _muted),
      ];
    }
    if (!_account.isVerified) return [VerifyEmail(refresh: _refresh)];
    final mine = [for (final id in _access.placeIds) placeById(id)].nonNulls.toList();
    if (mine.isEmpty && !_access.loaded) {
      return [
        const Text('Đang tải cơ sở của bạn', style: _title),
        const SizedBox(height: 8),
        const Text('Lâu quá thì kiểm tra mạng rồi bấm Thử lại.', style: _muted),
        const SizedBox(height: 16),
        OutlinedButton(onPressed: _refresh, child: const Text('Thử lại')),
      ];
    }
    return [
      for (final p in mine) ...[_placeCard(p), const SizedBox(height: 16)],
      if (_access.request case final r?)
        ..._waiting(r)
      else if (!featureOn(AppFeature.signup))
        const Text('Hiện chưa nhận thêm cơ sở mới. Bạn quay lại sau nhé.', style: _muted)
      else if (mine.isEmpty) ...[
        const PartnerRequestForm(),
        ..._fee(),
      ]
      else
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (form) => Scaffold(
                appBar: AppBar(title: const Text('Nhận thêm cơ sở')),
                body: SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [PartnerRequestForm(onSent: () => closePage(form))],
                  ),
                ),
              ),
            ),
          ),
          child: const Text('Nhận thêm cơ sở khác'),
        ),
    ];
  }

  /// Phí do chủ app ghi trong trang quản trị. Chưa ghi thì không nói gì.
  static List<Widget> _fee() => [
        if (AppSettings.instance.get('partner_fee') case final fee when fee.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(fee, style: _muted),
        ],
      ];

  List<Widget> _signIn() => [
        const Text('Tự cập nhật cơ sở của bạn', style: _title),
        const SizedBox(height: 8),
        const Text(
          'Nhà nghỉ, quán ăn, tour, cho thuê xe, nhà thuốc, trạm xăng: tự sửa giá, số điện thoại, giờ mở cửa, báo còn chỗ hay tạm nghỉ. Khách thấy ngay trong app.',
          style: _muted,
        ),
        const SizedBox(height: 8),
        const Text('Đăng nhập, rồi gửi yêu cầu nhận cơ sở. Chủ app duyệt xong là dùng được.', style: _muted),
        ..._fee(),
        const SizedBox(height: 20),
        const LoginForm(back: '/partner'),
      ];

  List<Widget> _waiting(PartnerRequest r) => [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.amberBg, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Đang chờ duyệt',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.amber)),
              const SizedBox(height: 6),
              Text('${r.name}. Chủ app sẽ gọi số ${r.phone} để xác nhận.',
                  style: const TextStyle(fontSize: 14, height: 1.5)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                          await _refresh();
                          return _access.request == null ? null : 'Vẫn đang chờ duyệt.';
                        }),
                child: const Text('Kiểm tra lại'),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                          await _access.cancel();
                          return null;
                        }),
                child: const Text('Huỷ yêu cầu'),
              ),
            ],
          ),
        ),
      ];

  Widget _placeCard(Place p) {
    final now = p.availability;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppCard.box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(p.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          const Text('Báo cho khách', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in availabilitiesOf(p.category))
                ChoicePill(
                  label: availabilityText(a, p.category),
                  selected: a == now,
                  onTap: () {
                    if (!_busy) _setStatus(p, a);
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            switch (now) {
              null => 'Hôm nay chưa báo. Khách chưa thấy gì.',
              Availability.closed => 'Khách thấy "Đang tạm nghỉ" cho tới khi bạn đổi lại.',
              _ => 'Khách đang thấy. Sang ngày mai thì cần báo lại.',
            },
            style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
          ),
          const Divider(height: 28),
          PlacePhotoEditor(id: p.id, name: p.name),
          const Divider(height: 28),
          if (!p.isUtility) _line(LucideIcons.banknote, p.hasPrice ? p.priceRange : 'Chưa có thông tin giá'),
          _line(LucideIcons.phone, p.hasPhone ? p.phone : 'Chưa có số điện thoại'),
          _line(LucideIcons.clock, p.hasHours ? p.hours : 'Chưa có giờ mở cửa'),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () =>
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PartnerEditScreen(place: p))),
            child: const Text('Sửa thông tin'),
          ),
          if (_account.reviewsReady != false && !p.isUtility) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => PlaceCodeScreen.open(context, p),
              icon: const Icon(LucideIcons.qrCode, size: 18),
              label: const Text('Mã để khách đánh giá'),
            ),
          ],
          const SizedBox(height: 4),
          TextButton(onPressed: () => context.push('/place/${p.id}'), child: const Text('Xem như khách thấy')),
        ],
      ),
    );
  }

  Widget _line(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.muted),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.3))),
          ],
        ),
      );
}

/// Chọn cơ sở có sẵn hoặc khai cơ sở mới, rồi gửi cho chủ app duyệt.
class PartnerRequestForm extends StatefulWidget {
  final VoidCallback? onSent;
  const PartnerRequestForm({super.key, this.onSent});

  @override
  State<PartnerRequestForm> createState() => _PartnerRequestFormState();
}

class _PartnerRequestFormState extends State<PartnerRequestForm> {
  static const _kinds = {
    'stay': 'Chỗ ở', 'eat': 'Ăn uống', 'tour': 'Tour', 'bike': 'Thuê xe', //
    'pharmacy': 'Nhà thuốc', 'fuel': 'Trạm xăng',
  };

  final _name = TextEditingController(), _phone = TextEditingController();
  String _category = 'stay', _area = placeAreas.first;

  /// Null: chưa chọn. Rỗng: cơ sở mới.
  String? _placeId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final phone = formatPhone(_phone.text);
    final old = _placeId == null || _placeId!.isEmpty ? null : placeById(_placeId!);
    final name = old?.name ?? _name.text.trim();
    if (_placeId == null) return setState(() => _error = 'Chọn cơ sở của bạn.');
    if (name.isEmpty) return setState(() => _error = 'Nhập tên cơ sở.');
    if (phone == null) return setState(() => _error = phoneProblem(_phone.text));
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await PartnerAccess.instance.send(
        placeId: old?.id ?? '',
        name: name.length > 60 ? name.substring(0, 60) : name,
        category: _category,
        area: old?.area ?? _area,
        phone: phone,
      );
      if (mounted) widget.onSent?.call();
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mine = PartnerAccess.instance.placeIds;
    final places = [
      for (final p in allPlaces)
        if (p.category == _category && !mine.contains(p.id)) p,
    ];
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Nhận cơ sở của bạn', style: _title),
        const SizedBox(height: 16),
        const Text('Loại dịch vụ', style: label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in _kinds.entries)
              // Firebase còn quy tắc cũ thì chưa nhận hai loại mới, nên chưa cho chọn.
              if (Account.instance.kindsReady != false || !utilityCategories.contains(e.key)) ChoicePill(
                label: e.value,
                selected: e.key == _category,
                onTap: () => setState(() {
                  _category = e.key;
                  _placeId = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Cơ sở nào', style: label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in places)
              ChoicePill(label: p.name, selected: p.id == _placeId, onTap: () => setState(() => _placeId = p.id)),
            ChoicePill(label: 'Chưa có ở đây', selected: _placeId == '', onTap: () => setState(() => _placeId = '')),
          ],
        ),
        // Cây xăng trên bản đồ không có tên riêng, nên ghi rõ là cây nào.
        for (final p in places)
          if (p.isUtility && p.description.isNotEmpty && (p.id == _placeId || places.length == 1))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('${p.name}: ${p.description.split('. ').first}.'.replaceAll('..', '.'),
                  style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
            ),
        if (_placeId == '') ...[
          const SizedBox(height: 16),
          // Tách riêng để trình đọc màn hình không đọc gộp cả trang vào ô này.
          Semantics(
            container: true,
            child: TextField(
              controller: _name,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Tên cơ sở'),
            ),
          ),
          const Text('Khu vực', style: label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in placeAreas)
                ChoicePill(label: a, selected: a == _area, onTap: () => setState(() => _area = a)),
            ],
          ),
        ],
        const SizedBox(height: 16),
        // Tách riêng để trình đọc màn hình không đọc gộp cả trang vào ô này.
        Semantics(
          container: true,
          child: TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Số điện thoại cơ sở'),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _placeId == ''
              ? 'Chủ app gọi số này để xác nhận. Duyệt xong, khách cũng thấy số này.'
              : 'Chủ app gọi số này để xác nhận. Khách không thấy.',
          style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 12),
          Text(error, style: const TextStyle(fontSize: 14, color: AppColors.red)),
        ],
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _busy ? null : _send, child: Text(_busy ? 'Đang gửi' : 'Gửi yêu cầu')),
      ],
    );
  }
}
