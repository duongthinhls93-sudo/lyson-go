import 'package:latlong2/latlong.dart';

import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../booking/widgets/availability_badge.dart' show availabilityText;
import '../../map/data/map_data.dart';
import '../../map/data/road_network.dart';
import '../../passport/data/passport.dart' show formatMeters, metersBetween;
import '../../sights/data/sight_sections.dart';
import '../../sights/data/sights.dart';
import '../../trip/data/trip_stay.dart' show boatFare, boatReturnFare, boatTimesText;
import 'chat_reply.dart';
import 'chat_text.dart';

String get _askPrice => say('Giá để tham khảo, nên gọi hỏi lại trước.', 'Prices are a guide, please call to check first.');

/// Mục Dịch vụ, lọc sẵn theo đảo.
String listRoute(String category, bool? small) =>
    '/booking?seg=$category${small == null || category == 'bike' || category == 'tour' ? '' : '&island=${small ? 'small' : 'main'}'}';

/// Các nơi đó trên bản đồ, null khi app chưa biết vị trí nơi nào.
String? listOnMap(String category, bool? small) {
  final any = allPlaces.any((p) => p.category == category && (small == null || placeOnSmallIsland(p) == small) && pointOf(p.id) != null);
  return any ? '/map?list=$category${small == null ? '' : '&island=${small ? 'small' : 'main'}'}' : null;
}

/// Nơi này trên bản đồ.
List<String> _onMap(String id) => [if (mapPoints.any((p) => p.id == id)) '/map?point=$id'];

/// Đảo khách nhắc tới: true là Đảo Bé, false là Đảo Lớn.
bool? islandIn(Question q) => q.either('đảo bé|đảo nhỏ|an bình', 'dao be|small island|an binh')
    ? true
    : q.either('đảo lớn', 'dao lon|main island|big island')
        ? false
        : null;

// ---------------------------------------------------------------------------
// Danh sách nơi ở, quán ăn, tour, chỗ thuê xe

/// Điều khách cần ở một nơi, và chữ phải có trong phần giới thiệu của cơ sở.
typedef _Want = ({String vi, String en, String text, String label, String labelEn});

const _wants = <String, List<_Want>>{
  'stay': [
    (vi: 'hồ bơi|bể bơi', en: 'pool|swimming pool', text: 'bể bơi', label: 'có bể bơi', labelEn: 'with a pool'),
    (vi: 'bữa sáng|ăn sáng', en: 'breakfast', text: 'bữa sáng', label: 'có bữa sáng', labelEn: 'with breakfast'),
    (
      vi: 'view biển|sát biển|gần biển|nhìn ra biển|hướng biển|ngắm biển|view đẹp',
      en: 'sea view|ocean view|beachfront|by the sea|near the beach|by the beach',
      text: 'view biển|hướng biển|sát biển',
      label: 'nhìn ra biển hoặc sát biển',
      labelEn: 'with a sea view or by the sea'
    ),
    (vi: 'gần cảng|cạnh cảng|gần bến', en: 'near the port|near port|close to the port', text: 'gần cảng', label: 'gần cảng', labelEn: 'near the port'),
    (vi: 'gần chợ', en: 'near the market', text: 'chợ', label: 'gần chợ', labelEn: 'near the market'),
    (vi: 'đón cảng|đưa đón|đón khách', en: 'pick up|pickup', text: 'đón cảng', label: 'có đón ở cảng', labelEn: 'with port pick-up'),
    (vi: 'yên tĩnh', en: 'quiet', text: 'yên tĩnh', label: 'yên tĩnh', labelEn: 'in a quiet spot'),
    (vi: 'máy lạnh|điều hòa', en: 'air con|air conditioning|aircon', text: 'điều hòa', label: 'có điều hòa', labelEn: 'with air conditioning'),
    (vi: 'bungalow', en: 'bungalow|bungalows', text: 'bungalow', label: 'kiểu bungalow', labelEn: 'with bungalows'),
    (vi: 'giặt đồ|máy giặt|bếp|nấu ăn|tự nấu', en: 'kitchen|laundry|washing machine', text: 'bếp|máy giặt', label: 'có bếp hoặc máy giặt', labelEn: 'with a kitchen or laundry'),
    (vi: 'gia đình|đông người', en: 'family', text: 'gia đình', label: 'hợp với gia đình', labelEn: 'good for families'),
  ],
  'eat': [
    (vi: 'quán ốc|ăn ốc|ốc', en: 'snails|snail|shellfish', text: 'ốc', label: 'có món ốc', labelEn: 'with sea snails'),
    (vi: 'cơm|quán cơm|cơm trưa', en: 'rice', text: 'cơm', label: 'bán cơm', labelEn: 'with rice meals'),
    (
      vi: 'cà phê|cafe|cafê|coffee|trà sữa|sinh tố|nước ép|quán nước|uống gì|đồ uống|giải khát',
      en: 'coffee|cafe|cafes|bubble tea|milk tea|smoothie|smoothies|juice|drinks',
      text: 'trà sữa|sinh tố|cà phê',
      label: 'bán nước uống',
      labelEn: 'with drinks'
    ),
    (vi: 'gỏi tỏi', en: 'garlic salad', text: 'gỏi tỏi', label: 'có gỏi tỏi', labelEn: 'with garlic salad'),
    (
      vi: 'bún|phở|mì quảng|hủ tiếu|bánh mì|bánh xèo|bánh canh|lẩu|gà|vịt|bò|chè|kem|huỳnh đế',
      en: 'noodles|noodle|pho|hotpot|chicken|beef|ice cream|pizza|burger',
      text: 'bún|phở|bánh xèo|lẩu',
      label: 'có món này',
      labelEn: 'with this dish'
    ),
    (vi: 'cháo', en: 'porridge|congee', text: 'cháo', label: 'có cháo', labelEn: 'with rice porridge'),
    (vi: 'rong biển|gỏi rong|rau câu', en: 'seaweed', text: 'rong biển|rau câu', label: 'có rong biển', labelEn: 'with seaweed dishes'),
    (vi: 'hải sản|đồ biển|tôm|mực|cua|cá|ghẹ|nhum|sò|sò điệp|quán nhậu|nhậu', en: 'seafood|fish|squid|shrimp|lobster', text: 'hải sản', label: 'có hải sản', labelEn: 'with seafood'),
    (vi: 'view biển|view đẹp|view|nhìn ra biển|sát biển|gần biển', en: 'sea view|view|ocean view', text: 'view biển', label: 'nhìn ra biển', labelEn: 'with a sea view'),
    (vi: 'gần chợ', en: 'near the market', text: 'gần chợ', label: 'gần chợ', labelEn: 'near the market'),
  ],
  'bike': [
    (vi: 'giao xe|giao tận|tận cảng|tận nơi|giao tới', en: 'deliver|delivery|bring it to the port', text: 'giao tận cảng|giao xe', label: 'giao xe tận cảng', labelEn: 'that deliver to the port'),
    (
      vi: 'xe điện|không biết chạy|không biết lái|không chạy được|tài xế|có người lái|không biết đi xe',
      en: 'electric|electric cart|electric car|driver|cannot ride|can t ride|golf cart',
      text: 'xe điện',
      label: 'có tài xế chở',
      labelEn: 'with a driver'
    ),
    (vi: 'xe máy|xe honda|xe ga|xe số|xe tay ga|honda', en: 'motorbike|motorbikes|scooter|scooters', text: 'xe máy', label: 'có xe máy', labelEn: 'with motorbikes'),
  ],
  'tour': [
    (vi: 'lặn|san hô|bình hơi', en: 'snorkel|snorkeling|snorkelling|dive|diving|scuba|coral', text: 'lặn|san hô', label: 'có lặn ngắm san hô', labelEn: 'with snorkelling or diving'),
    (vi: 'câu cá|câu mực', en: 'fishing', text: 'câu cá', label: 'có câu cá', labelEn: 'with fishing'),
    (vi: 'vòng quanh|quanh đảo|vòng đảo', en: 'around the island', text: 'vòng quanh', label: 'đi quanh đảo', labelEn: 'around the island'),
    (vi: 'thuyền thúng|thúng', en: 'basket boat', text: 'thuyền thúng', label: 'có thuyền thúng', labelEn: 'with basket boats'),
  ],
};

