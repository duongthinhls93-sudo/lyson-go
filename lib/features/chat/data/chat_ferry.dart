import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import '../../../core/utils/money.dart' show vndRange, priceRangeOf;
import '../../booking/data/ferry_service.dart';
import '../../ferry/data/port_tips.dart';
import '../../ferry/widgets/ferry_section.dart' show hasDeparted;
import '../../trip/data/departure.dart' show vnNow;
import '../../trip/data/trip_plan.dart' show isoDate;
import 'chat_reply.dart';
import 'chat_text.dart';

String get checkPort => say('Cần kiểm tra lại với cảng Sa Kỳ trước khi đi: ${PortInfo.saKyPhoneLabel}.',
    'Please check with Sa Kỳ port before you travel: ${PortInfo.saKyPhoneLabel}.');

/// Ngày khách hỏi: 0 là hôm nay, 1 là ngày mai. Null nếu không nói.
DateTime? dayIn(Question q, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  if (q.either('ngày mốt|ngày kia|mốt', 'day after tomorrow')) return today.add(const Duration(days: 2));
  if (q.has('ngày mai|mai|sáng mai|chiều mai|bữa mai') || q.hasEn('tomorrow')) return today.add(const Duration(days: 1));
  if (q.either('hôm nay|sáng nay|chiều nay|tối nay|trưa nay', 'today|tonight|this morning|this afternoon')) return today;
  final m = RegExp(r'(?<!\d)(\d{1,2})[/-](\d{1,2})(?!\d)').firstMatch(q.raw) ??
      RegExp(r'ngày (\d{1,2}) tháng (\d{1,2})').firstMatch(q.text);
  if (m == null) {
    // "Ngày 23": ngày 23 sắp tới.
    final only = RegExp(r'ngày (\d{1,2})(?! ?(?:tháng|âm|đêm|\d))').firstMatch(q.text);
    final day = only == null ? 0 : int.parse(only[1]!);
    if (day < 1 || day > 31) return null;
    final here = DateTime(now.year, now.month, day);
    final next = here.isBefore(today) ? DateTime(now.year, now.month + 1, day) : here;
    return next.day == day ? next : null;
  }
  final day = int.parse(m[1]!), month = int.parse(m[2]!);
  if (day < 1 || day > 31 || month < 1 || month > 12) return null;
  final d = DateTime(now.year, month, day);
  return d.isBefore(today) ? DateTime(now.year + 1, month, day) : d;
}

/// Chiều tàu khách hỏi: "Lý Sơn" là tàu về, "Sa Kỳ" là tàu ra đảo.
String? directionIn(Question q) {
  if (q.either(
      'từ lý sơn|về đất liền|về lại đất liền|vô bờ|về nhà|về quê|vô đất liền|vào đất liền|về sa kỳ|về quảng ngãi|rời đảo|tàu về|chiều về|chuyến về|lượt về|vào bờ|về bờ',
      'from ly son|to the mainland|leave the island|return ferry|return boat|ferry back|boat back|back to sa ky|way back')) {
    return 'Lý Sơn';
  }
  if (q.either('từ sa kỳ|ra đảo|ra lý sơn|tới lý sơn|đến lý sơn|chiều đi|lượt đi|chuyến đi ra',
      'from sa ky|to ly son|to the island|leave sa ky')) {
    return 'Sa Kỳ';
  }
  return null;
}

