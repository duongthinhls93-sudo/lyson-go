import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import 'chat_places.dart';
import 'chat_reply.dart';
import 'chat_text.dart';

const _people =
    'người|con|bé|em bé|trẻ|cháu|bạn tôi|bạn mình|vợ|chồng|mẹ|má|ba|bố|ông|bà|anh|chị|em tôi|người nhà|khách';
const _peopleEn =
    'someone|somebody|child|kid|son|daughter|baby|friend|wife|husband|mother|father|person|man|woman|he|she';
const _things = 'điện thoại|máy ảnh|đồ|dép|giày|chìa khóa|ví|kính|balo|ba lô|túi|mũ|nón|hành lý|vali';
const _thingsEn = 'phone|camera|keys|key|wallet|bag|glasses|shoes|hat|luggage|passport';

/// Các chuyện gấp mà khách kể bằng câu đời thường, không có chữ "cấp cứu":
/// người rơi xuống biển, lạc người, lạc đường, dị ứng, gãy tay chân. Xét trước mọi bài khác.
Reply? urgentReply(Question q) {
  final thing = q.either(_things, _thingsEn);
  if (!thing && _inWater(q)) {
    return emergencyReply(Question('đuối nước drowning'), words: const ['đuối nước', 'drowning']);
  }
  if (q.either('dị ứng|nổi mề đay|nổi mẩn|phát ban', 'allergy|allergies|allergic|hives|anaphylaxis')) {
    return _allergy(q);
  }
  if (q.hasEn('broke|broken|fractured|sprained|dislocated') &&
      q.hasEn('leg|arm|ankle|wrist|bone|foot|hand|finger|knee|shoulder')) {
    return emergencyReply(q, words: const ['broke', 'broken', 'fractured', 'sprained', 'dislocated']);
  }
  if (!thing &&
      (q.either(
          'bị lạc|đi lạc|lạc mất|lạc đường|lạc con|không tìm thấy con|không thấy con|không tìm thấy bé|không thấy bé',
          'got lost|get lost|am lost|is lost|are lost|lost my way|is missing|lost my child|lost my son|lost my daughter|lost my kid|find my child|find my son|find my daughter|find my kid|find my friend'))) {
    return q.either('con|bé|em bé|trẻ|cháu|vợ|chồng|mẹ|má|bố|ông|bà|người nhà|bạn tôi|bạn mình|em tôi|người',
            'child|kid|son|daughter|baby|friend|wife|husband|mother|father')
        ? _missing()
        : _lostWay();
  }
  return null;
}

bool _inWater(Question q) =>
    // "Bị nước cuốn ra xa thì làm gì" có bài dạy cách tự thoát, chỉ tính khi nói về người khác.
    (q.has('nước cuốn', loose: true) && q.has(_people, loose: true)) ||
    q.either('bị sóng cuốn|sóng cuốn|bị sóng đánh|bị cuốn trôi|cuốn ra biển|trôi ra biển',
        'swept away|swept out|fell overboard|man overboard') ||
    (q.either('rơi xuống|rớt xuống|ngã xuống|té xuống', 'fell into|fell in|falls into|fallen into') &&
        q.either('biển|nước', 'sea|water|ocean') &&
        q.either('$_people|tôi|mình', '$_peopleEn|i|we'));

Reply _allergy(Question q) {
  final sick = say(
      'Đã ngứa, nổi mẩn thì ngừng ăn và tới Trung tâm Y tế gần cảng Bến Đình. Khó thở, sưng môi hay mặt, choáng: gọi 115 ngay.',
      'If you already itch or have a rash, stop eating and go to the Medical Center near Bến Đình port. Trouble breathing, swollen lips or face, or dizziness: call 115 now.');
  final food = say(
      'Trước khi gọi món, nói rõ với quán bạn dị ứng gì. Hỏi cả nước chấm, nước dùng và chảo nấu chung, vì món ở đảo hay có tôm, cá, mắm.',
      'Before you order, tell the restaurant what you are allergic to. Ask about sauces, broth and shared pans too, because island dishes often contain shrimp, fish or fish sauce.');
  // Hỏi ăn gì thì lời dặn khi gọi món đứng trước; còn lại là đang gặp chuyện.
  final eating = q.either('ăn gì|ăn được gì|ăn ở đâu|quán|nhà hàng|món nào|món gì|gọi món',
          'what can i eat|eat|restaurant|restaurants|food|menu|dish|dishes') &&
      !q.either(
          'nổi mẩn|nổi mề đay|phát ban|ngứa|sưng|khó thở|bị sao|làm sao', 'reaction|rash|hives|swollen|itchy|breathe');
  return Reply(
    eating ? '$food\n\n$sick' : '$sick\n\n$food',
    route: '/map?point=health_center',
    more: eating ? const ['/booking?seg=eat'] : const [],
    calls: [call115(), callHealth()],
    followUps: AppLanguage.english
        ? const ['Where is the hospital?', 'Emergency numbers']
        : const ['Bệnh viện ở đâu?', 'Số khẩn cấp'],
  );
}

CallTo _callPolice() => (label: say('Gọi Công an Lý Sơn', 'Call Lý Sơn police'), phone: IslandNumbers.police);

Reply _missing() => Reply(
      say(
          'Gọi ngay Công an Lý Sơn ${IslandNumbers.police} hoặc 113. Gần biển, vách đá thì gọi thêm 112.\n\n'
              '• Một người đứng yên ở chỗ thấy lần cuối, người khác đi tìm\n'
              '• Nhờ người xung quanh và nơi bạn đang ở cùng tìm\n'
              '• Nói rõ tuổi, màu áo, và đưa ảnh mới chụp',
          'Call Lý Sơn police at ${IslandNumbers.police} or 113 now. Near the sea or a cliff, call 112 too.\n\n'
              '• One person stays where you last saw them, the others search\n'
              '• Ask people nearby and the place where you stay to help\n'
              '• Give the age and clothes, and show a recent photo'),
      route: '/map?point=util_police',
      calls: [_callPolice(), (label: say('Gọi 112', 'Call 112'), phone: '112')],
      followUps: AppLanguage.english ? const ['Emergency numbers'] : const ['Số khẩn cấp'],
    );

Reply _lostWay() => Reply(
      say(
          'Dừng ở chỗ an toàn rồi mở Bản đồ, bấm nút vị trí để biết bạn đang ở đâu. Bấm tên nơi cần tới, chọn "Chỉ đường".\n\n'
              'Trời tối, ở trên núi hoặc gần vách đá thì đừng cố đi tiếp. Gọi 112 hoặc Công an Lý Sơn ${IslandNumbers.police}, nói mốc bạn nhìn thấy.',
          'Stop somewhere safe, open the Map and tap the location button to see where you are. Tap the place you want and choose "Directions".\n\n'
              'If it is dark, or you are on a mountain or near a cliff, do not push on. Call 112 or Lý Sơn police at ${IslandNumbers.police} and say what landmark you can see.'),
      route: '/map',
      calls: [(label: say('Gọi 112', 'Call 112'), phone: '112'), _callPolice()],
      followUps: AppLanguage.english
          ? const ['Emergency numbers', 'Where is the hospital?']
          : const ['Số khẩn cấp', 'Bệnh viện ở đâu?'],
    );