/// Giờ khách muốn đi ăn: sáng 7 giờ, trưa 12 giờ, tối 19 giờ, khuya 22 giờ. Tính bằng phút.
int? _mealTime(Question q) => q.either('khuya|ăn khuya|đêm khuya', 'late night|midnight')
    ? 22 * 60
    : q.either('sáng|ăn sáng|bữa sáng|buổi sáng', 'breakfast|morning')
        ? 7 * 60
        : q.either('trưa|ăn trưa|buổi trưa', 'lunch|noon')
            ? 12 * 60
            : q.either('tối|ăn tối|buổi tối|tối nay', 'dinner|tonight|evening')
                ? 19 * 60
                : null;

/// Quán có ghi giờ và đang mở lúc đó.
bool _openAt(Place p, int minutes) {
  final m = [for (final m in RegExp(r'(\d{1,2}):(\d{2})').allMatches(p.hours)) int.parse(m[1]!) * 60 + int.parse(m[2]!)];
  return m.length == 2 && m[0] <= minutes && minutes < m[1];
}

bool _mentions(Place p, String alternatives) {
  final text = wordsOf('${p.name} | ${p.tags} | ${p.description} | ${p.address}');
  return alternatives.split('|').any((w) => text.contains(' $w '));
}

String _line(Place p, {bool hours = false}) => '• ${p.shownName} (${p.shownArea})\n'
    '  ${p.hasPrice ? '${p.shownPrice}, ' : ''}'
    '${p.hasPhone ? '${say('ĐT', 'phone')} ${p.phone}' : say('chưa có số điện thoại', 'no phone number yet')}'
    '${hours && p.hasHours ? ', ${say('mở', 'open')} ${p.shownHours}' : ''}'
    '${p.availability == Availability.full ? '. ${availabilityText(p.availability!, p.category)}' : ''}';

/// Phần câu nêu một điều kiện của mục này: bể bơi, gần biển, giao xe tận cảng.
bool wantsOf(String category, Question q) => (_wants[category] ?? const <_Want>[]).any((w) => q.either(w.vi, w.en));

/// Các điều kiện khách nêu mà những nơi tìm được đều có.
String metWants(FoundPlaces f) => [
      for (final w in f.wanted)
        if (!f.missing.contains(say(w.label, w.labelEn))) say(w.label, w.labelEn),
    ].join(', ');

typedef FoundPlaces = ({List<Place> list, List<_Want> wanted, List<String> missing, int? meal});

/// Lọc theo mọi điều khách nêu trong câu: đảo nào, khách sạn hay homestay, gần biển, giá từ [under] trở xuống.
/// Điều nào không nơi nào có thì ghi vào missing và không lọc theo nó.
FoundPlaces findPlaces(String category, Question q, {bool? small, int? under}) {
  final hotel = q.either('khách sạn', 'hotel|hotels'), homestay = q.either('homestay|homestays', 'homestay|homestays');
  var list = allPlaces.where((p) => p.category == category && p.availability != Availability.closed).toList();
  if (small != null && category != 'bike') list = list.where((p) => placeOnSmallIsland(p) == small).toList();
  if (category == 'stay') {
    bool isHotel(Place p) => RegExp('khách sạn|hotel', caseSensitive: false).hasMatch(p.name);
    if (hotel && !homestay && list.any(isHotel)) list = list.where(isHotel).toList();
    if (homestay && !hotel && list.any((p) => p.name.toLowerCase().contains('homestay'))) {
      list = list.where((p) => !isHotel(p)).toList();
    }
  }
  // "Tour Đảo Bé" là tên một tour, không phải mọi tour ở Đảo Bé.
  if (category == 'tour' && small == true && !q.either('lặn|câu cá', 'snorkel|snorkeling|dive|diving|fishing')) {
    final named = list.where((p) => p.name.contains('Đảo Bé')).toList();
    if (named.isNotEmpty) list = named;
  }
  final wanted = [for (final w in _wants[category] ?? const <_Want>[]) if (q.either(w.vi, w.en)) w];
  final missing = <String>[];
  for (final w in wanted) {
    final match = list.where((p) => _mentions(p, w.text)).toList();
    if (match.isEmpty) {
      missing.add(say(w.label, w.labelEn));
    } else {
      list = match;
    }
  }
  final meal = category == 'eat' ? _mealTime(q) : null;
  if (meal != null) {
    final open = list.where((p) => _openAt(p, meal)).toList();
    if (open.isEmpty) {
      missing.add(meal < 600 ? say('mở cửa buổi sáng sớm', 'open early in the morning') : say('mở cửa lúc đó', 'open at that time'));
    } else {
      list = open;
    }
  }
  if (under != null) list = list.where((p) => !p.hasPrice || (p.minPrice ?? 0) <= under).toList();
  return (list: list, wanted: wanted, missing: missing, meal: meal);
}

/// Một dòng ngắn, dùng khi câu trả lời có nhiều mục.
String placeLine(Place p) {
  final facts = [
    p.hasPrice ? p.shownPrice : say('chưa có giá', 'no price yet'),
    if (p.hasPhone) '${say('ĐT', 'phone')} ${p.phone}',
    if (p.availability == Availability.full) availabilityText(p.availability!, p.category).toLowerCase(),
  ];
  return '• ${p.shownName}: ${facts.join(', ')}';
}

