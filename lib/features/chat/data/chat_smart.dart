import '../../../core/utils/money.dart';
import '../../../core/utils/sun_times.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/sample_places.dart';
import '../../map/data/map_data.dart';
import '../../passport/data/passport.dart';
import '../../sights/data/sights.dart';

/// Câu trả lời tính từ dữ liệu trong app theo đúng con số, địa điểm khách nêu.
typedef SmartAnswer = ({String text, String? route, List<String> followUps});

/// Null khi câu hỏi không thuộc các dạng này, để trợ lý tìm trong phần kiến thức.
SmartAnswer? smartAnswer(String input, {DateTime? now}) {
  final q = foldVi(wordsOf(input));
  bool has(List<String> words) => words.any((w) => q.contains(' $w '));
  final money = moneyIn(input);
  final days = RegExp(r' (\d) ngay ').firstMatch(q)?.group(1) ?? RegExp(r' (\d)n\dd ').firstMatch(q)?.group(1);
  final kids = has(['tre nho', 'tre em', 'em be', 'con nho']);

  if (has(['lap lich', 'len lich', 'len ke hoach', 'lap ke hoach', 'xep lich']) || (days != null && money != null)) {
    final d = days == null ? null : int.parse(days).clamp(1, 5);
    final query = {
      if (d != null) 'days': '$d',
      if (money != null) 'budget': '$money',
      if (kids) 'interest': 'family',
    };
    return (
      text: 'Mình xếp được lịch${d == null ? '' : ' $d ngày'} theo giờ tàu và sở thích của bạn'
          '${money == null ? '' : ', rồi so chi phí với ngân sách ${vnd(money)}'}.\n\n'
          'Bấm nút bên dưới để chọn ngày đi và số người.',
      route: Uri(path: '/trip/edit', queryParameters: query.isEmpty ? null : query).toString(),
      followUps: const ['Lịch tàu hôm nay', 'Đi đâu trên đảo?'],
    );
  }

  if (money != null && has(['homestay', 'khach san', 'nha nghi', 'phong', 'cho o', 'luu tru'])) {
    return _staysUnder(money);
  }

  if (has(['gan day', 'quanh day', 'gan toi', 'gan nhat', 'gan', 'dang o'])) {
    final near = _near(q, wantsFood: has(['an', 'quan', 'quan an', 'nha hang', 'ca phe']));
    if (near != null) return near;
  }

  if (has(['hoang hon', 'mat troi lan'])) {
    final sun = sunTimes(now ?? DateTime.now());
    return (
      text: 'Hôm nay mặt trời lặn khoảng ${clock(sun.sunset)}. Nhiều người ngắm hoàng hôn ở Cổng Tò Vò.\n\n'
          'Nên đến trước 30–45 phút. Đá ở đây trơn và sắc, chú ý sóng khi đứng sát mép.',
      route: '/sight/sight_tovo',
      followUps: const ['Bình minh mấy giờ?', 'Đi đâu trên đảo?'],
    );
  }

  if (has(['binh minh', 'mat troi moc'])) {
    final sun = sunTimes(now ?? DateTime.now());
    return (
      text: 'Hôm nay mặt trời mọc khoảng ${clock(sun.sunrise)}.',
      route: null,
      followUps: const ['Hoàng hôn mấy giờ?', 'Đi đâu trên đảo?'],
    );
  }

  if (kids) {
    return (
      text: 'Đi cùng trẻ nhỏ, bạn có thể chọn:\n\n'
          '• Xe điện có tài xế để đi vòng đảo\n'
          '• Ngắm ruộng tỏi từ lối đi\n'
          '• Nhà trưng bày Hải đội Hoàng Sa (hỏi giờ mở cửa trước)\n\n'
          'Ở Cổng Tò Vò và Hang Câu, đá trơn và sát sóng, nên giữ trẻ bên cạnh. Đường lên Thới Lới dốc.',
      route: '/trip/edit?interest=family',
      followUps: const ['Thuê xe điện', 'Số khẩn cấp'],
    );
  }
  return null;
}

