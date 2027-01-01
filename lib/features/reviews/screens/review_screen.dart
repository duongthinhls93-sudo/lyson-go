import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart' show Position;
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/language.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/close_page.dart';
import '../../../core/widgets/home_leading.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../auth/widgets/login_form.dart';
import '../../auth/widgets/verify_email.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../partner/data/partner_access.dart';
import '../../passport/data/passport.dart' show formatMeters, metersBetween;
import '../data/reviews.dart';
import '../data/visits.dart';
import '../widgets/place_reviews.dart' show visitText;

const _title = TextStyle(fontSize: 20, height: 1.3, fontWeight: FontWeight.w700);
const _body = TextStyle(fontSize: 15, height: 1.5, color: AppColors.textSecondary);
const _small = TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted);

/// Viết đánh giá: xác nhận đã đến, đăng nhập, rồi mới viết.
class ReviewScreen extends StatefulWidget {
  static const draftPrefix = 'review_draft_';

  final String placeId;

  /// Mã trong QR vừa quét. Rỗng khi mở từ trang của cơ sở.
  final String code;

  /// Chỉ thay khi kiểm thử.
  final Future<Position?> Function() locate;
  const ReviewScreen({super.key, required this.placeId, this.code = '', this.locate = LocationService.getPosition});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _account = Account.instance, _visits = Visits.instance, _reviews = Reviews.instance;
  final _text = TextEditingController(), _name = TextEditingController();
  int _stars = 0;
  bool _busy = false, _sent = false, _filled = false;

  /// Đang hỏi xem tài khoản đã có lần đến nào ở đây chưa.
  bool _looking = false;
  String? _error;
  (String?, bool)? _who;

  String get _id => widget.placeId;
  String get _draftKey => '${ReviewScreen.draftPrefix}$_id';

  @override
  void initState() {
    super.initState();
    if (widget.code.isNotEmpty) _visits.add(_id, VisitHow.code, code: widget.code);
    _readDraft();
    _fill();
    _reviews.addListener(_fill);
    _account.addListener(_onAccount);
    _onAccount();
    _reviews.refresh();
  }