/// Danh sách cơ sở theo đúng điều khách nêu: đảo nào, có bể bơi, bán ốc, giá thấp nhất...
/// [on] là đảo cuộc trò chuyện đang nói tới, khi câu này không nhắc lại.
Reply placesReply(String category, Question q, {bool? on}) {
  final small = on ?? islandIn(q);
  final hotel = q.either('khách sạn', 'hotel|hotels'), homestay = q.either('homestay|homestays', 'homestay|homestays');
  final drinks = q.either('cà phê|cafe|cafê|trà sữa|sinh tố|quán nước', 'coffee|cafe|cafes|bubble tea|smoothie');
  final (noun, about) = switch (category) {
    'stay' => (hotel && !homestay ? say('khách sạn', 'hotels') : say('nơi ở', 'stays'), say('chỗ ở', 'places to stay')),
    'eat' => (drinks ? say('quán', 'places') : say('quán ăn', 'places to eat'), say('quán ăn', 'places to eat')),
    'bike' => (say('chỗ thuê xe', 'rentals'), say('thuê xe máy', 'motorbike rental')),
    _ => ('tour', 'tour'),
  };
  final follow = AppLanguage.english
      ? switch (category) {
          'stay' when small == true => const ['How do I get to Đảo Bé?', 'Cheapest room', 'Weather today'],
          'eat' when small == true => const ['Places to eat on the main island', 'What dishes should I try?'],
          'stay' => const ['Places to stay on Đảo Bé', 'Cheapest room', 'Where can I rent a motorbike?'],
          'eat' => const ['What dishes should I try?', 'What should I buy to take home?', 'Where can I rent a motorbike?'],
          'bike' => const ['Where can I get gas?', 'How far around the island?', 'Do I need a driving licence?'],
          _ => const ['How do I get to Đảo Bé?', 'When is the best season?'],
        }
      : switch (category) {
          'stay' when small == true => const ['Đi Đảo Bé bằng gì?', 'Phòng rẻ nhất', 'Thời tiết hôm nay'],
          'eat' when small == true => const ['Quán ăn trên Đảo Lớn', 'Nên thử món gì?'],
          'stay' => const ['Chỗ ở trên Đảo Bé', 'Phòng rẻ nhất', 'Thuê xe máy ở đâu?'],
          'eat' => const ['Nên thử món gì?', 'Đặc sản nào nên mua?', 'Thuê xe máy ở đâu?'],
          'bike' => const ['Đổ xăng ở đâu?', 'Đi vòng đảo bao xa?', 'Có cần bằng lái không?'],
          _ => const ['Đi Đảo Bé bằng gì?', 'Mùa nào đẹp nhất?'],
        };

  final found = findPlaces(category, q, small: small);
  var list = found.list;
  final (wanted, missing, meal) = (found.wanted, found.missing, found.meal);
  final cheap = q.either('rẻ|rẻ nhất|giá rẻ|giá mềm|bình dân|tiết kiệm|giá thấp', 'cheap|cheapest|budget|affordable|inexpensive');
  final asksPrice = cheap || q.either('giá|bao nhiêu|bao nhiêu tiền|chi phí', 'price|prices|how much|cost|costs');
  final order = {for (final (i, p) in list.indexed) p.id: i};
  list.sort((a, b) {
    if (cheap || asksPrice) {
      final byPrice = comparePrice(a, b);
      if (byPrice != 0) return byPrice;
    }
    final byPhone = (a.hasPhone ? 0 : 1) - (b.hasPhone ? 0 : 1);
    return byPhone != 0 ? byPhone : order[a.id]! - order[b.id]!;
  });
  if (list.isEmpty) {
    return Reply(
        small == true
            ? say('App chưa có $noun nào trên Đảo Bé. Bạn hỏi nơi bạn ở hoặc người đón ở bến để được giới thiệu.',
                'The app has no $noun on Đảo Bé yet. Ask the place where you are staying or the people at the pier.')
            : say('App chưa có $noun nào như bạn hỏi. Bạn xem danh sách đầy đủ, hoặc hỏi nơi bạn ở để được giới thiệu.',
                'The app has no $noun like that yet. See the full list, or ask the place where you are staying.'),
        route: listRoute(category, small == true ? null : small), followUps: follow, about: about);
  }
  // Hỏi giá thì chỉ kể nơi có giá.
  final noPrice = (cheap || asksPrice) && list.any((p) => p.hasPrice) ? list.where((p) => !p.hasPrice).length : 0;
  if (noPrice > 0) list = list.where((p) => p.hasPrice).toList();
  final shown = list.take(5).toList();
  final where = small == null || category == 'bike' ? '' : say(small ? ' trên Đảo Bé' : ' trên Đảo Lớn', small ? ' on Đảo Bé' : ' on the main island');
  final what = [for (final w in wanted) if (!missing.contains(say(w.label, w.labelEn))) say(w.label, w.labelEn)].join(', ');
  final String lead;
  final priced = shown.where((p) => p.hasPrice).toList();
  if (missing.isNotEmpty) {
    lead = say('Mình chưa thấy $noun nào$where ghi là ${missing.join(', ')}. Bạn xem các nơi này:',
        'I do not see any $noun$where listed ${missing.join(', ')}. You can look at these:');
  } else if (cheap && priced.isNotEmpty) {
    lead = say('Giá thấp nhất ghi trong app là ${priced.first.shownPrice}, ở ${priced.first.shownName}.',
        'The lowest price in the app is ${priced.first.shownPrice}, at ${priced.first.shownName}.');
  } else if (asksPrice && priced.isNotEmpty) {
    final unit = priced.first.priceUnit;
    final same = [for (final p in priced) if (p.priceUnit == unit) priceRangeOf(p.priceRange)].nonNulls.toList();
    final low = same.map((r) => r.low).reduce((a, b) => a < b ? a : b), high = same.map((r) => r.high).reduce((a, b) => a > b ? a : b);
    String dots(int n) => '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
    final range = shownPrice('${low == high ? '' : '${dots(low)} – '}${dots(high)}đ / $unit');
    lead = where.isEmpty ? say('Giá ghi trong app: $range.', 'Prices in the app: $range.') : say('Giá $noun$where ghi trong app: $range.', 'Prices$where in the app: $range.');
  } else {
    lead = say('${noun[0].toUpperCase()}${noun.substring(1)}$where${what.isNotEmpty ? ' $what' : meal != null && missing.isEmpty ? ' mở cửa lúc đó' : ' có trong app'}:',
        '${noun[0].toUpperCase()}${noun.substring(1)}$where${what.isNotEmpty ? ' $what' : meal != null && missing.isEmpty ? ' open at that time' : ' in the app'}:');
  }
  final rest = list.length - shown.length;
  return Reply(
    '$lead\n\n${shown.map((p) => _line(p, hours: meal != null)).join('\n')}'
    '${rest > 0 ? '\n\n${say('Còn $rest nơi nữa trong danh sách.', '$rest more in the full list.')}' : ''}'
    '${noPrice > 0 ? '\n\n${say('Còn $noPrice nơi chưa có giá trong app, bạn gọi hỏi thêm.', '$noPrice more without a price in the app yet, please ask them.')}' : ''}',
    note: _askPrice,
    route: listRoute(category, small),
    more: [if (listOnMap(category, category == 'bike' || category == 'tour' ? null : small) case final m?) m, if (category == 'stay') '/trip/edit'],
    calls: [if (shown.length == 1 && shown.single.hasPhone) (label: say('Gọi ${shown.single.phone}', 'Call ${shown.single.phone}'), phone: shown.single.phone)],
    followUps: follow,
    about: about,
  );
}

/// Tiệm thuốc, cây xăng đang có trong app, nơi có số điện thoại đứng trước.
List<Place> utilityPlaces(String category) => [
      for (final phone in const [true, false])
        ...allPlaces.where((p) => p.category == category && p.hasPhone == phone && p.availability != Availability.closed),
    ];

/// Kể các tiệm thuốc hoặc cây xăng: tên, khu vực, số điện thoại, giờ mở cửa.
Reply utilityReply(String category, String lead, {String? note, List<String> followUps = const []}) {
  final list = utilityPlaces(category), shown = list.take(5).toList();
  final point = list.length == 1 ? pointOf(list.single.id) : null;
  return Reply(
    '$lead\n\n${shown.map((p) => _line(p, hours: true)).join('\n')}',
    note: note,
    route: point == null ? '/map?layer=$category' : '/map?point=${point.id}',
    calls: [if (shown.length == 1 && shown.single.hasPhone) (label: say('Gọi ${shown.single.phone}', 'Call ${shown.single.phone}'), phone: shown.single.phone)],
    followUps: followUps,
  );
}

/// Đổ xăng ở đâu. App chỉ có cây xăng ghim sẵn thì tả chỗ, có thêm nơi khác thì kể ra.
Reply fuelReply() {
  final follow = [say('Thuê xe máy ở đâu?', 'Where can I rent a motorbike?')];
  final list = utilityPlaces('fuel');
  if (list.length > 1 || list.any((p) => p.hasPhone || p.hasHours || p.availability != null)) {
    return utilityReply('fuel', say('Trạm xăng có trong app:', 'Fuel stations in the app:'),
        note: say('Nên đổ đủ xăng trước khi đi vòng đảo.', 'Fill up before you ride around the island.'), followUps: follow);
  }
  return Reply(
    say('Có cây xăng trên Đảo Lớn, cạnh ngã ba phía đông bắc núi Hòn Vung. Nên đổ đủ xăng trước khi đi vòng đảo.',
        'There is a fuel station on the main island, by the junction northeast of Hòn Vung mountain. Fill up before you ride around the island.'),
    route: '/map?point=util_fuel',
    followUps: follow,
  );
}

