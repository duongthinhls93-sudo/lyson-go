import '../../../core/services/language.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/sun_times.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../booking/widgets/availability_badge.dart' show availabilityText;
import '../../map/data/map_data.dart';
import '../../passport/data/passport.dart';
import '../../sights/data/sights.dart';
import 'chat_places.dart' show findPlaces, islandIn;
import 'chat_reply.dart';
import 'chat_talk.dart';
import 'chat_text.dart' show Question;

/// Câu trả lời tính từ dữ liệu trong app theo đúng con số, địa điểm khách nêu.
/// Null khi câu hỏi không thuộc các dạng này, để trợ lý tìm trong phần kiến thức.
/// [talk] là những điều khách đã kể ở các câu trước, để điền sẵn vào trang lập chuyến.
Reply? smartAnswer(String input, {DateTime? now, TripTalk talk = const TripTalk()}) {
  final q = foldVi(wordsOf(input));
  bool has(List<String> words) => words.any((w) => q.contains(' $w '));
  final money = moneyIn(input);
  const digits = {'mot': '1', 'hai': '2', 'ba': '3', 'bon': '4', 'nam': '5', 'one': '1', 'two': '2', 'three': '3', 'four': '4', 'five': '5'};
  final spelled = RegExp(r' (mot|hai|ba|bon|nam|one|two|three|four|five) (?:ngay|days?) ').firstMatch(q)?.group(1);
  final days = digits[spelled] ?? RegExp(r' (\d) ngay ').firstMatch(q)?.group(1) ?? RegExp(r' (\d)n\dd ').firstMatch(q)?.group(1) ?? RegExp(r' (\d) days? ').firstMatch(q)?.group(1);
  final kids = has(['tre nho', 'tre em', 'em be', 'con nho', 'kids', 'kid', 'child', 'children', 'baby', 'toddler']);

  final asksCost = has(['bao nhieu tien', 'het bao nhieu', 'ton bao nhieu', 'ton co nao', 'ton khoang', 'ton nhieu', 'ton kem', 'ton tien', 'het khoang', 'het co', 'het nhieu', 'mat bao nhieu', 'bao nhieu la du', 'du khong', 'tam bao nhieu', 'chi phi', 'ngan sach', 'can bao nhieu', 'budget', 'how much money', 'cost', 'how much for', 'how much is it for']);
  // "Xếp giúp mình lịch 2 ngày", "làm cho tôi cái lịch trình".
  final asksPlan = RegExp(r' (?:xep|sap xep|lap|len|soan|lam|tao|goi y) (?:\S+ ){0,4}(?:lich|lich trinh|ke hoach) (?!tau )').hasMatch(q);
  if (asksPlan || has(['lap lich', 'len lich', 'len ke hoach', 'lap ke hoach', 'xep lich', 'plan', 'make a plan']) ||
      (days != null && (money != null || (asksCost && !has(['xe', 'xe may', 'phong', 'thue', 'motorbike', 'room', 'rent', 'hotel']))))) {
    final known = talk.merge(TripTalk(days: days == null ? null : int.parse(days).clamp(1, 5), budget: money, kids: kids));
    final d = known.days;
    // Nhắc lại điều đã nhớ, để khách thấy lịch sẽ tính theo đúng ý mình.
    final facts = TripTalk(people: known.people, sleepsSmall: known.sleepsSmall, kids: known.kids).facts;
    final told = facts.isEmpty ? '' : ' (${facts.join(', ')})';
    return Reply(
      say(
          'Mình xếp được lịch${d == null ? '' : ' $d ngày'} theo giờ tàu và sở thích của bạn$told'
              '${money == null ? (asksCost ? ', rồi ước tính chi phí' : '') : ', rồi so chi phí với ngân sách ${vnd(money)}'}.\n\n'
              'Bấm nút bên dưới để chọn ngày đi và số người.',
          'I can plan ${d == null ? 'your trip' : '$d ${d == 1 ? 'day' : 'days'}'} around the ferry times and your interests$told'
              '${money == null ? (asksCost ? ', then estimate the cost' : '') : ', then compare the cost with your ${vnd(money)} budget'}.\n\n'
              'Tap the button below to choose the dates and number of people.'),
      route: known.planRoute,
      followUps: AppLanguage.english ? const ['Ferry times today', 'What should I see on the island?'] : const ['Lịch tàu hôm nay', 'Đi đâu trên đảo?'],
    );
  }

  if (money != null && has(['homestay', 'khach san', 'nha nghi', 'phong', 'cho o', 'luu tru', 'homestays', 'hotel', 'hotels', 'room', 'rooms', 'stay', 'accommodation'])) {
    return _staysUnder(money, Question(input), known: talk);
  }

  // "Homestay gần chợ" là lọc nơi ở, không phải hỏi quanh chợ có gì.
  final wantsBooking = has(['homestay', 'khach san', 'nha nghi', 'phong', 'cho o', 'cho ngu', 'thue xe', 'tour', 'hotel', 'hotels', 'room', 'rooms', 'rental']);
  if (!wantsBooking && has(['gan day', 'quanh day', 'gan toi', 'gan nhat', 'gan', 'dang o', 'near', 'nearby', 'nearest', 'closest', 'close to'])) {
    final near = _near(q, wantsFood: has(['an', 'quan', 'quan an', 'nha hang', 'ca phe', 'eat', 'food', 'restaurant', 'restaurants', 'cafe', 'coffee', 'lunch', 'dinner']));
    if (near != null) return near;
  }

  if (!wantsBooking && !has(['cau ca']) && has(['hoang hon', 'mat troi lan', 'sunset'])) {
    final sun = sunTimes(vnTime(now ?? DateTime.now()));
    return Reply(
      say(
          'Hôm nay mặt trời lặn khoảng ${clock(sun.sunset)}. Nhiều người ngắm hoàng hôn ở Cổng Tò Vò.\n\n'
              'Nên đến trước 30–45 phút. Đá ở đây trơn và sắc, chú ý sóng khi đứng sát mép.',
          'Today the sun sets at about ${clock(sun.sunset)}. Many people watch it at Tò Vò Gate.\n\n'
              'Get there 30–45 minutes early. The rocks are slippery and sharp, so watch the waves near the edge.'),
      route: '/sight/sight_tovo',
      followUps: AppLanguage.english ? const ['What time is sunrise?', 'What should I see on the island?'] : const ['Bình minh mấy giờ?', 'Đi đâu trên đảo?'],
    );
  }

  if (has(['binh minh', 'mat troi moc', 'sunrise'])) {
    final sun = sunTimes(vnTime(now ?? DateTime.now()));
    return Reply(
      say(
          'Hôm nay mặt trời mọc khoảng ${clock(sun.sunrise)}. Hòn Mù Cu, phía đông Đảo Lớn, là nơi đón bình minh quen thuộc.\n\n'
              'Nên đến trước 30 phút và mang đèn pin, vì trời còn tối.',
          'Today the sun rises at about ${clock(sun.sunrise)}. Hòn Mù Cu, east of the main island, is a favourite place to watch it.\n\n'
              'Get there 30 minutes early and bring a torch, because it is still dark.'),
      route: '/sight/sight_mucu',
      followUps: AppLanguage.english ? const ['What time is sunset?', 'What should I see on the island?'] : const ['Hoàng hôn mấy giờ?', 'Đi đâu trên đảo?'],
    );
  }

  // "Trẻ em mấy tuổi mua vé tàu" là hỏi chuyện tàu.
  if (kids && !has(['ve', 've tau', 'tau', 'tuoi', 'ticket', 'tickets', 'ferry', 'fare', 'boat', 'life jacket', 'ao phao'])) {
    return Reply(
      say(
          'Đi cùng trẻ nhỏ, bạn có thể chọn:\n\n'
              '• Xe điện có tài xế để đi vòng đảo\n'
              '• Ngắm ruộng tỏi từ lối đi\n'
              '• Nhà trưng bày Hải đội Hoàng Sa (hỏi giờ mở cửa trước)\n\n'
              'Ở Cổng Tò Vò và Hang Câu, đá trơn và sát sóng, nên giữ trẻ bên cạnh. Đường lên Thới Lới dốc.',
          'With small children, you can choose:\n\n'
              '• An electric cart with a driver to go around the island\n'
              '• The garlic fields, seen from the path\n'
              '• The Hoàng Sa Fleet museum (ask about opening hours first)\n\n'
              'At Tò Vò Gate and Hang Câu the rocks are slippery and close to the waves, so keep children next to you. '
              'The road up Thới Lới is steep.'),
      route: '/trip/edit?interest=family',
      followUps: AppLanguage.english ? const ['Electric cart', 'Emergency numbers'] : const ['Thuê xe điện', 'Số khẩn cấp'],
    );
  }
  return null;
}