  @override
  void dispose() {
    _account.removeListener(_onAccount);
    _reviews.removeListener(_fill);
    _keepDraft();
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  void _readDraft() {
    try {
      final j = jsonDecode(StorageService.getString(_draftKey) ?? '') as Map<String, dynamic>;
      _stars = j['stars'] as int;
      _text.text = j['text'] as String;
      _name.text = j['name'] as String;
      _filled = true;
    } catch (_) {
      // Chưa viết dở lần nào.
    }
  }

  /// Đã viết từ trước thì đưa bài cũ vào để sửa, trừ khi khách vừa bắt đầu gõ.
  void _fill() {
    final old = _reviews.mineAt(_id);
    if (_filled || old == null || _stars != 0 || _text.text.isNotEmpty) return;
    _filled = true;
    _stars = old.stars;
    _text.text = old.text;
    _name.text = old.name;
  }

  /// Rời trang giữa chừng thì lần sau mở lại vẫn còn chữ đã gõ.
  void _keepDraft() {
    final old = _reviews.mineAt(_id);
    if (_sent || (_stars == (old?.stars ?? 0) && _text.text.trim() == (old?.text ?? ''))) {
      StorageService.remove(_draftKey);
    } else {
      StorageService.setString(_draftKey, jsonEncode({'stars': _stars, 'text': _text.text, 'name': _name.text}));
    }
  }

  /// Vừa đăng nhập hoặc vừa xác minh xong: tìm lần đến trong tài khoản, và thử luôn mã vừa quét,
  /// để mã sai thì khách biết trước khi viết.
  Future<void> _onAccount() async {
    final now = (_account.uid, _account.isVerified);
    if (now == _who) return;
    _who = now;
    _fill();
    if (_name.text.isEmpty) {
      final name = _account.name.trim();
      _name.text = name.length > Review.maxName ? name.substring(0, Review.maxName) : name;
    }
    if (_account.uid == null || !_account.isVerified) return;
    if (mounted) setState(() => _looking = true);
    String? error;
    try {
      await _visits.confirm(_id);
    } on FirebaseRestException catch (e) {
      // Mất mạng hay chưa đến thì không sao, lúc gửi sẽ hỏi lại.
      if (e.code == 'WRONG_CODE') error = e.messageVi;
    }
    if (!mounted) return;
    setState(() {
      _looking = false;
      _error = error ?? _error;
    });
  }

  Future<void> _checkIn(Place place, LatLng target) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error = '${LocationService.problem} ${say('Bạn cũng có thể quét mã ở quầy.', 'You can also scan the code at the desk.')}';
    try {
      final here = await widget.locate();
      if (here != null) {
        final away = metersBetween(LatLng(here.latitude, here.longitude), target);
        if (isAtPlace(away, here.accuracy)) {
          _visits.add(_id, VisitHow.gps);
          error = null;
        } else {
          error = say('Bạn còn cách ${place.shownName} khoảng ${formatMeters(away)}. Đến gần hơn rồi thử lại.',
              'You are about ${formatMeters(away)} from ${place.shownName}. Get closer and try again.');
        }
      }
    } catch (_) {
      // Giữ câu báo chung ở trên.
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _send() async {
    final problem = _stars == 0
        ? say('Chọn số sao trước.', 'Choose the stars first.')
        : _name.text.trim().isEmpty
            ? say('Nhập tên để hiện cùng đánh giá.', 'Enter a name to show with your review.')
            : hasLink(_text.text) || hasLink(_name.text)
                ? say('Bỏ đường dẫn trang web ra rồi đăng lại.', 'Remove the web link, then post again.')
                : null;
    if (problem != null) return setState(() => _error = problem);
    await _run(
      () => _reviews.save(_id, stars: _stars, text: _text.text, name: _name.text),
      say('Đã đăng đánh giá. Cảm ơn bạn.', 'Your review is posted. Thank you.'),
    );
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(say('Xoá đánh giá của bạn?', 'Delete your review?')),
        content: Text(say('Khách khác sẽ không còn thấy. Bạn viết lại được bất cứ lúc nào.',
            'Other guests will no longer see it. You can write a new one at any time.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(say('Giữ lại', 'Keep it'))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(say('Xoá', 'Delete')),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _run(() => _reviews.deleteMine(_id), say('Đã xoá đánh giá.', 'Your review is deleted.'));
  }

  /// Làm xong thì về trang của cơ sở.
  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      _sent = true;
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(done), backgroundColor: AppColors.green));
      if (!closePage(context, home: '/place/$_id')) setState(() => _busy = false);
    } on FirebaseRestException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.messageVi;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Places.instance, _reviews, _visits, _account, PartnerAccess.instance]),
        builder: (context, _) {
          final place = placeById(_id);
          if (place == null) {
            return NotFoundView(message: say('Cơ sở này không còn nữa', 'This place is no longer listed'));
          }
          return Scaffold(
            appBar: AppBar(
              leading: homeLeading(context, to: '/place/$_id'),
              title: Text(_reviews.mineAt(_id) == null
                  ? say('Viết đánh giá', 'Write a review')
                  : say('Sửa đánh giá', 'Edit your review')),
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  ..._stage(place),
                  if (_error case final error?)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(error, style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.red)),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );

  List<Widget> _stage(Place place) {
    if (!_reviews.ready && _account.reviewsReady != true) {
      return [
        Text(say('Phần đánh giá sắp mở', 'Reviews are opening soon'), style: _title),
        const SizedBox(height: 8),
        Text(say('Lần bạn đến đã được giữ trên máy này. Quay lại sau để viết nhé.',
            'Your visit is saved on this phone. Please come back later to write.'), style: _body),
      ];
    }
    if (PartnerAccess.instance.placeIds.contains(_id)) {
      return [
        Text(place.shownName, style: _title),
        const SizedBox(height: 8),
        Text(say('Bạn đang quản lý cơ sở này, nên không viết đánh giá ở đây.',
            'You manage this place, so you cannot review it.'), style: _body),
      ];
    }
    final visit = _visits.of(_id);
    if (visit == null) {
      if (_looking) {
        return [
          const SizedBox(height: 40),
          Center(child: Text(say('Đang tìm lần bạn đến đây…', 'Looking for your visit…'), style: _body)),
        ];
      }
      return _askVisit(place);
    }
    if (!_account.isSignedIn) return _signIn(visit);
    if (!_account.isVerified) return const [VerifyEmail()];
    return _write(place, visit);
  }

  List<Widget> _askVisit(Place place) {
    final point = pointOf(_id);
    return [
      Text(say('Bạn đã đến ${place.shownName}?', 'Have you been to ${place.shownName}?'), style: _title),
      const SizedBox(height: 8),
      Text(say('Chỉ khách đã đến mới viết được đánh giá, để ai đọc cũng tin được.',
          'Only guests who have been here can write a review, so everyone can trust it.'), style: _body),
      const SizedBox(height: 18),
      if (point != null) ...[
        _Way(
          icon: LucideIcons.mapPinCheck,
          title: say('Tôi đang ở đây', 'I am here now'),
          text: say('App so vị trí của bạn với cơ sở. Vị trí không lưu lại và không gửi đi.',
              'The app compares your location with the place. Your location is not saved or sent.'),
          button: ElevatedButton(
            onPressed: _busy ? null : () => _checkIn(place, point.position),
            child: Text(_busy ? say('Đang tìm vị trí', 'Finding your location') : say('Xác nhận bằng vị trí', 'Confirm by location')),
          ),
        ),
        const SizedBox(height: 14),
      ],
      _Way(
        icon: LucideIcons.qrCode,
        title: say('Cơ sở có mã đánh giá', 'The place has a review code'),
        text: say('Hỏi chủ cơ sở mã QR đánh giá của Lý Sơn Go. Họ cũng gửi được qua Zalo.',
            'Ask the owner for their Lý Sơn Go review QR code. They can also send it to you by Zalo.'),
        // Thay trang này bằng trang quét: quét xong thì quay lại đúng một trang viết.
        button: OutlinedButton(
          onPressed: () => context.pushReplacement('/scan'),
          child: Text(say('Quét mã', 'Scan the code')),
        ),
      ),
      if (point == null) ...[
        const SizedBox(height: 12),
        Text(say('Cơ sở này chưa có vị trí trên bản đồ, nên chỉ dùng được cách quét mã.',
            'This place has no map location yet, so only the code works.'), style: _small),
      ],
    ];
  }

  List<Widget> _signIn(Visit visit) => [
        _Confirmed(visit.how),
        const SizedBox(height: 18),
        Text(say('Đăng nhập để viết', 'Sign in to write'), style: _title),
        const SizedBox(height: 8),
        Text(say('Mỗi người một đánh giá cho mỗi cơ sở. Email của bạn không hiện ra.',
            'One review per person for each place. Your email is never shown.'), style: _body),
        const SizedBox(height: 18),
        LoginForm(back: '/review/$_id'),
      ];

  List<Widget> _write(Place place, Visit visit) {
    final old = _reviews.mineAt(_id);
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    return [
      _Confirmed(visit.how),
      const SizedBox(height: 18),
      Text(place.shownName, style: _title),
      const SizedBox(height: 10),
      StarPicker(value: _stars, onChanged: _busy ? null : (n) => setState(() => _stars = n)),
      const SizedBox(height: 18),
      Text(say('Bạn thấy thế nào?', 'How was it?'), style: label),
      const SizedBox(height: 8),
      Semantics(
        container: true,
        child: TextField(
          controller: _text,
          maxLength: Review.maxText,
          minLines: 4,
          maxLines: 10,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: say('Điều gì tốt, điều gì chưa tốt. Để trống cũng được.', 'What was good, what was not. You can leave this empty.'),
            hintMaxLines: 3,
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(say('Tên hiện cùng đánh giá', 'Name shown with the review'), style: label),
      const SizedBox(height: 8),
      Semantics(
        container: true,
        child: TextField(
          controller: _name,
          maxLength: Review.maxName,
          textCapitalization: TextCapitalization.words,
        ),
      ),
      Text(say('Ai mở app cũng đọc được tên và đánh giá. Email và vị trí của bạn không hiện.',
          'Anyone using the app can read the name and the review. Your email and location are not shown.'), style: _small),
      const SizedBox(height: 18),
      ElevatedButton(
        onPressed: _busy ? null : _send,
        child: Text(_busy
            ? say('Đang gửi', 'Sending')
            : old == null
                ? say('Đăng đánh giá', 'Post review')
                : say('Lưu thay đổi', 'Save changes')),
      ),
      if (old != null)
        TextButton(
          onPressed: _busy ? null : _delete,
          style: TextButton.styleFrom(foregroundColor: AppColors.red),
          child: Text(say('Xoá đánh giá', 'Delete review')),
        ),
    ];
  }
}

/// Một cách để xác nhận đã đến.
class _Way extends StatelessWidget {
  final IconData icon;
  final String title, text;
  final Widget button;
  const _Way({required this.icon, required this.title, required this.text, required this.button});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: AppCard.box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 22, color: AppColors.teal),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
              ],
            ),
            const SizedBox(height: 6),
            Text(text, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted)),
            const SizedBox(height: 14),
            button,
          ],
        ),
      );
}

