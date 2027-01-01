import '../../../core/services/language.dart';
import '../../../core/utils/money.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../home/data/weather_service.dart';
import '../../sights/data/sights.dart';
import '../../trip/data/planner.dart' show estimateCost, totalOf;
import '../../trip/data/trip_plan.dart';
import 'chat_ferry.dart';
import 'chat_places.dart';
import 'chat_reply.dart';
import 'chat_season.dart' show weatherReply;
import 'chat_talk.dart';

/// Một mục trong câu trả lời nhiều ý.
class Section {
  /// Khách hỏi điều này, hay chỉ kể. Điều được hỏi đứng trước.
  final bool asked;
  final String title, body;
  final List<String> routes;
  final List<CallTo> calls;
  final String? note, about, aboutAsked;
  final List<String> followUps;
  const Section(this.title, this.body,
      {this.asked = false, this.routes = const [], this.calls = const [], this.note, this.about, this.aboutAsked, this.followUps = const []});
}

/// Dữ liệu đang có lúc trả lời.
typedef LiveData = ({FerrySchedule? ferry, WeatherNow? weather, DateTime now});

String get _sea => say('Biển động thì ca nô nghỉ.', 'Boats stop when the sea is rough.');
String get _callFirst => say('Giá để tham khảo, nên gọi hỏi lại trước.', 'Prices are a guide, please call to check first.');
String _onIsland(bool? small) => small == null ? '' : say(small ? ' trên Đảo Bé' : ' trên Đảo Lớn', small ? ' on Đảo Bé' : ' on the main island');

/// Trả lời mọi điều trong [asks], mỗi điều một mục. [others] là các mục trả lời sẵn cho phần khác của câu, mỗi mục
/// đứng sau bao nhiêu điều trong [asks].
Reply composeReply(List<Ask> asks, TripTalk talk, LiveData data, {List<({int after, Section section})> others = const []}) {
  final needs = {for (final a in asks) a.need};
  final take = asks.length + others.length > 2 ? 2 : 3;
  final sections = [
    for (final (i, a) in asks.indexed) ...[
      for (final o in others) if (o.after == i) o.section,
      ..._sections(a, talk, data, needs, take),
    ],
    for (final o in others) if (o.after >= asks.length) o.section,
  ];
  final ordered = [...sections.where((s) => s.asked), ...sections.where((s) => !s.asked)].take(5).toList();
  final facts = talk.facts;
  final notes = {
    for (final s in ordered)
      if (s.note != null) s.note!,
  };
  // Đổi vòng cho mỗi mục một nút trước, rồi mới tới nút thứ hai của mục đầu.
  final routes = <String>[];
  for (var i = 0; i < 3; i++) {
    for (final s in ordered) {
      if (i < s.routes.length && !routes.contains(s.routes[i])) routes.add(s.routes[i]);
    }
  }
  final plan = talk.planRoute;
  final wantsPlan = needs.intersection(const {Need.stay, Need.boat, Need.plan, Need.total, Need.see, Need.ferry}).isNotEmpty;
  final shown = routes.where((r) => !r.startsWith('/trip/edit')).take(wantsPlan ? 3 : 4).toList();
  if (wantsPlan) needs.contains(Need.plan) || needs.contains(Need.total) ? shown.insert(0, plan) : shown.add(plan);
  final first = ordered.first;
  return Reply(
    [
      if (facts.isNotEmpty) say('Chuyến của bạn: ${facts.join(', ')}.', 'Your trip: ${facts.join(', ')}.'),
      for (final s in ordered) '# ${s.title}\n${s.body}',
    ].join('\n\n'),
    note: notes.isEmpty ? null : notes.join(' '),
    route: shown.firstOrNull,
    more: shown.skip(1).toList(),
    calls: _oneEach([for (final s in ordered) ...s.calls]).take(2).toList(),
    followUps: {for (var i = 0; i < 2; i++) for (final s in ordered) if (i < s.followUps.length && !_answered(s.followUps[i], needs)) s.followUps[i]}.take(4).toList(),
    about: first.about,
    asked: first.aboutAsked,
  );
}

