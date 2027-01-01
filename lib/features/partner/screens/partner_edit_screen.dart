import 'package:flutter/material.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/close_page.dart';
import '../../../core/widgets/unsaved_guard.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../data/partner_access.dart';
import '../widgets/place_info_fields.dart';

/// Cơ sở sửa giá, số điện thoại, giờ, giới thiệu. Tên và loại do chủ app giữ.
class PartnerEditScreen extends StatefulWidget {
  final Place place;
  const PartnerEditScreen({super.key, required this.place});

  @override
  State<PartnerEditScreen> createState() => _PartnerEditScreenState();
}

class _PartnerEditScreenState extends State<PartnerEditScreen> {
  late final _input = PlaceInfoInput(widget.place);
  late final _before = _typed;
  bool _busy = false;
  String? _error;

  String get _typed => '${_input.read(widget.place.category)}';

  @override
  void initState() {
    super.initState();
    _before;
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final category = widget.place.category;
    if (_input.problem(category) case final wrong?) return setState(() => _error = wrong);
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    // Tình trạng có thể vừa đổi ở trang trước, nên lấy bản mới nhất.
    final now = infoOf(placeById(widget.place.id) ?? widget.place);
    try {
      await Places.instance.saveInfo(
        widget.place.id,
        {...placeInfo(status: now['status'] as String, statusAt: now['status_at'] as String), ..._input.read(category)},
        await Account.instance.idToken(),
      );
      if (mounted) closePage(context);
      messenger.showSnackBar(
          const SnackBar(content: Text('Đã lưu. Khách mở app sẽ thấy.'), backgroundColor: AppColors.green));
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => UnsavedGuard(
        fields: _input.changes,
        changed: () => !_busy && _typed != _before,
        child: _page(),
      );

  Widget _page() => Scaffold(
        appBar: AppBar(title: const Text('Sửa thông tin')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(widget.place.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              PlaceInfoFields(_input, category: widget.place.category),
              if (_error case final error?) ...[
                const SizedBox(height: 12),
                Text(error, style: const TextStyle(fontSize: 14, color: AppColors.red)),
              ],
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _busy ? null : _save, child: Text(_busy ? 'Đang lưu' : 'Lưu')),
            ],
          ),
        ),
      );
}
