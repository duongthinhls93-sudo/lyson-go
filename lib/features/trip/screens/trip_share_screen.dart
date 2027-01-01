import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_view.dart';
import '../../booking/data/ferry_service.dart';
import '../data/departure.dart' show vnNow;
import '../data/planner.dart' show pickedPlaces;
import '../data/trip_fit.dart';
import '../data/trip_plan.dart';
import '../data/trip_share.dart';
import '../widgets/trip_fit_card.dart' show problemText;
import 'trip_edit_screen.dart' show dayLabel;
import '../../../core/widgets/home_leading.dart';

const _body = TextStyle(fontSize: 15, height: 1.5);
const _small = TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted);

Future<void> copyText(BuildContext context, String text, String done) async {
  var ok = true;
  try {
    await Clipboard.setData(ClipboardData(text: text));
  } catch (_) {
    ok = false; // Trình duyệt không cho chép.
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(ok ? done : say('Trình duyệt không cho chép. Bạn thử lại sau.',
          'Your browser did not allow copying. Please try again later.'))));
}

/// Mã QR chứa lịch chuyến đi để cả nhóm có cùng một lịch.
/// Chuyến đi không thực hiện được thì không có mã, để cả nhóm khỏi làm theo.
class TripShareScreen extends StatefulWidget {
  /// Chỉ truyền vào khi kiểm thử.
  final FerrySchedule? schedule;
  final DateTime Function() now;
  const TripShareScreen({super.key, this.schedule, this.now = vnNow});

  @override
  State<TripShareScreen> createState() => _TripShareScreenState();
}

class _TripShareScreenState extends State<TripShareScreen> {
  late FerrySchedule? _schedule = widget.schedule;

  @override
  void initState() {
    super.initState();
    if (_schedule == null) {
      FerryService.load().then((s) {
        if (mounted) setState(() => _schedule = s);
      });
    }
  }

  Widget _notYet(BuildContext context, TripPlan plan, TripProblem problem) => ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          const Icon(LucideIcons.triangleAlert, size: 36, color: AppColors.redText),
          const SizedBox(height: 14),
          Text(say('Lịch này chưa gửi được', 'This plan cannot be sent yet'),
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(problemText(plan, problem), textAlign: TextAlign.center, style: _body),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => context.canPop() ? context.pop() : context.go('/trip'),
            child: Text(say('Sửa chuyến đi', 'Fix the trip')),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final plan = TripStore.instance.plan;
    final problem = plan == null ? null : tripProblem(plan, _schedule, widget.now());
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context), title: Text(say('Gửi lịch cho nhóm', 'Share the plan'))),
      body: plan == null
          ? Center(
              child: EmptyView(
                icon: LucideIcons.luggage,
                title: say('Bạn chưa lập chuyến đi nào', 'You have not planned a trip yet'),
                text: say('Lập chuyến đi trước, rồi quay lại đây để gửi cho cả nhóm.', 'Plan your trip first, then come back here to share it with your group.'),
                action: say('Lập chuyến đi', 'Plan a trip'),
                onAction: () async {
                  await context.push('/trip/edit');
                  if (mounted) setState(() {});
                },
              ),
            )
          : problem != null
          ? _notYet(context, plan, problem)
          : _schedule == null
          ? Center(child: Text(say('Đang kiểm tra giờ tàu…', 'Checking ferry times…'), style: _body))
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                Text(say('Bạn cùng đi mở Lý Sơn Go, bấm Quét QR rồi đưa máy vào mã này.',
                    'Your friends open Lý Sơn Go, tap Scan QR and point the camera at this code.'), style: _body),
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    padding: const EdgeInsets.all(16),
                    decoration: AppCard.box,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: QrImageView(
                        data: tripShareUrl(plan),
                        padding: EdgeInsets.zero,
                        errorCorrectionLevel: QrErrorCorrectLevel.L,
                        semanticsLabel: say('Mã QR chứa lịch chuyến đi', 'QR code with the trip plan'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () => copyText(context, tripShareUrl(plan), say('Đã chép đường dẫn. Dán vào nhóm Zalo để gửi.',
                      'Link copied. Paste it into your group chat.')),
                  icon: const Icon(LucideIcons.copy, size: 18),
                  label: Text(say('Chép đường dẫn', 'Copy link')),
                ),
                const SizedBox(height: 16),
                Text(
                  say('Mã gồm ngày đi, số người, chuyến tàu, sở thích và cơ sở bạn đã chọn. '
                  'Ngân sách, tiền ăn và ghi chú vé không gửi theo.\n'
                  'Sau này bạn sửa lịch thì gửi lại mã mới.', 'The code holds the dates, number of people, ferries, interests and the places you chose. Your budget, food money and ticket notes are not sent.\nIf you change the plan later, send a new code.'),
                  style: _small,
                ),
              ],
            ),
    );
  }
}