// ---------------------------------------------------------------------------
// Một cơ sở khách gọi tên

/// Chữ chung, không đủ để biết khách nói cơ sở nào.
final _generic = {
  for (final w in 'homestay hotel khách sạn nhà hàng quán ốc cơm trà sữa sinh tố cho thuê xe điện máy tham quan đảo bé lớn lý sơn tour nửa '
          'cây xăng trạm dầu tiệm hiệu quầy thuốc tây cửa gas station pharmacy drugstore '
          'ngày lặn bình hơi ngắm san hô vòng quanh câu cá hoàng hôn hostel bungalow ly son nghỉ phòng cô chị bà anh ông'
      .split(' '))
    w,
};

/// Cơ sở khách gọi tên: "Long Hiền", "cô Thuần". Null khi chỉ nói chung chung.
Place? placeNamed(Question q) {
  Place? best;
  var length = 0;
  for (final p in allPlaces) {
    for (final name in {p.name, p.shownName}) {
      final all = name.toLowerCase().split(RegExp(r'[^0-9a-zà-ỹđ]+')).where((w) => w.isNotEmpty).toList();
      final own = all.where((w) => !_generic.contains(w)).toList();
      if (own.isEmpty) continue;
      // Tên riêng một chữ ("Tư", "Hai") phải đi kèm chữ đứng trước nó.
      final key = own.length == 1 && own.single.length < 5
          ? all.skip(all.indexOf(own.single) - 1 < 0 ? 0 : all.indexOf(own.single) - 1).take(2).join(' ')
          : own.join(' ');
      if (key.length > length && (q.find(key, loose: true) != null || q.hasEn(foldVi(key)))) {
        best = p;
        length = key.length;
      }
    }
  }
  return best;
}

Reply placeReply(Place p, Question q) {
  final name = p.shownName;
  final a = p.availability;
  final phone = q.either('số điện thoại|điện thoại|liên hệ|gọi|số|zalo|hotline', 'phone|phone number|number|contact|call');
  final hours = q.either('mở cửa|đóng cửa|mấy giờ|giờ|còn mở', 'open|close|closed|opening hours|hours|what time');
  final price = q.either('giá|bao nhiêu|bao nhiêu tiền|tiền', 'price|prices|how much|cost');
  final missing = say('chưa có trong app', 'not in the app yet');
  // "Pearl có hồ bơi không": đọc trong phần giới thiệu của nơi đó.
  final features = [for (final w in _wants[p.category] ?? const <_Want>[]) if (q.either(w.vi, w.en) && !(p.category == 'eat' && w.vi.startsWith('hải sản'))) w];
  final lead = features.isEmpty
      ? (phone || hours || price || p.description.isEmpty ? '' : '${p.shownDescription}\n\n')
      : '${features.map((w) => _mentions(p, w.text) ? say('Có, nơi này ghi là ${w.label}.', 'Yes, it is listed ${w.labelEn}.') : say('App chưa ghi nơi này ${w.label}, bạn gọi hỏi giúp nhé.', 'The app does not say if it is ${w.labelEn}, so please ask them.')).join(' ')}\n\n';
  final facts = <(bool, String)>[
    (phone, '${say('Điện thoại', 'Phone')}: ${p.hasPhone ? p.phone : missing}'),
    if (!p.isUtility) (price, '${say('Giá tham khảo', 'Guide price')}: ${p.hasPrice ? p.shownPrice : missing}'),
    (hours, '${say('Giờ', 'Hours')}: ${p.hasHours ? p.shownHours : missing}'),
    (false, '${say('Địa chỉ', 'Address')}: ${p.shownAddress}'),
  ];
  // Điều khách hỏi đứng đầu.
  final ordered = [...facts.where((f) => f.$1), ...facts.where((f) => !f.$1)];
  return Reply(
    '$lead$name${a == null ? '' : ' (${availabilityText(a, p.category).toLowerCase()})'}:\n\n${ordered.map((f) => '• ${f.$2}').join('\n')}',
    note: say('Nên gọi hỏi lại trước khi đến.', 'Please call to check before you go.'),
    route: '/place/${p.id}',
    more: [if (pointOf(p.id) case final pin?) '/map?point=${pin.id}', if (p.category == 'stay') '/trip/edit'],
    calls: [if (p.hasPhone) (label: say('Gọi ${p.phone}', 'Call ${p.phone}'), phone: p.phone)],
    followUps: AppLanguage.english
        ? [switch (p.category) { 'stay' => 'Places to stay', 'eat' => 'Places to eat', 'bike' => 'Motorbike rental', 'pharmacy' => 'Emergency numbers', 'fuel' => 'Where can I rent a motorbike?', _ => 'Đảo Bé tour' }, 'Ferry times today']
        : [switch (p.category) { 'stay' => 'Chỗ ở khác', 'eat' => 'Quán ăn khác', 'bike' => 'Chỗ thuê xe khác', 'pharmacy' => 'Số khẩn cấp', 'fuel' => 'Thuê xe máy ở đâu?', _ => 'Tour khác' }, 'Lịch tàu hôm nay'],
    about: name,
  );
}

// ---------------------------------------------------------------------------
// Nơi có tên trên đảo, đường đi, khoảng cách

/// Một nơi khách nhắc tới, với chỗ đứng trong câu.
class Geo {
  final String id;
  final Sight? sight;
  final MapPoint? point;
  final int at, length;
  const Geo(this.id, this.sight, this.point, {this.at = 0, this.length = 0});

  LatLng? get position => point?.position;
  String get name => (sight?.shownName ?? point!.shownName).split(' (').first;
  bool get onSmallIsland => point?.needsBoat ?? sight?.group == SightGroup.smallIsland;
}

/// Tên gọi thường ngày của các nơi không phải điểm tham quan. (tiếng Việt, tiếng Anh)
const _pointNames = {
  'shop_market': ('chợ|chợ huyện|chợ lý sơn', 'market'),
  'util_post': ('bưu điện|vnpost', 'post office'),
  'util_fuel': ('cây xăng|trạm xăng|cửa hàng xăng', 'gas station|petrol station'),
  'health_center': ('bệnh viện|trung tâm y tế|trạm y tế|trạm xá|quân dân y|phòng khám', 'hospital|medical center|clinic'),
  'util_police': ('đồn công an|trụ sở công an|công an', 'police station|police'),
  'util_parking_thoiloi': ('bãi đỗ xe thới lới|bãi xe thới lới|đậu xe thới lới', 'thoi loi parking'),
  'port_daobe': ('cầu tàu đảo bé|bến đảo bé|cảng đảo bé', 'dao be pier'),
  'sight_cang': ('cảng bến đình|bến đình|cảng lý sơn|cảng|bến cảng|bến tàu', 'ben dinh|ben dinh port|port|harbor|harbour|pier'),
};