/// Gợi ý hỏi lại đúng điều vừa trả lời thì bỏ.
bool _answered(String next, Set<Need> needs) => needs.contains(const {
      'Tour Đảo Bé': Need.tour, 'Đảo Bé tour': Need.tour, //
      'Đi Đảo Bé bằng gì?': Need.boat, 'How do I get to Đảo Bé?': Need.boat,
      'Thời tiết hôm nay': Need.weather, 'Weather today': Need.weather,
      'Giá vé tàu': Need.ferry, 'Ferry price': Need.ferry,
    }[next]);

List<CallTo> _oneEach(List<CallTo> calls) => {for (final c in calls) c.phone: c}.values.toList();

List<Section> _sections(Ask a, TripTalk talk, LiveData data, Set<Need> needs, int take) => switch (a.need) {
      Need.boat => _boat(a, talk, needs),
      Need.ferry => _ferry(a, talk, data),
      Need.stay => [_stay(a, talk, take)],
      Need.eat => [_list('eat', a, take)],
      Need.tour => [_tour(a, needs, take)],
      Need.bike => [_list('bike', a, take)],
      Need.see => [_see(a, talk)],
      Need.weather => [_weather(a, data)],
      Need.plan => [_plan(a, talk)],
      Need.total => [totalSection(talk, data, small: needs.contains(Need.boat) || a.small == true)],
    };

List<Section> _boat(Ask a, TripTalk talk, Set<Need> needs) {
  final sleeps = talk.sleepsSmall == true;
  final tour = needs.contains(Need.tour) ? null : dayTourText(overnight: sleeps);
  final way = Section(
      say('Ca nô sang Đảo Bé', 'Boat to Đảo Bé'),
      say('Đi từ cảng Bến Đình trên Đảo Lớn, khoảng 30 phút. App chưa có giờ chạy cố định, bạn hỏi ở bến từ hôm trước.',
          'It leaves from Bến Đình port on the main island and takes about 30 minutes. The app has no fixed times, so ask at the pier the day before.'),
      asked: a.asked,
      routes: const ['/map?point=sight_cang'],
      calls: [callIslandPort()],
      note: sleeps ? '$_sea ${say('Ngủ Đảo Bé thì nên ra đảo bằng chuyến tàu sáng để kịp ca nô.', 'If you sleep on Đảo Bé, take a morning ferry to the island so you can catch the boat.')}' : _sea,
      about: 'Đảo Bé',
      aboutAsked: say('đường đi thế nào', 'how do I get to'),
      followUps: AppLanguage.english ? const ['Weather today', 'Đảo Bé tour'] : const ['Thời tiết hôm nay', 'Tour Đảo Bé'],
    );
  if (!a.price) return [way];
  final fare = Section(
        tour == null ? say('Giá vé ca nô', 'Boat fare') : say('Giá vé ca nô, khác giá tour', 'Boat fare, not the tour price'),
        [boatFareText(people: talk.people), if (tour != null) tour].join('\n'),
        asked: true,
        routes: const ['/map?point=sight_cang'],
        calls: [callIslandPort()],
        about: 'Đảo Bé',
      );
  // Chỉ hỏi giá thì giá đứng trước.
  return asksWay(a.part) || a.time ? [way, fare] : [fare, way];
}

List<Section> _ferry(Ask a, TripTalk talk, LiveData data) {
  final now = data.now, schedule = data.ferry;
  final trips = comingTrips(schedule, now);
  final fare = ferryFare(trips);
  // Chưa nói ngày thì kể ngày gần nhất còn chuyến, không kể cả ba ngày.
  final day = dayIn(a.part, now) ?? talk.date ?? (trips.isEmpty ? null : _nextDay(schedule!, now));
  final times = ferryAnswer(schedule, now: now, day: day, from: directionIn(a.part)).split('\n\n');
  return [
    Section(
      say('Tàu Sa Kỳ – Lý Sơn', 'Ferry between Sa Kỳ and Lý Sơn'),
      [
        // Đoạn cuối luôn là lời nhắc hỏi lại cảng, đã có ở phần lưu ý.
        ...times.take(times.length - 1),
        if (a.time)
          if (trips.firstOrNull?.duration case final d? when d.isNotEmpty) say('Đi khoảng $d.', 'It takes about ${trips.first.durationText}.'),
        if (a.price)
          fare == null
              ? say('Lịch cảng lúc này không ghi giá vé.', 'The port schedule has no fares right now.')
              : say('Vé người lớn ${vndRange(fare.low, fare.high)} một lượt, khứ hồi ${vndRange(fare.low * 2, fare.high * 2)}.',
                  'An adult ticket is ${vndRange(fare.low, fare.high)} one way, ${vndRange(fare.low * 2, fare.high * 2)} return.'),
      ].join('\n'),
      asked: a.asked,
      routes: const ['/booking?seg=tau'],
      calls: [callPort()],
      note: checkPort,
      about: say('lịch tàu', 'ferry'),
      followUps: AppLanguage.english ? const ['How do I buy a ferry ticket?', 'Luggage on the ferry'] : const ['Mua vé tàu ở đâu?', 'Hành lý lên tàu'],
    ),
  ];
}