/// Mở từ mã QR hoặc đường dẫn: xem trước rồi mới lưu vào máy.
class TripJoinScreen extends StatefulWidget {
  final String code;

  /// Chỉ truyền vào khi kiểm thử.
  final FerrySchedule? schedule;
  final DateTime Function() now;
  const TripJoinScreen({super.key, required this.code, this.schedule, this.now = vnNow});

  @override
  State<TripJoinScreen> createState() => _TripJoinScreenState();
}

class _TripJoinScreenState extends State<TripJoinScreen> {
  late FerrySchedule? _schedule = widget.schedule;

  @override
  void initState() {
    super.initState();
    // Lịch được gửi từ hôm trước: so lại với tin mới nhất của cảng.
    if (_schedule == null) {
      FerryService.load().then((s) {
        if (mounted) setState(() => _schedule = s);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = tripFromCode(widget.code);
    final problem = plan == null ? null : tripProblem(plan, _schedule, widget.now());
    final old = TripStore.instance.plan;
    return Scaffold(
      appBar: AppBar(
        title: Text(say('Lịch được gửi', 'A plan for you')),
        leading: homeLeading(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: plan == null
            ? [
                Text(say('Mã này không đọc được. Bạn nhờ người gửi mở lại chuyến đi và gửi mã mới.',
                    'This code cannot be read. Ask the sender to open the trip and send a new one.'), style: _body),
              ]
            : [
                Text(
                  say('${plan.days == 1 ? 'Đi về trong ngày' : '${plan.days} ngày ${plan.nights} đêm'}, ${plan.people} người',
                      '${plan.days == 1 ? 'Day trip' : '${plan.days} days, ${plan.nights} ${plan.nights == 1 ? 'night' : 'nights'}'}, ${plan.people} ${plan.people == 1 ? 'person' : 'people'}'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                if (TripStore.isOver(plan)) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.alertBg,
                      border: Border.all(color: AppColors.alertBorder),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      say('Ngày đi trong lịch này đã qua. Bạn nhờ người gửi đổi ngày rồi gửi mã mới.',
                          'The dates in this plan have passed. Ask the sender to change them and send a new code.'),
                      style: const TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600, color: AppColors.redText),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(say('Ra đảo: ${dayLabel(plan.start)}', 'To the island: ${dayLabel(plan.start)}'), style: _body),
                Text(_leg(say('Tàu đi', 'Ferry out'), plan.out), style: _body),
                Text(_leg(say('Tàu về', 'Ferry back'), plan.back), style: _body),
                if (plan.interests.isNotEmpty)
                  Text(say('Muốn xem: ${plan.interests.map((i) => i.title).join(', ')}',
                      'Wants to see: ${plan.interests.map((i) => i.title).join(', ')}'), style: _body),
                const SizedBox(height: 14),
                if (pickedPlaces(plan.places) case final picked when picked.isNotEmpty)
                  Text(say('Cơ sở đã chọn: ${picked.map((x) => x.shownName).join(', ')}',
                      'Places chosen: ${picked.map((x) => x.shownName).join(', ')}'), style: _body),
                Text(say('Giờ tàu do người gửi chọn. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
                    'The ferry times were chosen by the sender. Please check with Sa Kỳ port before you travel.'), style: _small),
                if (problem != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.alertBg,
                      border: Border.all(color: AppColors.alertBorder),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${problemText(plan, problem)} ${problem.suspended ? say('Lưu xong, bạn cần đổi ngày.', 'After saving, please change the dates.') : say('Lưu xong, bạn cần đổi chuyến tàu.', 'After saving, please change the ferries.')}',
                      style: const TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600, color: AppColors.redText),
                    ),
                  ),
                ],
                if (old != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.alertBg,
                      border: Border.all(color: AppColors.alertBorder),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      say('Máy này đang có chuyến đi ngày ${old.start.day}/${old.start.month}. '
                      'Lưu lịch mới sẽ thay chuyến đó. Ghi chú vé và ngân sách của bạn vẫn giữ.', 'This phone already has a trip on ${dayMonth(old.start.day, old.start.month)}. Saving the new plan will replace it. Your ticket notes and budget stay.'),
                      style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.redText),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    TripStore.instance.save(plan.keepingPrivate(old));
                    context.pushReplacement('/trip');
                  },
                  child: Text(old == null ? say('Lưu vào máy tôi',
                      'Save to my phone') : say('Thay bằng lịch này',
                      'Replace with this plan')),
                ),
              ],
      ),
    );
  }

  static String _leg(String label, FerryLeg? l) =>
      l == null ? say('$label: chưa chọn', '$label: not chosen yet') : '$label: ${l.depart}, ${l.boat}';
}