/// Cách gọi chỉ cảnh hoặc thời điểm, không phải tên riêng của một nơi.
const _notNames = {'bình minh', 'mặt trời mọc', 'sunrise', 'bãi tắm', 'lặn biển', 'diving', 'khảo cổ', 'Dinh Bà'};
const _extraNames = {
  'sight_tovo': 'tò vò|to vo|to vo gate',
  'sight_thoiloi': 'thới lới|đỉnh thới lới|núi thới lới|đỉnh núi lửa|lên núi lửa|thoi loi|thoi loi peak|to the volcano|the volcano',
  'sight_daobe': 'đảo bé|đảo nhỏ|dao be|small island',
  'sight_chuahang': 'chùa hang|chua hang|cave pagoda',
  'sight_hangcau': 'hang câu|hang cau',
  'sight_toi': 'ruộng tỏi|đồng tỏi|cánh đồng tỏi|vườn tỏi|garlic fields|garlic field',
  'sight_giengtien': 'giếng tiền|gieng tien',
  'sight_amlinhtu': 'âm linh tự|am linh tu',
  'sight_nhatrungbay': 'nhà trưng bày|bảo tàng|museum',
};

String _namesOf(Sight s) => {
      if (_extraNames[s.id] case final e?) ...e.split('|'),
      s.name.toLowerCase(),
      s.name.toLowerCase().replaceFirst(RegExp('^(núi|mộ và nhà thờ|mộ và đền thờ) '), ''),
      foldVi(s.english.name.split(' (').first),
      for (final a in s.aliases)
        if (!_notNames.contains(a)) a,
    }.join('|');

/// Các nơi khách gọi tên, theo thứ tự trong câu.
List<Geo> geosIn(Question q) {
  final pins = {for (final p in mapPoints) p.id: p};
  final hits = <(String, Hit)>[];
  void look(String id, String vi, String en) {
    final hit = q.find(vi, loose: true) ?? (AppLanguage.english ? q.find(en, english: true) : null);
    if (hit != null) hits.add((id, hit));
  }

  for (final s in sights) {
    final names = _namesOf(s);
    look(s.id, names, names);
  }
  for (final e in _pointNames.entries) {
    if (pins.containsKey(e.key)) look(e.key, e.value.$1, e.value.$2);
  }
  for (final p in mapPoints) {
    if (sightById(p.id) == null && !_pointNames.containsKey(p.id) && placeOf(p) == null) look(p.id, p.name, foldVi(p.shownName));
  }
  hits.sort((a, b) => b.$2.length - a.$2.length);
  final used = <int>{};
  final out = <Geo>[];
  for (final (id, h) in hits) {
    final span = [for (var i = 0; i < h.count; i++) h.at + i];
    if (span.any(used.contains) || out.any((g) => g.id == id)) continue;
    used.addAll(span);
    out.add(Geo(id, sightById(id), pins[id], at: h.at, length: h.length));
  }
  return out..sort((a, b) => a.at - b.at);
}

String _km(double m) => m < 1000 ? '${(m / 50).round() * 50} m' : formatMeters(m);

String _minutes(Duration d) {
  final m = d.inSeconds / 60;
  return '${m < 1 ? 1 : m.round()} ${say('phút', 'min')}';
}

/// Đường đi thật theo mạng đường trên đảo.
IslandRoute? _route(Geo a, Geo b) =>
    a.position == null || b.position == null || a.onSmallIsland != b.onSmallIsland ? null : OfflineRouter.findRoute(a.position!, b.position!);

Geo get _port => Geo('sight_cang', null, mapPoints.where((p) => p.id == 'sight_cang').firstOrNull);

/// "Từ A tới B bao xa".
Reply distanceReply(Geo a, Geo b) {
  final follow = AppLanguage.english ? const ['Where can I rent a motorbike?', 'What should I see on the island?'] : const ['Thuê xe máy ở đâu?', 'Đi đâu trên đảo?'];
  if (a.onSmallIsland != b.onSmallIsland) {
    return Reply(
        say('${a.name} và ${b.name} nằm ở hai đảo khác nhau, phải đi ca nô. Ca nô đi từ cảng Bến Đình.',
            '${a.name} and ${b.name} are on two different islands, so you need a boat. Boats leave from Bến Đình port.'),
        route: '/sight/sight_daobe', followUps: follow, about: b.name);
  }
  final r = _route(a, b);
  if (r == null) {
    final unknown = a.position == null ? a : b;
    return Reply(
        say('Mình chưa có vị trí chính xác của ${unknown.name} trên bản đồ, nên chưa tính được đường đi.'
                '${unknown.sight == null ? '' : ' Nơi này ở: ${unknown.sight!.shownArea}.'}',
            'I do not have the exact position of ${unknown.name} on the map yet, so I cannot work out the way.'
                '${unknown.sight == null ? '' : ' It is here: ${unknown.sight!.shownArea}.'}'),
        route: unknown.sight == null ? '/map' : '/sight/${unknown.id}', followUps: follow, about: unknown.name);
  }
  final walk = OfflineRouter.findRoute(a.position!, b.position!, mode: TravelMode.walk);
  return Reply(
    say('Từ ${a.name} tới ${b.name} khoảng ${_km(r.meters)} theo đường trên đảo, xe máy chạy chừng ${_minutes(r.time)}'
            '${walk != null && walk.meters < 2500 ? ', đi bộ chừng ${_minutes(walk.time)}' : ''}.',
        'It is about ${_km(r.meters)} by road from ${a.name} to ${b.name}, around ${_minutes(r.time)} by motorbike'
            '${walk != null && walk.meters < 2500 ? ' or ${_minutes(walk.time)} on foot' : ''}.'),
    note: r.walkAtEnd > 60 ? say('Đoạn cuối phải xuống xe đi bộ chừng ${_km(r.walkAtEnd)}.', 'You walk the last ${_km(r.walkAtEnd)} or so.') : null,
    route: '/map?point=${b.id}', followUps: follow, about: b.name, asked: say('bao xa', 'how far'),
  );
}

/// "Đường tới X".
Reply wayReply(Geo to) {
  if (to.id == 'sight_daobe' || to.id == 'port_daobe') return daoBeReply();
  if (to.position == null) return distanceReply(_port, to);
  final r = to.id == 'sight_cang' ? null : _route(_port, to);
  return Reply(
    '${r == null ? say('${to.name} có trên bản đồ của app.', '${to.name} is on the map in the app.') : say('Từ cảng Bến Đình tới ${to.name} khoảng ${_km(r.meters)}, xe máy chạy chừng ${_minutes(r.time)}.', 'From Bến Đình port to ${to.name} it is about ${_km(r.meters)}, around ${_minutes(r.time)} by motorbike.')} '
    '${say('Bấm nút bên dưới rồi chọn "Chỉ đường", bản đồ dẫn từ chỗ bạn đang đứng, mất mạng vẫn dùng được.', 'Tap the button below and choose "Directions". The map guides you from where you are and also works offline.')}',
    note: to.sight?.shownNotice,
    route: '/map?point=${to.id}',
    calls: [if (to.id == 'health_center') call115(), if (to.id == 'health_center') callHealth()],
    followUps: AppLanguage.english ? const ['Where can I rent a motorbike?', 'Where can I get gas?'] : const ['Thuê xe máy ở đâu?', 'Đổ xăng ở đâu?'],
    about: to.name,
    asked: say('đường đi thế nào', 'how do I get to'),
  );
}

/// Chợ, bưu điện, cây xăng, bệnh viện...
Reply pointReply(Geo g) {
  final p = g.point!;
  final phone = p.phone.isNotEmpty ? p.phone : '';
  return Reply(
    '${p.shownName}: ${p.shownDescription.replaceFirst(RegExp(r' (Tên ghi theo|The name is from|Name from) OpenStreetMap\.'), '')}'
    '${p.hours.isEmpty ? '' : '\n\n${say('Giờ mở cửa', 'Hours')}: ${p.shownHours}'}'
    '${phone.isEmpty ? '' : '\n\n${say('Điện thoại', 'Phone')}: $phone'}'
    '${p.id == 'shop_market' ? '\n\n${say('Chợ bán hải sản tươi, rau, tỏi, hành. Nên đi sáng sớm và hỏi người dân giờ họp chợ.', 'It sells fresh seafood, vegetables, garlic and shallots. Go early and ask local people about the hours.')}' : ''}',
    route: '/map?point=${p.id}',
    calls: [
      if (p.id == 'health_center') call115(),
      if (phone.isNotEmpty) (label: say('Gọi $phone', 'Call $phone'), phone: phone),
    ],
    followUps: AppLanguage.english ? const ['Where can I rent a motorbike?', 'What should I see on the island?'] : const ['Thuê xe máy ở đâu?', 'Đi đâu trên đảo?'],
    about: g.name,
  );
}