Reply _staysUnder(int limit, Question q, {TripTalk known = const TripTalk()}) {
  final small = islandIn(q) ?? known.sleepsSmall;
  final found = findPlaces('stay', q, small: small);
  final fits = found.list.where((p) => (p.minPrice ?? limit + 1) <= limit).toList()..sort(comparePrice);
  final unknown = found.list.where((p) => !p.hasPrice).length;
  final where = small == null ? '' : say(small ? ' trên Đảo Bé' : ' trên Đảo Lớn', small ? ' on Đảo Bé' : ' on the main island');
  final lines = fits.map((p) => '• ${p.shownName} (${p.shownArea})\n  ${p.shownPrice}${p.hasPhone ? ', ${say('ĐT', 'phone')} ${p.phone}' : ''}'
      '${p.availability == Availability.full ? '. ${availabilityText(p.availability!, 'stay')}' : ''}');
  return Reply(
    [
      fits.isEmpty
          ? say('Trong app chưa có nơi ở nào$where ghi giá từ ${vnd(limit)} trở xuống.',
              'No stay in the app$where lists a price of ${vnd(limit)} or less.')
          : '${say('Nơi ở$where có giá từ ${vnd(limit)} trở xuống', 'Stays$where for ${vnd(limit)} or less')}:\n\n${lines.join('\n')}',
      if (found.missing.isNotEmpty && fits.isNotEmpty)
        say('App chưa ghi nơi nào ${found.missing.join(', ')}.', 'The app has no stay listed ${found.missing.join(', ')}.'),
      if (unknown > 0)
        say('Còn $unknown nơi ở chưa có giá trong app, bạn gọi hỏi thêm.',
            '$unknown more ${unknown == 1 ? 'stay has' : 'stays have'} no price in the app yet, please ask them.'),
      if (fits.isNotEmpty)
        say('Giá để tham khảo, nên gọi hỏi lại trước.', 'Prices are a guide, please call to check first.'),
    ].join('\n\n'),
    route: '/booking?seg=stay',
    followUps: AppLanguage.english ? const ['Ferry times today', 'Where can I rent a motorbike?'] : const ['Lịch tàu hôm nay', 'Thuê xe máy ở đâu?'],
  );
}