DateTime? _nextDay(FerrySchedule schedule, DateTime now) {
  final today = isoDate(now);
  for (final d in schedule.days) {
    if (d.date.compareTo(today) < 0 || schedule.stopOn(d.date, today: today) != FerryStop.none || d.ferries.isEmpty) continue;
    if (d.date == today && now.hour >= 15) continue;
    return DateTime.tryParse(d.date);
  }
  return null;
}

Section _stay(Ask a, TripTalk talk, int take) {
  final small = a.small ?? talk.sleepsSmall;
  final under = a.part.either('dưới|tầm|khoảng|không quá|tối đa', 'under|below|less than|around|about') ? moneyIn(a.part.raw) : null;
  final found = findPlaces('stay', a.part, small: small, under: under);
  // Nơi có giá trước, để khách so được ngay.
  final order = {for (final (i, p) in found.list.indexed) p.id: i};
  final list = [...found.list]..sort((x, y) {
      final byPrice = a.price || under != null ? comparePrice(x, y) : (x.hasPrice ? 0 : 1) - (y.hasPrice ? 0 : 1);
      return byPrice != 0 ? byPrice : order[x.id]! - order[y.id]!;
    });
  final rest = list.length - take, people = talk.people ?? 0;
  return Section(
    '${say('Chỗ ngủ', 'Places to sleep')}${_onIsland(small)}',
    [
      if (found.missing.isNotEmpty) say('App chưa ghi nơi nào ${found.missing.join(', ')}.', 'The app has no stay listed ${found.missing.join(', ')}.'),
      if (list.isEmpty)
        say('App chưa có nơi nào như bạn cần. Bạn xem danh sách đầy đủ.', 'The app has no place like that yet. See the full list.')
      else ...[
        if (metWants(found) case final met when met.isNotEmpty) say('Nơi ghi là $met:', 'Listed $met:'),
        ...list.take(take).map(placeLine),
      ],
      if (rest > 0) say('Còn $rest nơi nữa trong danh sách.', '$rest more in the full list.'),
      if (people > 2) say('$people người thì cần khoảng ${(people + 1) ~/ 2} phòng đôi.', '$people people need about ${(people + 1) ~/ 2} double rooms.'),
    ].join('\n'),
    asked: a.asked,
    routes: [listRoute('stay', small), if (listOnMap('stay', small) case final m?) m],
    note: _callFirst,
    about: say('chỗ ở', 'places to stay'),
    followUps: AppLanguage.english ? const ['Cheapest room'] : const ['Phòng rẻ nhất'],
  );
}