/// Giá vé ca nô đi lẻ. App chưa có thì nói thẳng, không lấy giá tour thay vào.
String boatFareText({int? people}) {
  final fare = priceRangeOf(boatFare);
  if (fare == null) {
    return say('App chưa có giá vé ca nô đi lẻ. Bạn hỏi ở bến hoặc gọi cảng Bến Đình.',
        'The app does not have the fare for the boat alone yet. Ask at the pier or call Bến Đình port.');
  }
  final n = people ?? 1, back = priceRangeOf(boatReturnFare) ?? (low: fare.low * 2, high: fare.high * 2);
  return say('Vé ca nô ${vndRange(fare.low, fare.high)} một người một lượt. Khứ hồi${n > 1 ? ' $n người' : ''}: ${vndRange(back.low * n, back.high * n)}.',
      'The boat is ${vndRange(fare.low, fare.high)} per person one way. Return${n > 1 ? ' for $n people' : ''}: ${vndRange(back.low * n, back.high * n)}.');
}

/// Giá tour nửa ngày, nói rõ là giá trọn gói. Null khi app không có tour này.
String? dayTourText({bool overnight = false}) {
  final tour = placeById('t1');
  if (tour == null || !tour.hasPrice) return null;
  return say(
          '${tour.shownName} ${tour.shownPrice} là giá tour: gồm ca nô khứ hồi và đi chơi, về trong ngày.',
          '${tour.shownName}, ${tour.shownPrice}, is a tour price: it includes the boat both ways and activities, and returns the same day.') +
      (overnight ? say(' Ngủ lại thì hỏi vé ca nô riêng.', ' If you stay the night, ask for the boat ticket alone.') : '');
}

/// Bến đi, thời gian đi và giờ ca nô.
String get boatWayText => say(
    'Sang Đảo Bé bằng ca nô, đi từ cảng Bến Đình trên Đảo Lớn, khoảng 30 phút. ${boatTimesText == null ? '' : '$boatTimesText '}Giờ ca nô thay đổi theo mùa và thời tiết, hỏi ở bến từ hôm trước.',
    'You get to Đảo Bé by speedboat from Bến Đình port on the main island, in about 30 minutes. ${boatTimesText == null ? '' : '$boatTimesText '}Boat times change with the season and weather, so ask at the pier the day before.');

/// Sang Đảo Bé bằng gì, bao nhiêu tiền.
Reply daoBeReply({bool price = false}) {
  final tour = dayTourText();
  // Quản trị chưa nhập giá, giờ thì kể con số báo ghi, nói rõ nguồn.
  final heard = priceRangeOf(boatFare) != null || boatTimesText != null
      ? null
      : say('VnExpress (7/2026) ghi vé khoảng 80.000–100.000đ khứ hồi. Ca nô ra từ 7 giờ đến khoảng 11 giờ 20, về từ 10 giờ đến 14 giờ 20. Bạn hỏi lại ở bến.',
          'VnExpress (July 2026) says about 80,000–100,000 VND return. Boats go out from 7:00 to about 11:20 and come back from 10:00 to 14:20. Please check at the pier.');
  return Reply(
    [if (price) boatFareText(), if (price && heard != null) heard, if (price && tour != null) tour, boatWayText, if (!price && heard != null) heard, if (!price) boatFareText(), if (!price && tour != null) tour].join('\n\n'),
    note: say('Biển động thì ca nô nghỉ. Nhớ hỏi giờ ca nô về và mang tiền mặt.', 'Boats stop when the sea is rough. Ask what time the boats go back, and bring cash.'),
    route: '/sight/sight_daobe',
    more: ['/map?point=sight_cang', listRoute('stay', true)],
    calls: [callIslandPort()],
    followUps: AppLanguage.english ? const ['Đảo Bé tour', 'Places to stay on Đảo Bé', 'Weather today'] : const ['Tour Đảo Bé', 'Chỗ ở trên Đảo Bé', 'Thời tiết hôm nay'],
    about: 'Đảo Bé',
    asked: say('đường đi thế nào', 'how do I get to'),
  );
}

// ---------------------------------------------------------------------------
// Một điểm tham quan và điều khách muốn biết

enum Aspect { size, history, legend, nature, see, when, open, fee, climb, where, way, far, swim, road }

const _aspects = <Aspect, ({String vi, String en, String ask, String askEn})>{
  Aspect.size: (
    vi: 'cao|rộng|dài|sâu|bao nhiêu mét|mấy mét|diện tích|bao lớn|to cỡ nào|lớn cỡ nào',
    en: 'how tall|how high|how big|how deep|how long|how wide|height|size|tall|high',
    ask: 'cao bao nhiêu',
    askEn: 'how high'
  ),
  Aspect.history: (
    vi: 'lịch sử|năm nào|xây|xây dựng|khi nào xây|bao nhiêu tuổi|bao nhiêu năm|ai xây|có từ|từ bao giờ|nguồn gốc|thế kỷ|thờ ai|thờ gì|là ai|trông coi',
    en: 'history|how old|when was|who built|built|century|who is|who was|worship',
    ask: 'lịch sử',
    askEn: 'history'
  ),
  Aspect.legend: (
    vi: 'sự tích|truyền thuyết|huyền thoại|chuyện|câu chuyện|văn hóa|linh thiêng|cúng|lễ',
    en: 'legend|legends|story|myth|culture|folk',
    ask: 'truyền thuyết',
    askEn: 'legend'
  ),
  Aspect.nature: (
    vi: 'hình thành|vì sao|tại sao|do đâu|tạo nên|tạo thành|địa chất|đá gì',
    en: 'how was it formed|formed|geology|why',
    ask: 'hình thành thế nào',
    askEn: 'how was it formed'
  ),
  Aspect.see: (
    vi: 'có gì|chơi gì|xem gì|đặc biệt|có đẹp|đẹp không|làm gì|nổi bật|thú vị',
    en: 'what to see|what is there|what can i see|what to do|special|worth',
    ask: 'có gì',
    askEn: 'what to see'
  ),
  Aspect.when: (
    vi: 'khi nào|lúc nào|thời điểm|buổi nào|mấy giờ đẹp|mùa nào|giờ nào',
    en: 'best time|when should|when to|what time should',
    ask: 'nên đi lúc nào',
    askEn: 'best time'
  ),
  Aspect.open: (
    vi: 'mở cửa|đóng cửa|giờ mở|giờ đóng|mấy giờ',
    en: 'open|opening hours|close|closed|hours',
    ask: 'mở cửa mấy giờ',
    askEn: 'opening hours'
  ),
  Aspect.fee: (
    vi: 'vé|giá vé|mất tiền|tốn tiền|thu phí|miễn phí|bao nhiêu tiền|phí|giá',
    en: 'fee|entrance fee|ticket|tickets|free|how much|cost|price',
    ask: 'giá vé vào',
    askEn: 'entrance fee'
  ),
  Aspect.climb: (
    vi: 'leo|leo lên|trèo|lên được|được lên|lên đỉnh|lên miệng|lên trên|cấm|nguy hiểm|an toàn|cấm leo|cấm lên|sao cấm|tại sao cấm|vì sao cấm|đóng cửa rồi|tạm đóng',
    en: 'climb|go up|walk up|dangerous|safe|hike|allowed',
    ask: 'leo lên được không',
    askEn: 'can I climb'
  ),
  Aspect.where: (
    vi: 'ở đâu|chỗ nào|vị trí|nằm ở|khu nào|thôn nào|làng nào|địa chỉ',
    en: 'where|where is|location|address',
    ask: 'ở đâu',
    askEn: 'where is'
  ),
  Aspect.way: (
    vi: 'đường đến|đường tới|đường đi|đường ra|đường lên|chỉ đường|dẫn đường|đi thế nào|đi như thế nào|đi sao|đi kiểu gì|đi bằng gì|'
        'kiểu gì|cách nào|bằng cách nào|bằng gì|làm sao tới|làm sao đến|làm sao để tới|làm sao để đến|làm sao ra|tới bằng cách nào|đi đường nào',
    en: 'how do i get to|how to get to|how can i get to|directions|way to|get there|navigate to',
    ask: 'đường đi thế nào',
    askEn: 'how do I get to'
  ),
  Aspect.far: (
    vi: 'bao xa|cách|cách bao xa|mấy km|bao nhiêu km|mấy cây|mấy cây số|xa không|khoảng cách|gần không',
    en: 'how far|distance|far from',
    ask: 'bao xa',
    askEn: 'how far'
  ),
  Aspect.road: (
    vi: 'dốc|dốc không|có dốc|khó đi|dễ đi|đi xe máy|bằng xe máy|chạy xe|xe máy lên|chạy lên|đi bộ lên|đi bộ',
    en: 'steep|road|by motorbike|ride up|drive up|walk to|on foot',
    ask: 'đường có khó đi không',
    askEn: 'is the road steep'
  ),
  Aspect.swim: (vi: 'tắm|bơi|tắm biển', en: 'swim|swimming', ask: 'tắm được không', askEn: 'can I swim'),
};