SmartAnswer _staysUnder(int limit) {
  final stays = samplePlaces.where((p) => p.category == 'stay').toList();
  final fits = stays.where((p) => (p.minPrice ?? limit + 1) <= limit).toList()..sort(comparePrice);
  final unknown = stays.where((p) => !p.hasPrice).length;
  final lines = fits.map((p) => '• ${p.name} (${p.area})\n  ${p.priceRange}${p.hasPhone ? ', ĐT ${p.phone}' : ''}');
  return (
    text: [
      fits.isEmpty
          ? 'Trong app chưa có nơi ở nào ghi giá từ ${vnd(limit)} trở xuống.'
          : 'Nơi ở có giá từ ${vnd(limit)} trở xuống:\n\n${lines.join('\n')}',
      if (unknown > 0) 'Còn $unknown nơi ở chưa có giá trong app, bạn gọi hỏi thêm.',
      if (fits.isNotEmpty) 'Giá để tham khảo, nên gọi hỏi lại trước.',
    ].join('\n\n'),
    route: '/booking?seg=stay',
    followUps: const ['Lịch tàu hôm nay', 'Thuê xe máy ở đâu?'],
  );
}

SmartAnswer? _near(String q, {required bool wantsFood}) {
  final here = mapPoints.where((p) => q.contains(' ${foldVi(p.name).replaceFirst('dinh ', '').replaceFirst('cang ', '')} ')).firstOrNull;
  // Quán ăn đã được ghim thì tính khoảng cách thật.
  final pinned = here == null
      ? const <(MapPoint, double)>[]
      : ([
          for (final p in mapPoints)
            if (p.category == 'eat' && p.needsBoat == here.needsBoat) (p, metersBetween(here.position, p.position)),
        ]..sort((a, b) => a.$2.compareTo(b.$2)));
  final food = samplePlaces.where((p) => p.category == 'eat' && p.hasPhone).toList();
  final foodText = pinned.isNotEmpty
      ? 'Quán ăn gần ${here!.name} (tính đường chim bay):\n\n'
          '${pinned.take(4).map((o) => '• ${o.$1.name}: ${formatMeters(o.$2)}').join('\n')}'
      : 'Quán ăn chưa có vị trí chính xác trên bản đồ, nên mình chưa tính được khoảng cách. '
      '${food.isEmpty ? '' : 'Các quán có số liên hệ:\n\n${food.map((p) => '• ${p.name} (${p.area}), ĐT ${p.phone}').join('\n')}'}';
  if (here == null) {
    // Nơi có trong app nhưng chưa có vị trí, ví dụ Ruộng tỏi.
    if (!q.contains(' day ') && !q.contains(' toi ') && !wantsFood) return null;
    return (
      text: wantsFood
          ? foodText.trim()
          : 'Bạn mở Bản đồ, bấm danh sách địa điểm rồi chọn "Xếp theo khoảng cách". '
              'App sẽ hỏi quyền dùng vị trí và chỉ tính ngay trên máy bạn.',
      route: wantsFood ? '/booking?seg=eat' : '/map',
      followUps: const ['Đi đâu trên đảo?', 'Thuê xe máy ở đâu?'],
    );
  }
  final others = [
    for (final p in mapPoints)
      if (p.id != here.id && !p.needsBoat && p.category == 'sight') (p, metersBetween(here.position, p.position)),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return (
    text: wantsFood
        ? foodText.trim()
        : 'Gần ${here.name} (tính đường chim bay):\n\n'
            '${others.take(3).map((o) => '• ${o.$1.name}: ${formatMeters(o.$2)}').join('\n')}',
    route: wantsFood ? '/booking?seg=eat' : (sightById(here.id) == null ? '/map' : '/sight/${here.id}'),
    followUps: const ['Đi đâu trên đảo?', 'Lịch tàu hôm nay'],
  );
}