/// Câu trả lời về tàu, tạo từ lịch thật của cảng. [now] là giờ Việt Nam, chỉ truyền vào khi kiểm thử.
/// [day], [from]: chỉ ngày này, chỉ chiều này.
String ferryAnswer(FerrySchedule? schedule, {DateTime? now, DateTime? day, String? from}) {
  final vn = now ?? vnNow();
  // Lịch lưu từ hôm trước: ngày đã qua thì không kể nữa.
  final posted = [
    for (final d in schedule?.days ?? const <FerryDay>[])
      if (d.date.compareTo(isoDate(vn)) >= 0) d,
  ];
  if (schedule == null || (posted.isEmpty && !schedule.seaStatus.isSuspended)) {
    return '${say('Mình chưa tải được lịch tàu mới nhất, nên không dám trả lời giờ tàu.', 'I could not load the latest ferry times, so I will not guess.')}\n\n$checkPort';
  }
  final parts = <String>[];
  final sea = schedule.seaStatus;
  if (!sea.isOk) {
    parts.add([sea.title, sea.body].where((t) => t.isNotEmpty).join('.\n'));
  }
  final today = isoDate(vn);
  FerryStop stop(String date) => schedule.stopOn(date, today: today);
  // Đang tạm dừng thì chỉ kể ngày cảng đã ghi rõ là chạy lại, và ngày khách hỏi.
  final running = [for (final d in posted) if (stop(d.date) == FerryStop.none) d];
  if (!sea.isSuspended || running.isNotEmpty || day != null) {
    if (schedule.oldSince(vn) case final old?) {
      parts.add(say('Lịch này lấy lúc $old, có thể đã thay đổi.', 'These times are from $old and may have changed.'));
    }
    final days = day != null
        ? [for (final d in posted) if (d.date == isoDate(day)) d]
        : sea.isSuspended
            ? running
            : posted;
    if (days.isEmpty && day != null && stop(isoDate(day)) == FerryStop.stopped) {
      final label = dayMonth(day.day, day.month);
      parts.add(say('$label: cảng báo không xuất tàu.', '$label: the port says no ferries are running.'));
    } else if (days.isEmpty && posted.isNotEmpty) {
      parts.add(say('Cảng chưa đăng lịch ngày ${dayMonth(day!.day, day.month)}. App có lịch tới ngày ${posted.last.shownDate}.',
          'The port has not posted ferries for ${dayMonth(day.day, day.month)} yet. The app has times up to ${posted.last.shownDate}.'));
    }
    for (final d in days) {
      if (stop(d.date) == FerryStop.unsure) {
        // Không đưa giờ tàu, tránh khách tưởng chắc chắn có chuyến.
        parts.add(say('${d.display}: chưa chắc có tàu. Gọi cảng trước khi đi.', '${d.shownDate}: ferries may not run. Call the port before you go.'));
      } else if (stop(d.date) == FerryStop.stopped) {
        parts.add(say('${d.display}: cảng báo không xuất tàu.', '${d.shownDate}: the port says no ferries are running.'));
      } else if (d.ferries.isEmpty) {
        parts.add(say('${d.display}: cảng chưa đăng chuyến.', '${d.shownDate}: the port has not posted any ferries yet.'));
      } else {
        parts.add('${d.shownDate}:\n'
                '${from == 'Lý Sơn' ? '' : _times(d, 'Sa Kỳ', vn)}'
                '${from == 'Sa Kỳ' ? '' : _times(d, 'Lý Sơn', vn)}'
            .trimRight());
      }
    }
  }
  parts.add(parts.join().contains(say('kiểm tra lại với cảng', 'check with Sa Kỳ port'))
      ? say('Số cảng Sa Kỳ: ${PortInfo.saKyPhoneLabel}.', 'Sa Kỳ port: ${PortInfo.saKyPhoneLabel}.')
      : checkPort);
  return parts.join('\n\n');
}

/// Các chuyến còn đi được, "10:30 (hết chỗ)" khi cảng ghi hết vé.
String _times(FerryDay day, String from, DateTime vnNow) {
  final trips = day.ferries.where((f) => f.from == from).toList()
    ..sort((a, b) => a.depart.padLeft(5, '0').compareTo(b.depart.padLeft(5, '0')));
  if (trips.isEmpty) return '• ${say('Từ', 'From')} $from: ${say('cảng chưa đăng chuyến', 'not posted yet')}\n';
  final left = [
    for (final f in trips)
      if (!hasDeparted(f, day, vnNow)) f.seats == 0 ? '${f.depart} (${say('hết chỗ', 'sold out')})' : f.depart,
  ];
  return '• ${say('Từ', 'From')} $from: ${left.isEmpty ? say('đã hết chuyến', 'no more ferries') : left.join(', ')}\n';
}