/// Điều khách muốn biết, theo cụm từ dài nhất trong câu.
({Aspect aspect, int length})? aspectIn(Question q) {
  if (q.either('dốc|có dốc|khó đi|dễ đi|đường xấu', 'steep|hard to ride')) return (aspect: Aspect.road, length: 2);
  Aspect? best;
  var length = 0;
  for (final e in _aspects.entries) {
    final hit = q.find(e.value.vi, loose: true) ?? (AppLanguage.english ? q.find(e.value.en, english: true) : null);
    if (hit != null && hit.length > length) {
      best = e.key;
      length = hit.length;
    }
  }
  return best == null ? null : (aspect: best, length: length);
}

Reply sightReply(Sight s, Aspect? aspect) {
  final name = s.shownName.split(' (').first;
  final geo = Geo(s.id, s, mapPoints.where((p) => p.id == s.id).firstOrNull);
  String? part(SightTopic t) => switch (s.sections.where((x) => x.topic == t).firstOrNull) {
        final x? => x.shownParagraphs.join('\n\n'),
        null => null,
      };
  String low(String t) => t[0].toLowerCase() + t.substring(1);
  String bullets(Iterable<String> l) => l.map((t) => '• $t').join('\n');
  final notice = s.shownNotice;
  final whole = [
    s.shownIntro,
    if (s.shownBestTime case final t?) say('Nên đến lúc: ${low(t)}.', 'Best time: ${low(t)}.'),
    if (s.shownTips.isNotEmpty) bullets(s.shownTips),
  ].join('\n\n');
  String unknown(String vi, String en) => say('Mình chưa có $vi của $name.', 'I do not have $en for $name yet.');
  final ask = s.shownTips.where((t) => RegExp('hỏi|ask', caseSensitive: false).hasMatch(t)).join(' ');

  var showNotice = true;
  final body = switch (aspect) {
    null => whole,
    Aspect.size => switch ([for (final f in s.shownFacts) if (RegExp(r'\d+ ?(m|km|ha|hectares?|tầng|m²|km²)(?![a-zà-ỹ])').hasMatch(f)) f]) {
        [] => '${unknown('số đo', 'the size')}\n\n${s.shownIntro}',
        final f => '$name:\n\n${bullets(f)}',
      },
    Aspect.history => part(SightTopic.history) ?? part(SightTopic.nature) ?? '${unknown('phần lịch sử', 'the history')}\n\n$whole',
    Aspect.legend => part(SightTopic.culture) ?? part(SightTopic.history) ?? '${unknown('chuyện kể', 'a story')}\n\n$whole',
    Aspect.nature => part(SightTopic.nature) ?? part(SightTopic.history) ?? whole,
    Aspect.see => [s.shownIntro, if (part(SightTopic.see) case final p?) p, if (s.shownFacts.isNotEmpty && part(SightTopic.see) == null) bullets(s.shownFacts)].join('\n\n'),
    Aspect.when => s.shownBestTime == null
        ? '${unknown('giờ đẹp nhất', 'the best time')} ${say('Sáng sớm hoặc chiều muộn thường mát hơn.', 'Early morning or late afternoon is usually cooler.')}'
        : say('Nên đến $name lúc: ${low(s.shownBestTime!)}.', 'Best time for $name: ${low(s.shownBestTime!)}.'),
    Aspect.open => '${unknown('giờ mở cửa', 'the opening hours')} ${ask.isEmpty ? say('Bạn hỏi nơi đang ở trước khi đi.', 'Ask the place where you are staying before you go.') : ask}',
    Aspect.fee => '${say('Mình chưa có thông tin vé vào $name.', 'I do not have information about an entrance fee for $name.')} '
        '${say('Bạn hỏi người trông coi khi tới, và mang sẵn tiền mặt.', 'Ask the people in charge when you arrive, and bring cash.')}',
    Aspect.climb => notice ??
        '${say('App chưa ghi lệnh cấm nào ở $name. Bạn làm theo biển báo và người có trách nhiệm tại chỗ.', 'The app has no notice of a ban at $name. Follow the signs and the people in charge there.')}'
            '${s.shownTips.isEmpty ? '' : '\n\n${bullets(s.shownTips)}'}',
    Aspect.where => _whereIs(geo, s),
    Aspect.swim => [if (s.shownTips.isNotEmpty) '$name:\n\n${bullets(s.shownTips)}' else s.shownIntro, _swimRule].join('\n\n'),
    Aspect.road => [_whereIs(geo, s), if (s.shownTips.isNotEmpty) bullets(s.shownTips)].join('\n\n'),
    Aspect.way || Aspect.far => '',
  };
  if (aspect == Aspect.fee && s.id == 'sight_daobe') return daoBeReply(price: true);
  if (aspect == Aspect.way) return wayReply(geo);
  if (aspect == Aspect.far) return distanceReply(_port, geo);
  if (aspect == Aspect.climb && notice != null) showNotice = false;
  final near = geo.position == null ? null : _nearest(geo);
  return Reply(
    body,
    note: showNotice ? notice : null,
    route: '/sight/${s.id}',
    more: [..._onMap(s.id), if (s.id == 'sight_daobe') listRoute('stay', true)],
    followUps: AppLanguage.english
        ? [if (aspect != Aspect.way && geo.position != null) 'How do I get to $name?', if (near != null) near, 'What should I see on the island?']
        : [if (geo.position != null) 'Đường đến $name', if (near != null) near, 'Đi đâu trên đảo?'],
    about: name,
    asked: aspect == null ? null : say(_aspects[aspect]!.ask, _aspects[aspect]!.askEn),
  );
}

