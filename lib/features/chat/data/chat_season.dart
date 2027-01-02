import '../../../core/services/app_settings.dart';
import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import '../../handbook/data/handbook_data.dart';
import '../../home/data/weather_service.dart';
import 'chat_ferry.dart' show dayIn;
import 'chat_reply.dart';
import 'chat_text.dart';

const _months = 'january february march april may june july august september october november december';

LySonEvent _season(int month) => lySonEvents.firstWhere((e) =>
    e.name ==
    switch (month) {
      >= 4 && <= 8 => 'Mùa hè du lịch',
      >= 9 && <= 11 => 'Mùa gió',
      _ => 'Mùa biển động',
    });

/// "Tháng 10 đi được không", "Tết ra đảo có gì". Null khi câu không nói tới tháng nào hay dịp nào.
Reply? seasonReply(Question q, DateTime now) {
  if (q.either('tỏi|hành|âm lịch|âm|lễ|lễ gì|lễ hội|hội|khao lề|áo khoác|áo ấm|lạnh|rêu|bão', 'garlic|festival|festivals|harvest|jacket|cold|coat|moss|typhoon|typhoons')) return null;
  final m = RegExp(r'(?:tháng|thang) (\d{1,2})').firstMatch(q.text);
  if (m != null && RegExp(r'(?:ngày|ngay) \d{1,2} (?:tháng|thang)').hasMatch(q.text)) return null;
  var month = m == null ? null : int.parse(m[1]!);
  if (month == null) {
    final i = _months.split(' ').indexWhere((n) => n != 'may' && n != 'march' && q.hasEn(n));
    if (i >= 0) month = i + 1;
    if (q.hasEn('in may')) month = 5;
    if (q.hasEn('in march')) month = 3;
  }
  // "Dịp 30/4", "lễ 2/9".
  final holiday = RegExp(r'(?:30 4|1 5|2 9)(?= |$)').firstMatch(q.text);
  if (month == null && holiday != null && !q.either('tàu|vé|lịch tàu|phòng', 'ferry|ticket|room')) month = holiday[0] == '2 9' ? 9 : 4;
  // "Mùa này", "hè này", "cuối năm".
  if (month == null && !q.either('mấy|nào|gì', 'best|which')) {
    if (q.either('mùa này|tháng này|dạo này|thời điểm này', 'this month|this season|this time of year')) month = now.month;
    if (q.either('mùa hè|hè này|hè|nghỉ hè', 'in summer|this summer|summer')) month = 6;
    if (q.either('mùa đông|cuối năm|mùa biển động|noel|giáng sinh|tết dương', 'in winter|winter|christmas|new year s eve')) month = 12;
    if (q.either('mùa thu', 'autumn')) month = 9;
    if (month != null && q.either('tàu|vé|lịch tàu', 'ferry|ticket')) month = null;
  }
  final follow = AppLanguage.english ? const ['When is the best season?', 'Ferry times today'] : const ['Mùa nào đẹp nhất?', 'Lịch tàu hôm nay'];
  if (month != null && month >= 1 && month <= 12) {
    final name = AppLanguage.english ? _months.split(' ').map((n) => n[0].toUpperCase() + n.substring(1)).elementAt(month - 1) : 'Tháng $month';
    final lead = month == 3
        ? say('$name bắt đầu mùa khô, biển thường êm hơn. Đây cũng là lúc nông dân thu hoạch và phơi tỏi.',
            '$name is the start of the dry season, and the sea is usually calmer. Farmers also harvest and dry the garlic around this time.')
        : switch (_season(month)) {
            final s => say('$name nằm trong ${s.name.toLowerCase()} (${s.time.toLowerCase()}). ${s.description}',
                '$name is in the ${tr(s.name).toLowerCase()} (${tr(s.time)}). ${tr(s.description)}'),
          };
    return Reply(lead,
        note: say('Biển mỗi năm mỗi khác, xem lịch tàu trước khi đặt phòng.', 'Every year is different, so check the ferry times before you book a room.'),
        route: '/handbook', followUps: follow, about: say('đi tháng $month', name));
  }
  if (q.either('tết|tết nguyên đán|dịp tết|mùng', 'tet|lunar new year|new year')) {
    return Reply(
        say('Dịp Tết đảo có đua thuyền tứ linh từ mùng 4 đến mùng 7, mùng 8 hai làng đua chung, và hội dồi bòng chiều mùng 7.\n\n'
                'Tết rơi vào mùa biển động, tàu có thể dừng nhiều ngày. Nên để dư ngày về.',
            'At Tết the island has the boat race on days 4 to 7, a joint race on day 8, and the pomelo game on the afternoon of day 7.\n\n'
                'Tết falls in the rough sea season and ferries may stop for days. Leave spare days for the trip back.'),
        note: say('Hỏi trước nơi ở và quán ăn có mở cửa dịp Tết không.', 'Ask if your stay and the restaurants are open during Tết.'),
        route: '/handbook', followUps: follow, about: say('dịp Tết', 'Tet'));
  }
  return null;
}