/// Điều khách hỏi về tàu, ngoài giờ chạy.
enum FerryPart { times, price, ride, ticket, change, luggage, pets, kids, early, access, parking, missed }

/// Trả lời một ý về tàu. Khi cảng đang ngừng tàu thì nói điều đó trước.
Reply ferryReply(FerryPart part, Question q, FerrySchedule? schedule, DateTime now) {
  const route = '/booking?seg=tau';
  final follow = AppLanguage.english
      ? switch (part) {
          FerryPart.times => const ['How much is the ferry ticket?', 'Luggage on the ferry', 'What if I am stuck on the island?'],
          _ => const ['Ferry times today', 'How do I buy a ferry ticket?', 'Luggage on the ferry'],
        }
      : switch (part) {
          FerryPart.times => const ['Giá vé tàu', 'Hành lý lên tàu', 'Kẹt lại đảo thì sao?'],
          _ => const ['Lịch tàu hôm nay', 'Mua vé tàu ở đâu?', 'Hành lý lên tàu'],
        };
  final about = say('lịch tàu', 'ferry');
  if (part == FerryPart.times) {
    final from = directionIn(q);
    final rough = q.either('biển động|sóng lớn|sóng to|bão|gió lớn|gió mạnh|áp thấp', 'rough|storm|typhoon|big waves|bad weather');
    final text = ferryAnswer(schedule, now: now, day: dayIn(q, now), from: from);
    final stopped = schedule?.seaStatus.isSuspended ?? false;
    final seats = q.either('còn vé|có vé|hết vé|còn chỗ|hết chỗ|còn ghế|còn bao nhiêu chỗ|còn bao nhiêu vé|còn bao nhiêu ghế', 'seats|sold out|tickets left|available');
    final again = q.either('chạy lại|có tàu lại|hoạt động lại|khi nào có tàu|bao giờ có tàu|bao giờ chạy', 'run again|start again|resume|back to normal');
    final lead = schedule == null
        ? null
        : stopped
            ? (again
                ? schedule.seaStatus.resume ?? say('Cảng chưa báo ngày tàu chạy lại. Bật "Báo khi tàu ngừng chạy" ở tab Cá nhân, mục Thông báo lịch tàu, app báo ngay khi có tin mới.',
                    'The port has not said when ferries will run again. Turn on "Tell me when ferries stop" on the Profile tab, under Ferry alerts, to get the news.')
                : null)
            : rough
                ? say('Biển động mạnh thì tàu dừng chạy. Lịch cảng đang đăng:', 'Ferries stop when the sea is rough. The port has posted:')
                : seats
                    ? say('Chuyến nào cảng ghi hết vé thì có chữ "hết chỗ" bên dưới. Muốn biết còn bao nhiêu vé, bạn gọi phòng vé.', 'If the port says a ferry is full, it is marked "sold out" below. To know how many tickets are left, call the ticket office.')
                    : again
                        ? say('Cảng đang có lịch tàu:', 'The port has posted ferries:')
                        : null;
    return Reply(lead == null ? text : '$lead\n\n$text',
        route: route, calls: [callPort(), if (from == 'Lý Sơn') callIslandPort()], followUps: follow, about: about);
  }
  final trips = comingTrips(schedule, now);
  final body = switch (part) {
    FerryPart.price => _price(trips),
    FerryPart.ride => _ride(trips),
    FerryPart.ticket => say('Vé tàu mua tại phòng vé ở cảng, hoặc trên trang cangsaky.com.vn. App chưa bán vé.\n\n'
            '• Mang giấy tờ tùy thân, cần khi mua vé và khi lên tàu\n'
            '• Mùa cao điểm (hè, lễ) nên mua trước',
        'Buy ferry tickets at the port ticket office or on cangsaky.com.vn. The app does not sell tickets.\n\n'
            '• Bring your passport or ID, you need it to buy a ticket and to board\n'
            '• Buy ahead in summer and on holidays'),
    FerryPart.change => say('Đổi hoặc trả vé phải làm trước giờ tàu chạy ít nhất 1 tiếng, tại phòng vé hoặc gọi cảng.',
        'Change or return a ticket at least 1 hour before the ferry leaves, at the ticket office or by calling the port.'),
    FerryPart.luggage => PortTip.luggage.text,
    FerryPart.pets => say('Không được mang vật nuôi lên tàu, theo quy định trên trang của cảng.',
        'No pets on board, according to the rules on the port website.'),
    FerryPart.kids => PortTip.kids.text,
    FerryPart.early => '${say('Nên có mặt ở cảng trước giờ tàu chạy 60 phút.', 'Be at the port 60 minutes before the ferry leaves.')} '
        '${PortTip.early.text}',
    FerryPart.access => _access(q),
    FerryPart.parking => '${say('Ở cảng có chỗ gửi xe, app chưa có giá.', 'You can park at the port. The app does not have the price.')} '
        '${PortTip.parking.text}',
    FerryPart.missed => say('Lỡ tàu thì gọi hoặc tới phòng vé ở cảng ngay để hỏi chuyến sau. Vé chỉ đổi, trả được trước giờ tàu '
            'chạy ít nhất 1 tiếng.\n\n• Cảng Sa Kỳ: ${PortInfo.saKyPhoneLabel}\n• Cảng Bến Đình: ${PortInfo.benDinhPhoneLabel}\n\n'
            'Nếu hết chuyến trong ngày, hỏi nơi đang ở về việc ở thêm đêm.',
        'If you miss the ferry, call or go to the ticket office at once and ask about the next one. Tickets can only be changed at '
            'least 1 hour before departure.\n\n• Sa Kỳ port: ${PortInfo.saKyPhoneLabel}\n• Bến Đình port: ${PortInfo.benDinhPhoneLabel}\n\n'
            'If there are no more ferries that day, ask the place where you are staying about an extra night.'),
    FerryPart.times => '',
  };
  final stopped = schedule?.seaStatus.isSuspended ?? false;
  return Reply(
    stopped ? '${say('Cảng đang báo không xuất tàu.', 'The port says ferries are not running now.')}\n\n$body' : body,
    note: checkPort,
    route: route,
    calls: [callPort(), if (part == FerryPart.missed) callIslandPort()],
    followUps: follow,
    about: about,
  );
}