/// Quán ăn, chỗ thuê xe: tên, giá, số điện thoại.
Section _list(String category, Ask a, int take) {
  final bike = category == 'bike';
  final small = bike ? null : a.small;
  final r = placesReply(category, a.part, on: small);
  final found = findPlaces(category, a.part, small: small);
  final list = [...found.list]..sort((x, y) => a.price ? comparePrice(x, y) : (x.hasPhone ? 0 : 1) - (y.hasPhone ? 0 : 1));
  final rest = list.length - take;
  return Section(
    bike ? say('Thuê xe', 'Rentals') : '${say('Quán ăn', 'Places to eat')}${_onIsland(small)}',
    [
      if (bike && a.small == true) say('Chỗ thuê xe trong app đều ở Đảo Lớn.', 'The rentals in the app are all on the main island.'),
      if (found.missing.isNotEmpty) say('App chưa ghi nơi nào ${found.missing.join(', ')}.', 'The app has no place listed ${found.missing.join(', ')}.'),
      if (list.isEmpty)
        r.body
      else ...[
        if (metWants(found) case final met when met.isNotEmpty) say('Nơi ghi là $met:', 'Listed $met:'),
        ...list.take(take).map(placeLine),
      ],
      if (list.isNotEmpty && rest > 0) say('Còn $rest nơi nữa trong danh sách.', '$rest more in the full list.'),
    ].join('\n'),
    asked: a.asked,
    routes: [listRoute(category, list.isEmpty ? null : small), if (listOnMap(category, small) case final m?) m],
    note: list.any((p) => p.hasPrice) ? _callFirst : null,
    about: r.about,
    followUps: r.followUps.take(1).toList(),
  );
}

Section _tour(Ask a, Set<Need> needs, int take) {
  final r = placesReply('tour', a.part, on: a.small ?? (needs.contains(Need.boat) ? true : null));
  final list = findPlaces('tour', a.part, small: a.small ?? (needs.contains(Need.boat) ? true : null)).list;
  return Section(
    a.price ? say('Giá tour', 'Tour prices') : 'Tour',
    [
      if (list.isEmpty) r.body else ...list.take(take).map(placeLine),
      if (list.any((p) => p.id == 't1'))
        say('Tour Đảo Bé nửa ngày đã gồm ca nô khứ hồi và đi chơi, về trong ngày.', 'The half-day Đảo Bé tour includes the boat both ways and activities, and returns the same day.'),
    ].join('\n'),
    asked: a.asked,
    routes: ['/booking?seg=tour'],
    note: _callFirst,
    about: 'tour',
    followUps: AppLanguage.english ? const ['How do I get to Đảo Bé?'] : const ['Đi Đảo Bé bằng gì?'],
  );
}