/// Các cách gọi một nơi: "thoi loi", "to vo gate" hay "to vo" đều là một chỗ.
Iterable<String> _names(MapPoint p) sync* {
  yield foldVi(p.name).replaceFirst('dinh ', '').replaceFirst('cang ', '');
  for (final a in sightById(p.id)?.aliases ?? const <String>[]) {
    yield foldVi(a);
  }
  if (!AppLanguage.english) return;
  yield foldVi(p.shownName).split(' (').first.replaceFirst(RegExp(r' (peak|gate|port|cave)$'), '');
}

Reply? _near(String q, {required bool wantsFood}) {
  // "Cây xăng gần nhất" là hỏi tìm cây xăng, không phải đang đứng ở cây xăng.
  final looking = RegExp(' gan nhat | nearest | closest ').hasMatch(q);
  final here = mapPoints
      .where((p) => !looking || p.category == 'sight' || p.category == 'service')
      .where((p) => _names(p).any((n) => q.contains(' $n ')))
      .firstOrNull;
  // Quán ăn đã được ghim thì tính khoảng cách thật.
  final pinned = here == null
      ? const <(MapPoint, double)>[]
      : ([
          for (final p in mapPoints)
            if (p.category == 'eat' && p.needsBoat == here.needsBoat) (p, metersBetween(here.position, p.position)),
        ]..sort((a, b) => a.$2.compareTo(b.$2)));
  final food = allPlaces.where((p) => p.category == 'eat' && p.hasPhone && p.availability != Availability.closed).toList();
  final foodText = pinned.isNotEmpty
      ? '${say('Quán ăn gần ${here!.name} (tính đường chim bay)', 'Places to eat near ${here.shownName} (straight-line distance)')}:\n\n'
          '${pinned.take(4).map((o) => '• ${o.$1.shownName}: ${formatMeters(o.$2)}').join('\n')}'
      : '${say('Quán ăn chưa có vị trí chính xác trên bản đồ, nên mình chưa tính được khoảng cách.', 'The places to eat do not have an exact position on the map yet, so I cannot work out the distance.')} '
          '${food.isEmpty ? '' : '${say('Các quán có số liên hệ', 'Places with a phone number')}:\n\n${food.map((p) => '• ${p.shownName} (${p.shownArea}), ${say('ĐT', 'phone')} ${p.phone}').join('\n')}'}';
  if (here == null) {
    // Nơi có trong app nhưng chưa có vị trí, ví dụ Ruộng tỏi.
    if (!RegExp(' day | toi | here | me | nearby ').hasMatch(q) && !wantsFood) return null;
    return Reply(
      wantsFood
          ? foodText.trim()
          : say(
              'Bạn mở Bản đồ, bấm danh sách địa điểm rồi chọn "Xếp theo khoảng cách". '
                  'App sẽ hỏi quyền dùng vị trí và chỉ tính ngay trên máy bạn.',
              'Open the Map, tap the list of places and choose "Sort by distance". '
                  'The app will ask to use your location and only works it out on your phone.'),
      route: wantsFood ? '/booking?seg=eat' : '/map',
      followUps: AppLanguage.english ? const ['What should I see on the island?', 'Where can I rent a motorbike?'] : const ['Đi đâu trên đảo?', 'Thuê xe máy ở đâu?'],
    );
  }
  final others = [
    for (final p in mapPoints)
      if (p.id != here.id && !p.needsBoat && p.category == 'sight') (p, metersBetween(here.position, p.position)),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return Reply(
    wantsFood
        ? foodText.trim()
        : '${say('Gần ${here.name} (tính đường chim bay)', 'Near ${here.shownName} (straight-line distance)')}:\n\n'
            '${others.take(3).map((o) => '• ${o.$1.shownName}: ${formatMeters(o.$2)}').join('\n')}',
    route: wantsFood ? '/booking?seg=eat' : (sightById(here.id) == null ? '/map' : '/sight/${here.id}'),
    followUps: AppLanguage.english ? const ['What should I see on the island?', 'Ferry times today'] : const ['Đi đâu trên đảo?', 'Lịch tàu hôm nay'],
  );
}