String get _swimRule => say('Chỉ tắm ở bãi có người, và hỏi người dân chỗ nào tắm được hôm đó. Không tắm khi sóng lớn.',
    'Only swim where other people are, and ask local people where it is safe that day. Do not swim in big waves.');

String _whereIs(Geo g, Sight s) {
  final r = _route(_port, g);
  return '${say('${g.name} ở: ${s.shownArea}.', '${g.name} is here: ${s.shownArea}.')}'
      '${r == null ? '' : say(' Từ cảng Bến Đình tới đó khoảng ${_km(r.meters)}, xe máy chừng ${_minutes(r.time)}.', ' From Bến Đình port it is about ${_km(r.meters)}, around ${_minutes(r.time)} by motorbike.')}';
}

/// Điểm tham quan gần nhất, để gợi ý câu hỏi tiếp.
String? _nearest(Geo g) {
  final others = [
    for (final p in mapPoints)
      if (p.category == 'sight' && p.id != g.id && p.needsBoat == g.onSmallIsland && p.id != 'sight_daobe' && sightById(p.id) != null)
        (p, metersBetween(g.position!, p.position)),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return others.isEmpty ? null : sightById(others.first.$1.id)!.shownName.split(' (').first;
}

// ---------------------------------------------------------------------------

/// Quãng đường một vòng qua các điểm chính trên Đảo Lớn, tính trên mạng đường thật.
Reply aroundIslandReply() {
  const stops = ['sight_cang', 'sight_chuahang', 'sight_hangcau', 'sight_thoiloi', 'sight_tovo', 'sight_cang'];
  final pins = {for (final p in mapPoints) p.id: p.position};
  var meters = 0.0, time = Duration.zero;
  for (var i = 1; i < stops.length; i++) {
    final a = pins[stops[i - 1]], b = pins[stops[i]];
    final r = a == null || b == null ? null : OfflineRouter.findRoute(a, b);
    if (r == null) continue;
    meters += r.meters;
    time += r.time;
  }
  final km = (meters / 1000).round(), minutes = (time.inMinutes / 5).round() * 5;
  return Reply(
    say('Một vòng từ cảng Bến Đình qua Chùa Hang, Hang Câu, Thới Lới, Tò Vò rồi về cảng dài khoảng $km km. Xe máy chạy liền chừng $minutes phút. '
            'Tính cả lúc dừng ngắm cảnh thì nên dành nửa ngày.',
        'A loop from Bến Đình port past Chùa Hang, Hang Câu, Thới Lới and Tò Vò and back is about $km km, around $minutes minutes of riding. '
            'With stops, set aside half a day.'),
    note: say('Đường lên Thới Lới dốc và cua gấp, nên chạy chậm.', 'The road up Thới Lới is steep with sharp turns, so ride slowly.'),
    route: '/map',
    followUps: AppLanguage.english ? const ['Where can I rent a motorbike?', 'Electric cart', 'Where can I get gas?'] : const ['Thuê xe máy ở đâu?', 'Có xe điện không?', 'Đổ xăng ở đâu?'],
    about: say('đi vòng đảo', 'around the island'),
  );
}

/// Từ chỉ nhắc tới bệnh viện, công an, chưa phải đang gặp chuyện.
const _onlyAsking = {'SOS', 'cấp cứu', 'bệnh viện', 'trạm y tế', 'công an', 'khẩn cấp', 'số khẩn cấp', 'biên phòng', 'bác sĩ', //
  'sos', 'emergency', 'emergencies', 'emergency numbers', 'ambulance', 'hospital', 'doctor', 'police', 'border guard', 'coast guard'};

/// Số khẩn cấp. Số cần gọi trước đứng ở câu đầu. [words] là các từ cho biết khách đang gặp chuyện.
Reply emergencyReply(Question q, {Iterable<String> words = const []}) {
  final main = q.either('cháy|hỏa hoạn|cháy nhà|bị cháy|chữa cháy|cứu hỏa', 'fire|burning')
      ? '114'
      : q.either('tàu cá|gặp nạn|trên biển|mất tích|trôi|chìm|đắm|cứu nạn', 'at sea|missing|sinking|drifting|missing person')
          ? '112'
          : q.either('công an|trộm|cướp|đánh nhau|hành hung|đe dọa|bị đánh', 'police|robbed|thief|fight|attacked')
              ? '113'
              : '115';
  final drowning = q.either('đuối nước|chết đuối', 'drowning');
  final service = nationalEmergency.firstWhere((c) => c.phone == main);
  // Hỏi "bệnh viện ở đâu", "số công an" thì chỉ đúng nơi đó, và vẫn nhắc số gọi gấp.
  final trouble = words.any((w) => !_onlyAsking.contains(w) && (q.has(w) || q.hasEn(w)));
  final asked = trouble
      ? null
      : q.either('biên phòng', 'border guard|coast guard')
          ? (islandEmergency[2], null, '112')
          : q.either('công an', 'police')
              ? (islandEmergency[1], 'util_police', '113')
              : q.either('bệnh viện|trạm y tế|bác sĩ', 'hospital|doctor|clinic')
                  ? (islandEmergency[0], 'health_center', '115')
                  : null;
  final point = mapPoints.where((p) => p.id == asked?.$2).firstOrNull;
  final lead = asked != null
      ? '${asked.$1.shownName}: ${asked.$1.phone}.${point == null ? '' : ' ${point.shownDescription}'}'
          '${point?.shownDescription.contains(asked.$3) ?? false ? '' : '\n\n${say('Cần gấp thì gọi ${asked.$3}.', 'If it is urgent, call ${asked.$3}.')}'}'
      : drowning
          ? say('Gọi ngay 115 và 112. Kêu người xung quanh giúp, ném phao hoặc dây, đừng nhảy xuống nếu bạn không biết cứu đuối.',
              'Call 115 and 112 now. Shout for help and throw a float or a rope. Do not jump in unless you are trained.')
          : say('Gọi ngay $main (${service.name.toLowerCase()}).', 'Call $main now (${service.shownName.toLowerCase()}).');
  return Reply(
    '$lead\n\n${say('Số toàn quốc', 'National numbers')}:\n${nationalEmergency.map((c) => '• ${c.phone}: ${c.shownName}').join('\n')}\n\n'
    '${say('Số trên đảo', 'Numbers on the island')}:\n${islandEmergency.map((c) => '• ${c.phone}: ${c.shownName}').join('\n')}',
    note: asked != null
        ? null
        : say('Nói rõ bạn đang ở đảo Lý Sơn, tỉnh Quảng Ngãi, và mốc dễ nhận ra gần đó.',
            'Say that you are on Lý Sơn island, Quảng Ngãi province, and name a landmark near you.'),
    route: point != null ? '/map?point=${point.id}' : main == '115' && asked == null ? '/map?point=health_center' : '/account',
    calls: [
      if (asked != null) (label: say('Gọi ${asked.$1.shownName}', 'Call ${asked.$1.shownName}'), phone: asked.$1.phone),
      (label: say('Gọi ${asked?.$3 ?? main}', 'Call ${asked?.$3 ?? main}'), phone: asked?.$3 ?? main),
      if (drowning) (label: say('Gọi 112', 'Call 112'), phone: '112'),
      if (asked == null && main == '115') callHealth(),
      if (asked == null && main == '113') (label: say('Gọi Công an Lý Sơn', 'Call Lý Sơn police'), phone: IslandNumbers.police),
      if (asked == null && main == '112') callBorderGuard(),
    ],
    followUps: AppLanguage.english ? const ['Where is the hospital?', 'How to use the app'] : const ['Bệnh viện ở đâu?', 'Cách dùng app'],
    about: say('số khẩn cấp', 'emergency numbers'),
  );
}