Section _see(Ask a, TripTalk talk) {
  final small = a.small ?? false;
  const main = ['sight_tovo', 'sight_thoiloi', 'sight_hangcau', 'sight_chuahang', 'sight_nhatrungbay'];
  final list = small
      ? sights.where((s) => s.group == SightGroup.smallIsland && s.id != 'sight_daobe').toList()
      : [for (final id in main) if (sightById(id) case final s?) s];
  return Section(
    '${say('Đi chơi', 'Things to see')}${_onIsland(small)}',
    [
      '${list.take(5).map((s) => s.shownName.split(' (').first).join(', ')}.',
      if (talk.kids && !small)
        say('Đi với trẻ nhỏ: xe điện có tài xế để đi vòng đảo. Ở Cổng Tò Vò và Hang Câu đá trơn, sát sóng, giữ trẻ bên cạnh.',
            'With small children: take an electric cart with a driver. At Tò Vò Gate and Hang Câu the rocks are slippery and close to the waves, so keep children next to you.')
      else if (talk.kids)
        say('Ghềnh đá sắc và trơn, giữ trẻ bên cạnh.', 'The rocks are sharp and slippery, so keep children next to you.'),
    ].join('\n'),
    asked: a.asked,
    routes: [small ? '/sight/sight_daobe' : '/sights'],
    about: small ? 'Đảo Bé' : null,
    followUps: AppLanguage.english ? [small ? 'How do I get to Đảo Bé?' : 'Chùa Hang'] : [small ? 'Đi Đảo Bé bằng gì?' : 'Chùa Hang'],
  );
}

Section _weather(Ask a, LiveData data) {
  final r = weatherReply(data.weather, a.part, data.now);
  return Section(say('Thời tiết', 'Weather'), r.body.replaceAll('\n\n', '\n'),
      asked: a.asked, routes: const ['/home'], note: r.note, about: r.about, followUps: r.followUps.take(1).toList());
}

Section _plan(Ask a, TripTalk talk) => Section(
      say('Lịch trình', 'Trip plan'),
      say('App xếp được lịch${talk.length == null ? '' : ' ${talk.length}'} theo giờ tàu và sở thích của bạn. Bấm nút bên dưới, chọn ngày đi là xong.',
          'The app can plan ${talk.length ?? 'your trip'} around the ferry times and what you like. Tap the button below and choose your dates.'),
      asked: true,
      routes: [talk.planRoute],
      about: say('lịch trình', 'itinerary'),
      followUps: AppLanguage.english ? const ['Ferry times today'] : const ['Lịch tàu hôm nay'],
    );

/// Ước tính cả chuyến từ giá có trong app. Khoản chưa có giá thì kể tên, không đoán.
/// [small] là chuyến có sang Đảo Bé.
Section totalSection(TripTalk talk, LiveData data, {bool small = false}) {
  final days = (talk.days ?? 2).clamp(1, TripPlan.maxDays), people = (talk.people ?? 2).clamp(1, TripPlan.maxPeople);
  final stays = [
    for (final p in allPlaces)
      if (p.category == 'stay' && p.availability != Availability.closed && talk.sleepsSmall != null && placeOnSmallIsland(p) == talk.sleepsSmall) p,
  ];
  final priced = stays.where((p) => p.hasPrice).toList();
  final fare = ferryFare(comingTrips(data.ferry, data.now));
  final lines = estimateCost(
    TripPlan(
      start: talk.date ?? DateTime(data.now.year, data.now.month, data.now.day + 1),
      days: days,
      people: people,
      places: {if (talk.stayId case final id?) id else ...(priced.isEmpty ? stays.take(1) : priced).map((p) => p.id)},
      skipped: {if (!small && talk.sleepsSmall != true) 'daobe'},
    ),
    ferryPrice: fare == null ? null : '${vndPlain(fare.low)} – ${vndPlain(fare.high)}đ',
  );
  final sum = totalOf(lines), missing = [for (final l in lines) if (l.amount == null) '${l.label[0].toLowerCase()}${l.label.substring(1)}'];
  final guessed = [
    if (talk.days == null) say('2 ngày 1 đêm', '2 days, 1 night'),
    if (talk.people == null) say('2 người', '2 people'),
  ];
  return Section(
    say('Ước tính chi phí cho $people người, $days ngày', 'Estimated cost for $people ${people == 1 ? 'person' : 'people'}, $days ${days == 1 ? 'day' : 'days'}'),
    [
      if (guessed.isNotEmpty) say('Bạn chưa nói rõ nên mình tính tạm ${guessed.join(', ')}.', 'You did not say, so I assumed ${guessed.join(', ')}.'),
      for (final l in lines)
        if (l.amount case final m?) '• ${l.label}: ${vndRange(m.low, m.high)}',
      say('Cộng các khoản trên: ${vndRange(sum.low, sum.high)}.', 'These add up to ${vndRange(sum.low, sum.high)}.') +
          (missing.isEmpty ? '' : say(' Chưa tính: ${missing.join(', ')}.', ' Not included: ${missing.join(', ')}.')),
      if (talk.budget case final b?)
        sum.low > b
            ? say('Ngân sách ${vnd(b)} còn thiếu ít nhất ${vnd(sum.low - b)}.', 'Your ${vnd(b)} budget is short by at least ${vnd(sum.low - b)}.')
            : say('Ngân sách ${vnd(b)} còn khoảng ${vnd(b - sum.high < 0 ? b - sum.low : b - sum.high)} cho các khoản chưa tính${b < sum.high ? ', nếu chọn nơi giá thấp' : ''}.',
                'Your ${vnd(b)} budget leaves about ${vnd(b - sum.high < 0 ? b - sum.low : b - sum.high)} for the rest${b < sum.high ? ', if you choose the cheaper options' : ''}.'),
    ].join('\n'),
    asked: true,
    routes: [talk.planRoute],
    note: _callFirst,
    about: say('chi phí chuyến đi', 'trip cost'),
    followUps: AppLanguage.english ? const ['Room prices', 'Ferry price'] : const ['Giá phòng', 'Giá vé tàu'],
  );
}

/// "180.000", dạng giá ghi trong dữ liệu, không đổi theo thứ tiếng.
String vndPlain(int n) => '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