String _number(double n) => AppLanguage.english ? n.toStringAsFixed(1) : n.toStringAsFixed(1).replaceFirst('.', ',');

/// "3 ngày tới biển có động không": hỏi biển những ngày tới, không phải chuyến đi ba ngày. Có nhắc tới tàu, tháng, lịch trình thì là chuyện khác.
bool asksSeaAhead(Question q) =>
    q.either('biển động|biển có động|biển sẽ động|biển còn động|biển hết động|biển êm|biển có êm|biển lặng|sóng to|sóng có to|sóng lớn|sóng có lớn|sóng cao|dự báo biển|dự báo sóng',
        'sea forecast|wave forecast|waves forecast|rough sea|sea be rough|sea be calm|sea get rough|sea calm|calm sea|big waves|waves be') &&
    q.either('ngày tới|ngày mai|mai|ngày kia|mốt|hôm nữa|ngày nữa|sắp tới|tới đây|dự báo|khi nào|bao giờ', 'next|tomorrow|coming|forecast|when|days') &&
    !q.either('tàu|ca nô|vé|tháng|mùa|lịch trình|tour|đi được', 'ferry|ferries|boat|month|season|itinerary|tour|ticket');

/// Thời tiết và sóng lúc này, kèm biển ba ngày tới khi có dự báo.
Reply weatherReply(WeatherNow? w, Question q, DateTime now) {
  final asked = dayIn(q, now);
  final later = (asked != null && asked.isAfter(DateTime(now.year, now.month, now.day))) || q.either('cuối tuần|tuần sau|tuần tới', 'weekend|next week');
  final follow = AppLanguage.english ? const ['Ferry times today', 'When is the best season?'] : const ['Lịch tàu hôm nay', 'Mùa nào đẹp nhất?'];
  final about = say('thời tiết', 'weather');
  if (w == null) {
    return Reply(
        say('Mình chưa tải được thời tiết. Bạn mở Trang chủ khi có mạng, số liệu nằm ở đầu trang.', 'I could not load the weather. Open Home when you are online, it is at the top of the page.'),
        note: say('Muốn chắc chuyện tàu thì gọi cảng Sa Kỳ: ${PortInfo.saKyPhoneLabel}.', 'To be sure about ferries, call Sa Kỳ port: ${PortInfo.saKyPhoneLabel}.'),
        route: '/home', followUps: follow, about: about);
  }
  final lines = [
    '• ${say('Trời', 'Sky')}: ${w.description.toLowerCase()}, ${w.temp.round()}°C (${say('hôm nay', 'today')} ${w.tempMin.round()}–${w.tempMax.round()}°C)',
    '• ${say('Gió: cấp ${w.beaufort}, hướng ${w.windDirectionVi}', 'Wind: force ${w.beaufort}, from ${w.windDirectionEn}')}',
    if (w.waveHeight != null || w.waveMax != null)
      '• ${say('Sóng', 'Waves')}: ${[
        if (w.waveHeight != null) '${_number(w.waveHeight!)} m',
        if (w.waveMax != null) '${say('cao nhất trong ngày', 'highest today')} ${_number(w.waveMax!)} m',
      ].join(', ')}',
  ];
  // Hỏi sóng thì sóng đứng đầu, hỏi gió thì gió đứng đầu.
  final first = q.either('sóng|biển', 'wave|waves|sea') ? lines.length - 1 : q.either('gió', 'wind|windy') ? 1 : 0;
  lines.insert(0, lines.removeAt(first));
  final ahead = asksSeaAhead(q);
  final sea = featureOn(AppFeature.forecast) ? w.sea : null;
  final waves = sea == null || sea.next.isEmpty
      ? null
      : '${sea.title}. ${sea.trend}\n${[
          for (final d in sea.next) '• ${dayMonth(d.day.day, d.day.month)}: ${_number(d.wave)} m, ${d.word.toLowerCase()}',
        ].join('\n')}\n${say('Đây là dự báo, có thể thay đổi.', 'This is a forecast, it can change.')}';
  final old = DateTime.now().difference(w.fetchedAt).inHours >= 3;
  return Reply(
    '${later && waves == null ? '${say('Mình chỉ có thời tiết hôm nay, chưa có dự báo cho ngày sau.', 'I only have the weather for today, not a forecast.')}\n\n' : ''}'
    '${ahead && waves != null ? '$waves\n\n' : ''}'
    '${old ? say('Số liệu lưu từ trước, có thể đã khác', 'Saved earlier, it may have changed') : say('Lý Sơn lúc này', 'Lý Sơn right now')}:\n\n'
    '${lines.join('\n')}${ahead || waves == null ? '' : '\n\n$waves'}',
    note: w.isRoughSea
        ? say('Biển đang động. Tàu có chạy hay không do cảng quyết định, xem lịch tàu trước khi ra cảng.', 'The sea is rough. The port decides if ferries run, so check the ferry times before you go to the port.')
        : say('Tàu có chạy hay không do cảng quyết định, xem lịch tàu.', 'The port decides if ferries run, so check the ferry times.'),
    route: '/home', followUps: follow, about: about,
  );
}