/// Giá vé tàu một lượt theo lịch cảng, null khi cảng không ghi.
({int low, int high})? ferryFare(List<FerryTrip> trips) {
  final prices = [for (final t in trips) priceRangeOf(t.price)].nonNulls.toList();
  if (prices.isEmpty) return null;
  return (
    low: prices.map((p) => p.low).reduce((a, b) => a < b ? a : b),
    high: prices.map((p) => p.high).reduce((a, b) => a > b ? a : b),
  );
}

/// Các chuyến từ hôm nay trở đi trong lịch cảng.
List<FerryTrip> comingTrips(FerrySchedule? schedule, DateTime now) => [
      if (!(schedule?.seaStatus.isSuspended ?? true))
        for (final d in schedule!.days)
          if (d.date.compareTo(isoDate(now)) >= 0) ...d.ferries,
    ];

String _price(List<FerryTrip> trips) {
  final fare = ferryFare(trips);
  if (fare == null) {
    return say('Lịch của cảng lúc này không ghi giá vé, nên mình không đoán. Bạn xem trên cangsaky.com.vn hoặc gọi phòng vé.',
        'The port schedule has no fares right now, so I will not guess. See cangsaky.com.vn or call the ticket office.');
  }
  final (:low, :high) = fare;
  return say(
      'Vé tàu người lớn ${vndRange(low, high)} một lượt, theo lịch của cảng. Khứ hồi là hai lượt: ${vndRange(low * 2, high * 2)}.\n\n'
          'Trẻ từ 6 tuổi phải có vé riêng, hỏi phòng vé về giá.',
      'An adult ferry ticket is ${vndRange(low, high)} one way, from the port schedule. A return trip is two tickets: ${vndRange(low * 2, high * 2)}.\n\n'
          'Children from age 6 need their own ticket. Ask about the fare.');
}