class _Confirmed extends StatelessWidget {
  final VisitHow how;
  const _Confirmed(this.how);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            const Icon(LucideIcons.badgeCheck, size: 19, color: AppColors.teal),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                say('Đã xác nhận: ${visitText(how).toLowerCase()}', 'Confirmed: ${visitText(how).toLowerCase()}'),
                style: const TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w600, color: AppColors.tealDark),
              ),
            ),
          ],
        ),
      );
}

/// Chọn số sao. Mỗi sao là một nút đủ lớn cho ngón tay, kèm lời giải thích để không chọn nhầm.
class StarPicker extends StatelessWidget {
  final int value;
  final ValueChanged<int>? onChanged;
  const StarPicker({super.key, required this.value, required this.onChanged});

  static List<String> get _words => say('Rất tệ|Chưa ổn|Tạm được|Tốt|Rất tốt', 'Very bad|Not good|Okay|Good|Very good').split('|');

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 1; i <= 5; i++)
                Semantics(
                  selected: i == value,
                  // Không dùng tooltip: hộp chữ của nó che mất lời bên dưới.
                  child: IconButton(
                    onPressed: onChanged == null ? null : () => onChanged!(i),
                    constraints: const BoxConstraints(minWidth: 50, minHeight: 50),
                    padding: EdgeInsets.zero,
                    icon: Icon(i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 38, color: AppColors.star, semanticLabel: say('$i sao, ${_words[i - 1].toLowerCase()}', '$i ${i == 1 ? 'star' : 'stars'}, ${_words[i - 1].toLowerCase()}')),
                  ),
                ),
            ],
          ),
          Text(value == 0 ? say('Bấm để chọn số sao', 'Tap to choose the stars') : _words[value - 1],
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: value == 0 ? AppColors.muted : AppColors.text)),
        ],
      );
}