String _ride(List<FerryTrip> trips) {
  final times = {for (final t in trips) if (t.durationText.isNotEmpty) t.durationText};
  return times.isEmpty
      ? say('Đảo cách cảng Sa Kỳ gần 28 km. Thời gian đi ghi cạnh từng chuyến trong Lịch tàu khi cảng đăng lịch.',
          'The island is almost 28 km from Sa Kỳ port. The travel time is shown next to each ferry once the port posts them.')
      : say('Tàu cao tốc từ Sa Kỳ ra Lý Sơn mất khoảng ${times.join(' hoặc ')}, theo lịch của cảng. Biển động thì lâu hơn.',
          'The speedboat from Sa Kỳ to Lý Sơn takes about ${times.join(' or ')}, from the port schedule. It takes longer in rough sea.');
}

String _access(Question q) {
  final far = q.either(
      'sân bay|chu lai|đà nẵng|hội an|huế|nha trang|đà lạt|quy nhơn|sài gòn|hồ chí minh|hcm|tphcm|tp hcm|hà nội|xe khách|xe buýt|xe bus|ga quảng ngãi|ga tàu|tàu hỏa|xe lửa|taxi',
      'airport|chu lai|da nang|danang|hoi an|hue|nha trang|hanoi|saigon|ho chi minh|train|train station|bus|taxi');
  final port = say('Cảng Sa Kỳ ở ${PortInfo.saKyAddress}. $saKyAccess.', 'Sa Kỳ port is at ${PortInfo.saKyAddress}. $saKyAccess.');
  if (!far) return '$port\n\n${say('Cần gửi xe hoặc hỏi giờ phòng vé thì gọi cảng trước.', 'Call the port first about parking and ticket office hours.')}';
  final nearBy = q.either('đà nẵng|hội an|huế|quy nhơn|tàu hỏa|xe lửa|ga tàu|ga quảng ngãi|xe khách|xe buýt|xe bus', 'da nang|danang|hoi an|hue|train|train station|bus');
  final ways = [
    '• ${say('Máy bay: bay tới sân bay Chu Lai, cách cảng khoảng 42 km. Taxi khoảng 350.000đ một chiều, hoặc xe buýt về TP Quảng Ngãi.', 'By plane: fly to Chu Lai airport, about 42 km from the port. A taxi is about 350,000 VND one way, or take a bus to Quảng Ngãi city.')}',
    '• ${say('Từ Đà Nẵng, Hội An, Huế: đi tàu hỏa, xe khách hoặc taxi tới TP Quảng Ngãi.', 'From Đà Nẵng, Hội An or Huế: take a train, bus or taxi to Quảng Ngãi city.')}',
    '• ${say('Từ TP Quảng Ngãi: đi taxi hoặc xe buýt ra cảng, khoảng 20 km.', 'From Quảng Ngãi city: take a taxi or bus to the port, about 20 km.')}',
  ];
  if (nearBy) ways.insert(0, ways.removeAt(1));
  return '${say('Mọi đường đều tới cảng Sa Kỳ, rồi đi tàu cao tốc ra đảo:', 'Every route goes to Sa Kỳ port, then the speedboat to the island:')}\n\n${ways.join('\n')}\n\n$port\n\n'
      '${say('Giá theo VnExpress, tháng 7/2026. Mình chưa có giờ xe, bạn hỏi nhà xe trước.', 'Prices from VnExpress, July 2026. I do not have bus times, so ask the bus company first.')}';
}
