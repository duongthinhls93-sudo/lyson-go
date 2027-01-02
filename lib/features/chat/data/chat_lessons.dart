import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../handbook/data/handbook_data.dart';
import '../../itinerary/data/itinerary_data.dart';
import '../../sights/data/sights.dart';
import 'chat_ferry.dart';
import 'chat_knowledge.dart';
import 'chat_places.dart';
import 'chat_reply.dart';
import 'chat_text.dart';
import '../../map/data/map_data.dart';
import '../../help/data/help_topics.dart';
import '../../specialty/data/specialties.dart';

part 'chat_web_lessons.dart';

/// Bài dạy cho trợ lý. Mỗi bài ghi các nhóm từ phải có trong câu hỏi và câu trả lời.
///
/// Dạy thêm: chép một bài gần giống, sửa nhóm từ và câu trả lời, rồi thêm câu hỏi mẫu
/// vào test/chat_bank.dart. Chỉ ghi điều app có nguồn. Chưa có thì nói rõ là chưa có.
KnowledgeEntry _lesson({
  required List<String> vi,
  required List<String> en,
  String not = '',
  String englishNot = '',
  (String, String)? say,
  (String, String)? note,
  Reply Function(Question q)? reply,
  String? route,
  List<CallTo> Function()? calls,
  List<String> followUps = const ['Lịch tàu hôm nay', 'Đi đâu trên đảo?'],
  List<String> englishFollowUps = const ['Ferry times today', 'What should I see on the island?'],
}) =>
    KnowledgeEntry(
      keywords: const [],
      needs: vi,
      englishNeeds: en,
      not: not,
      englishNot: englishNot,
      answer: say?.$1 ?? '',
      note: note == null ? null : (AppLanguage.english ? note.$2 : note.$1),
      reply: reply,
      route: route,
      calls: calls,
      followUps: followUps,
      english: (keywords: const [], answer: say?.$2 ?? '', followUps: englishFollowUps),
    );

KnowledgeEntry _ferry(FerryPart part, {required List<String> vi, required List<String> en, String not = '', String englishNot = ''}) => KnowledgeEntry(
      keywords: const [], needs: vi, englishNeeds: en, not: not, englishNot: englishNot, live: LiveTopic.ferry, part: part, //
      route: '/booking?seg=tau', english: (keywords: const [], answer: '', followUps: const []),
    );

/// Một mục của Cẩm nang, trả lời bằng đúng chữ trong Cẩm nang.
KnowledgeEntry _handbook(String title, {required List<String> vi, required List<String> en, String not = '', String englishNot = ''}) => _lesson(
      vi: vi, en: en, not: not, englishNot: englishNot, //
      reply: (_) {
        final i = [for (final s in handbookSections) ...s.items].firstWhere((i) => i.title == title);
        return Reply(tr(i.content),
            note: i.warning == null ? null : tr(i.warning!),
            route: '/handbook',
            followUps: AppLanguage.english ? const ['First time on Lý Sơn', 'Ferry times today'] : const ['Lần đầu đến Lý Sơn', 'Lịch tàu hôm nay'],
            about: tr(i.title));
      },
    );

/// Điều app chưa có thông tin: nói thẳng, và chỉ nơi hỏi được.
KnowledgeEntry _unknown((String, String) what, (String, String) instead,
        {required List<String> vi, required List<String> en, String not = '', String englishNot = '', String? route, List<CallTo> Function()? calls}) =>
    _lesson(
        vi: vi, en: en, not: not, englishNot: englishNot, route: route, calls: calls, //
        say: ('Mình chưa có thông tin về ${what.$1}. ${instead.$1}', 'I do not have information about ${what.$2} yet. ${instead.$2}'));

const _boat = 'tàu|vé tàu|cao tốc|tàu cao tốc|khứ hồi|sa kỳ';
const _boatEn = 'ferry|ferries|boat|boats|speedboat|ferry ticket|ferry tickets|sa ky';
const _money = 'giá|bao nhiêu|bao nhiêu tiền|nhiêu tiền|mấy tiền|tốn|hết bao nhiêu|chi phí|tiền';
const _moneyEn = 'price|how much|cost|costs|fare|fares|expensive';
const _where = 'ở đâu|chỗ nào|đâu|nơi nào|mua';

List<KnowledgeEntry> _build() => [
      ..._webLessons(),
      // --- Tàu Sa Kỳ – Lý Sơn ---
      _ferry(FerryPart.price,
          vi: [_boat, _money], en: [_boatEn, _moneyEn], //
          not: 'taxi|xe khách|xe buýt|chu lai|đà nẵng|sân bay|đảo bé|hành lý|hành lí|kg|ký|trẻ em|em bé|gửi xe|bao nhiêu phút|bao nhiêu tiếng|bao nhiêu km|mấy tuổi',
          englishNot: 'taxi|bus|chu lai|da nang|airport|dao be|small island|luggage|child|children|kids|parking|how much time|how much luggage'),
      _ferry(FerryPart.price, vi: ['giá vé|tiền vé|vé bao nhiêu'], en: ['ticket price|fare|fares'], not: 'vào cửa|vào cổng|tham quan|đảo bé'),
      _unknown(('vé tàu giảm giá', 'discounted ferry tickets'),
          ('Bạn hỏi phòng vé về giá cho người lớn tuổi, trẻ em, học sinh hoặc đoàn đông: ${PortInfo.saKyPhoneLabel}.',
              'Ask the ticket office about fares for older people, children, students or groups: ${PortInfo.saKyPhoneLabel}.'),
          vi: ['giảm giá|ưu đãi|miễn vé|khuyến mãi|giảm vé|giảm không', 'vé|tàu|vé tàu'], en: ['discount|discounts|reduced fare|cheaper ticket', 'ticket|tickets|ferry|boat|fare'],
          route: '/booking?seg=tau', calls: () => [callPort()]),
      _lesson(
        vi: ['đảo|lý sơn|ra đảo', 'đất liền|sa kỳ|quảng ngãi|bờ', 'bao xa|cách|mấy km|bao nhiêu km|hải lý|xa không|xa lắm không'],
        en: ['island|ly son', 'mainland|sa ky|coast|shore', 'how far|distance|km'],
        not: 'đảo bé|sân bay|thành phố|tp|ra cảng|tới cảng', englishNot: 'dao be|small island|airport|city', //
        say: (
          'Lý Sơn cách cảng Sa Kỳ khoảng 15 hải lý, gần 28 km. Khách đi tàu cao tốc từ cảng này ra đảo.',
          'Lý Sơn is about 15 nautical miles, almost 28 km, from Sa Kỳ port. Visitors take the speedboat from there.'
        ),
        route: '/booking?seg=tau',
        followUps: const ['Đi tàu mất bao lâu?', 'Lịch tàu hôm nay'],
        englishFollowUps: const ['How long is the ferry ride?', 'Ferry times today'],
      ),
      _lesson(
        vi: ['máy bay|trực thăng|thủy phi cơ|sân bay|chuyến bay', 'lý sơn|đảo|ra'],
        en: ['plane|flight|flights|helicopter|fly|airport', 'ly son|island'],
        not: 'tỏi|nước mắm|mang|gửi|không người lái|chu lai|đà nẵng|từ|cảng', englishNot: 'garlic|carry|from|drone|port|chu lai|da nang|get to', //
        say: (
          'App chỉ có đường ra đảo bằng tàu cao tốc từ cảng Sa Kỳ. Mình chưa có thông tin về chuyến bay nào ra Lý Sơn.',
          'The app only knows the speedboat from Sa Kỳ port. I do not have information about any flight to Lý Sơn.'
        ),
        route: '/booking?seg=tau',
      ),
      _ferry(FerryPart.ride,
          vi: ['$_boat|ra đảo|ra lý sơn|đi tàu', 'bao lâu|mất bao lâu|mấy tiếng|mấy phút|bao nhiêu phút|bao nhiêu tiếng|lâu không|có lâu|nhanh không'],
          en: ['$_boatEn|crossing', 'how long|how much time|travel time|duration|take'],
          not: 'trước|sớm|đảo bé|vòng đảo|còn',
          englishNot: 'before|early|dao be|small island'),
      _ferry(FerryPart.ticket,
          vi: [
            'vé|vé tàu',
            'mua|đặt|đặt trước|online|trên mạng|qua mạng|trực tuyến|ở đâu|bán vé|phòng vé|còn vé|đại lý'
          ],
          en: ['ticket|tickets|ferry ticket|ferry tickets', 'buy|book|online|where|get|ticket office|available'],
          not: 'trẻ em|em bé|bé|tuổi|đổi vé|trả vé|hoàn vé|chùa|đảo bé|mua vé không',
          englishNot: 'child|children|kids|change|refund|entrance'),
      _ferry(FerryPart.change,
          vi: ['vé|vé tàu|chuyến', 'đổi|đổi vé|trả|trả vé|hoàn|hoàn vé|hủy vé|hủy|dời|dời ngày'],
          en: ['ticket|tickets|ferry|booking', 'change|refund|cancel|return my|return a ticket|reschedule'], //
          not: 'hủy chuyến|bị hủy', englishNot: 'change language|return ferry|cancelled'),
      _ferry(FerryPart.luggage,
          vi: ['hành lý|hành lí|vali|quá cân|bao nhiêu kg|mấy kg|bao nhiêu ký|mấy ký|thùng hàng'], en: ['luggage|baggage|suitcase|bags|heavy bag'],
          not: 'máy bay|chuẩn bị|tỏi|hải sản|tôm|mực|cua', englishNot: 'plane|flight|garlic'),
      // "Chuyến 10h30 còn không", "về đất liền đi chuyến nào".
      _ferry(FerryPart.times,
          vi: ['chuyến|chuyến tàu', 'còn không|còn chỗ|mấy giờ|chạy|chuyến nào|sớm|sớm nhất|cuối|đầu|tiếp theo|kế tiếp|về|ra đảo|hôm nay|ngày mai|mai|sáng|chiều|10h30|7h15'],
          en: ['boat|ferry|sailing', 'next|first|last|leave|leaving|depart|schedule'],
          not: 'chuyến đi|giá|bao nhiêu tiền|chuyến bay|lỡ|trễ', englishNot: 'price|cost|miss|missed'),
      _ferry(FerryPart.times,
          vi: ['về đất liền|về lại đất liền|vào đất liền|vô đất liền|vào bờ|về bờ|vô bờ|rời đảo|ra đảo', 'mấy giờ|chuyến|giờ nào|lúc nào|hôm nay|mai|ngày mai|sáng|chiều|được chưa|khi nào'],
          en: ['to the mainland|leave the island', 'when|time|today|tomorrow'], not: 'giá|bao xa|mất bao lâu|cách'),
      _lesson(
        vi: ['bầu|có bầu|mang bầu|mang thai|có thai|bà bầu|thai|bệnh tim|huyết áp|mới mổ', 'tàu|đi|ra đảo|được không|thuốc'],
        en: ['pregnant|heart condition|high blood pressure', 'ferry|boat|travel|go|can'], //
        say: (
          'Bạn hỏi bác sĩ trước khi đi, vì tàu cao tốc lắc khi có sóng.\n\n• Chọn ngày biển êm, ngồi giữa tàu\n• Báo nhân viên trên tàu để được giúp khi lên xuống\n• Không tự uống thuốc chống say khi chưa hỏi bác sĩ, dược sĩ\n\nMình chưa có quy định riêng của tàu cho trường hợp này, bạn gọi cảng hỏi thêm.',
          'Ask your doctor before you travel, because the speedboat rocks in the waves.\n\n• Choose a calm day and sit in the middle\n• Tell the crew so they can help you on and off\n• Do not take seasickness medicine without asking a doctor or pharmacist\n\nI do not have the boat rules for this case, so call the port to ask.'
        ),
        route: '/booking?seg=tau',
        calls: () => [callPort()],
        followUps: const ['Lịch tàu hôm nay', 'Số khẩn cấp'],
        englishFollowUps: const ['Ferry times today', 'Emergency numbers'],
      ),
      _ferry(FerryPart.pets, vi: ['chó|mèo|chó mèo|thú cưng|vật nuôi|thú nuôi', 'tàu|mang|đem|dắt|đi cùng|theo'], en: ['dog|cat|pet|pets']),
      _ferry(FerryPart.kids,
          vi: ['trẻ em|em bé|bé|trẻ nhỏ|con nít|con|tuổi|trẻ', 'vé|vé tàu|mua vé|tàu'], en: ['child|children|kids|kid|baby|toddler|infant', 'ticket|tickets|fare|ferry|boat'],
          not: 'đảo bé', englishNot: 'dao be|small island'),
      _ferry(FerryPart.early,
          vi: ['cảng|bến|tàu|bến tàu|ga', 'trước bao lâu|sớm bao lâu|trước mấy|trước bao nhiêu|đến sớm|có mặt|ra sớm|tới sớm|đến trước|tới trước'],
          en: ['port|ferry|boat|pier|check in', 'how early|early|before the ferry|in advance|arrive']),
      _ferry(FerryPart.access,
          vi: ['sa kỳ|cảng sa kỳ|cảng|bến cảng', 'ở đâu|bao xa|cách|đi từ|từ|đường đi|xe khách|xe buýt|đi thế nào|địa chỉ|mấy km|xa không|đi kiểu gì'],
          en: ['sa ky|sa ky port|port', 'where|how far|how do i get|get to|address|from the airport|airport|bus|train station'],
          not: 'bến đình|chùa|hang|tò vò|lịch tàu|giờ tàu|mấy giờ|từ sa kỳ ra|chuyến|có tàu|gửi xe|số điện thoại',
          englishNot: 'ben dinh|chua|time|first boat|ferry time|parking|phone number|leave'),
      _ferry(FerryPart.access,
          vi: ['sân bay|chu lai|đà nẵng|quảng ngãi|hội an|sài gòn|hà nội', 'ra đảo|ra lý sơn|tới lý sơn|đến lý sơn|đi lý sơn|tới cảng|đến cảng|ra cảng|đi thế nào'],
          en: ['airport|chu lai|da nang|quang ngai city|hoi an|hanoi|saigon', 'get to|to the port|to ly son|to the island|how|coming from|come from|from da nang|arrive at']),
      _ferry(FerryPart.parking,
          vi: ['gửi xe|để ô tô|ô tô gửi|gửi ô tô|để xe ở cảng|giữ xe|đậu xe|đỗ xe|bãi giữ xe|bãi gửi xe'], en: ['park my car|park the car|car park|parking|leave my car'], not: 'thới lới', englishNot: 'thoi loi'),
      _ferry(FerryPart.missed, vi: ['lỡ|trễ|nhỡ|muộn|không kịp', 'tàu|chuyến|chuyến tàu'], en: ['miss|missed|late for', 'ferry|boat']),
      _lesson(
        vi: ['cảng|bến|cảng sa kỳ|bến đình|phòng vé|nhà tàu|hãng tàu', 'số điện thoại|điện thoại|liên hệ|hotline|gọi|số|zalo'],
        en: ['port|ticket office|ferry office', 'phone|phone number|number|contact|call'],
        not: 'bưu điện', //
        reply: (_) => Reply(
          say('Số hai cảng:\n\n• Cảng Sa Kỳ (đất liền): ${PortInfo.saKyPhoneLabel}\n• Cảng Bến Đình (Lý Sơn): ${PortInfo.benDinhPhoneLabel}',
              'The two ports:\n\n• Sa Kỳ port (mainland): ${PortInfo.saKyPhoneLabel}\n• Bến Đình port (Lý Sơn): ${PortInfo.benDinhPhoneLabel}'),
          note: say('Hỏi giờ tàu ra đảo thì gọi Sa Kỳ, hỏi tàu về thì gọi Bến Đình.', 'Call Sa Kỳ for ferries to the island, and Bến Đình for ferries back.'),
          route: '/booking?seg=tau', calls: [callPort(), callIslandPort()], //
          followUps: AppLanguage.english ? const ['Ferry times today', 'How do I buy a ferry ticket?'] : const ['Lịch tàu hôm nay', 'Mua vé tàu ở đâu?'],
          about: say('cảng', 'port'),
        ),
      ),
      _lesson(
        vi: ['bến tàu|bến cảng|cảng|cảng bến đình', 'tên gì|tên là gì|cập bến|cập cảng|ở lý sơn|trên đảo|bến nào|cảng nào'],
        en: ['port|pier|harbor', 'which|name|on ly son|arrive at'],
        not: 'cảng cá|số điện thoại|bao xa|cách', //
        say: (
          'Tàu cao tốc chạy từ cảng Sa Kỳ (đất liền) và cập cảng Bến Đình trên Đảo Lớn. Cổng cảng có xe ôm và chỗ cho thuê xe máy.',
          'Speedboats leave from Sa Kỳ port on the mainland and arrive at Bến Đình port on the main island. There are motorbike taxis and rentals at the gate.'
        ),
        route: '/map?point=sight_cang',
      ),
      _lesson(
        vi: ['cho đỡ say|đỡ say|bớt say|khỏi say|ngồi chỗ nào|đỡ lắc|say sóng|say tàu|say tàu xe|say xe|chống say|buồn nôn|ói|thuốc say|bị say|say không|có say|hay say'],
        en: ['seasick|sea sick|seasickness|motion sickness|sick on the boat'], //
        say: (
          'Uống thuốc chống say 30 phút trước khi lên tàu và ngồi giữa tàu, chỗ đó ít lắc nhất. Nhìn ra đường chân trời, đừng nhìn điện thoại.',
          'Take seasickness medicine 30 minutes before boarding and sit in the middle of the boat, where it moves least. Look at the horizon, not at your phone.'
        ),
        note: ('Có bệnh nền hoặc đang mang thai thì hỏi bác sĩ, dược sĩ trước khi uống thuốc.', 'If you have a health condition or are pregnant, ask a doctor or pharmacist before taking medicine.'),
        route: '/handbook',
      ),
      _unknown(
        ('mang xe lên tàu', 'taking a motorbike or car on the ferry'),
        ('Tàu cao tốc chỉ ghi quy định cho khách và hành lý. Bạn gọi cảng Sa Kỳ ${PortInfo.saKyPhoneLabel}, hoặc gửi xe ở cảng rồi thuê xe trên đảo.',
            'The port only lists rules for passengers and luggage. Call Sa Kỳ port at ${PortInfo.saKyPhoneLabel}, or park at the port and rent a motorbike on the island.'),
        vi: ['xe|xe máy|xe hơi|ô tô|xe đạp|phà', 'lên tàu|theo tàu|qua đảo|ra đảo|bằng phà|phà|đi phà'],
        en: ['motorbike|car|bike|bicycle', 'on the ferry|on the boat|onto the ferry|bring my|take my'],
        not: 'thuê|gửi xe', englishNot: 'rent|park', route: '/booking?seg=tau', calls: () => [callPort()], //
      ),
      _lesson(
        vi: ['tàu cá|ghe|ghe cá|ca nô nhỏ|thuê tàu|thuê ca nô|thuê ghe|bao tàu', 'ra đảo|vượt biển|về đất liền|vào bờ|qua đảo|đi|về|thuê'],
        en: ['fishing boat|private boat|hire a boat|small boat|rent a boat'],
        not: 'đảo bé|đảo nhỏ|gặp nạn|câu cá|câu mực', englishNot: 'dao be|small island|sinking', //
        say: (
          'Không thuê tàu cá hoặc ca nô nhỏ để vượt biển, rất nguy hiểm. Chỉ đi tàu khách ở cảng Sa Kỳ và cảng Bến Đình. Tàu khách ngừng thì đó là lúc biển đang động.',
          'Do not hire a fishing boat or a small speedboat to cross the sea, it is very dangerous. Only take the passenger ferries at Sa Kỳ and Bến Đình ports. When they stop, the sea is rough.'
        ),
        route: '/booking?seg=tau',
        calls: () => [callPort()],
        followUps: const ['Lịch tàu hôm nay', 'Kẹt lại đảo thì sao?'],
        englishFollowUps: const ['Ferry times today', 'What if I am stuck on the island?'],
      ),
      _lesson(
        vi: ['giấy tờ|căn cước|cccd|cmnd|chứng minh|hộ chiếu|giấy khai sinh', 'tàu|vé|cần|mang|ra đảo|giấy tờ gì'],
        en: ['id|id card|passport|papers|documents', 'ferry|boat|ticket|need|bring|board'],
        not: 'mất|quên|con dấu|đóng dấu|biên phòng|giấy phép', englishNot: 'lost|stolen|stamp|permit', //
        say: (
          'Mang căn cước hoặc hộ chiếu, cần khi mua vé và khi lên tàu. Nên chụp ảnh giấy tờ lưu trong điện thoại phòng khi mất.',
          'Bring your ID card or passport. You need it to buy a ticket and to board. Keep a photo of it on your phone in case you lose it.'
        ),
        note: ('Trẻ em chưa có căn cước thì hỏi cảng cần giấy tờ gì: ${PortInfo.saKyPhoneLabel}.', 'Ask the port which papers children need: ${PortInfo.saKyPhoneLabel}.'),
        route: '/handbook',
      ),

      // --- Sang Đảo Bé ---
      _lesson(
        vi: [
          'đảo bé|đảo nhỏ|an bình',
          'bằng gì|cách nào|kiểu gì|ca nô|tàu|thuyền|qua|sang|ra|đi kiểu gì|đi thế nào|đi như thế nào|đi sao|làm sao|mấy giờ|giờ|đường đi|bao xa|cách'
        ],
        en: ['dao be|small island', 'how do i get|how to get|get to|boat|boats|speedboat|ferry|go to|how far|way to|reach'],
        not: 'tour|phòng|homestay|khách sạn|quán|ăn|ngủ|lặn|núi lửa|hình thành|chỗ ở',
        englishNot: 'tour|hotel|homestay|room|eat|restaurant|snorkel|stay|sleep', //
        reply: (_) => daoBeReply(),
      ),
      _lesson(
        vi: ['đảo bé|đảo nhỏ', 'ngủ lại|qua đêm|ở lại'],
        en: ['dao be|small island', 'overnight|sleep|stay the night'], //
        reply: (q) => placesReply('stay', q),
      ),
      _lesson(
        vi: ['đảo bé|đảo nhỏ', 'sáng đi|bao lâu|mấy tiếng|mấy giờ là đủ|đủ|nửa ngày|trong ngày|đi về'],
        en: ['dao be|small island', 'how long|how many hours|half a day|enough|day trip'],
        not: 'ca nô|tàu|qua|sang|ra', englishNot: 'boat|get to', //
        say: (
          'Nửa ngày là đủ để đi Bãi Hang, Bãi Sau và tắm biển trên Đảo Bé. Nên đi buổi sáng, sóng thường êm hơn. Muốn yên tĩnh thì ngủ lại một đêm.',
          'Half a day is enough for Bãi Hang, Bãi Sau and a swim on Đảo Bé. Go in the morning, when the sea is usually calmer. For peace and quiet, stay one night.'
        ),
        route: '/sight/sight_daobe',
        followUps: const ['Đi Đảo Bé bằng gì?', 'Chỗ ở trên Đảo Bé'],
        englishFollowUps: const ['How do I get to Đảo Bé?', 'Places to stay on Đảo Bé'],
      ),

      _lesson(
        vi: ['ca nô|tàu|thuyền|đảo bé|áo phao', 'an toàn|nguy hiểm|áo phao|sợ'],
        en: ['boat|boats|ferry|speedboat|life jacket|life jackets', 'safe|safety|dangerous|life jacket|life jackets|scared'],
        not: 'lặn|bơi', englishNot: 'swim|snorkel', //
        say: (
          'Lên tàu, ca nô thì mặc áo phao, ngồi yên và để trẻ ngồi cạnh người lớn.\n\n'
              'App chưa có thông tin của từng ca nô. Trước khi lên, bạn hỏi người chạy ca nô có đủ áo phao không, có cỡ cho trẻ em không.',
          'On the ferry or boat, wear a life jacket, stay seated and keep children next to an adult.\n\n'
              'The app has no details about each boat. Before you get on, ask the boat owner if there are enough life jackets, including child sizes.'
        ),
        note: ('Biển động thì tàu và ca nô nghỉ. Thấy sóng lớn thì đừng cố đi.', 'Ferries and boats stop when the sea is rough. Do not push to go if the waves are big.'),
        route: '/booking?seg=tau', calls: () => [callIslandPort()], //
        followUps: const ['Thời tiết hôm nay', 'Đi Đảo Bé bằng gì?'],
        englishFollowUps: const ['Weather today', 'How do I get to Đảo Bé?'],
      ),

      // --- Đặt chỗ, trả tiền ---
      _lesson(
        vi: ['đặt phòng|giữ phòng|giữ chỗ|đặt chỗ|đặt bàn|đặt tour|đặt xe|book|booking', 'app|online|trực tuyến|qua mạng|thế nào|làm sao|cách|được không|ở đây'],
        en: ['book|booking|reserve|reservation', 'app|online|how|here|in the app'],
        not: 'vé tàu|vé', englishNot: 'ferry|boat|ticket', //
        say: (
          'App giúp bạn tìm và gọi thẳng cho cơ sở, chưa giữ chỗ hộ.\n\n• Mở mục Chỗ ở, Ăn uống, Tour hoặc Di chuyển, chọn một nơi\n• Bấm Gọi điện hoặc Nhắn Zalo để hỏi giá và giữ chỗ',
          'The app helps you find a place and contact it directly. It does not book for you yet.\n\n• Open Stays, Dining, Tours or Transport and choose a place\n• Tap Call or Chat on Zalo to ask the price and book'
        ),
        note: ('Hỏi rõ tiền cọc và cách huỷ trước khi chuyển tiền.', 'Ask about the deposit and cancellation before you pay.'),
        route: '/booking?seg=stay',
        followUps: const ['Chỗ ở trên đảo', 'Thuê xe máy ở đâu?'],
        englishFollowUps: const ['Places to stay', 'Where can I rent a motorbike?'],
      ),
      _lesson(
        vi: ['thanh toán|trả tiền|chuyển tiền|momo|ví điện tử', 'app|trong app|qua app|ở đây|online'],
        en: ['pay|payment|payments', 'app|in the app|online|here'],
        not: 'ai trả tiền|chia tiền', englishNot: 'who pays', //
        say: (
          'App chưa có thanh toán. Bạn trả tiền thẳng cho cơ sở, và mua vé tàu ở phòng vé hoặc cangsaky.com.vn.',
          'The app does not take payments yet. Pay the business directly, and buy ferry tickets at the ticket office or on cangsaky.com.vn.'
        ),
        note: ('Có nơi chỉ nhận tiền mặt, nên mang theo đủ.', 'Some places only take cash, so bring enough.'),
        route: '/booking?seg=stay',
      ),

      // --- Ăn uống ---
      _unknown(('quán chay', 'vegetarian restaurants'),
          ('Bạn gọi quán hỏi trước xem có món rau, đậu hũ nấu riêng không. Dịp rằm, hỏi thêm ở các chùa.', 'Call a restaurant first and ask for vegetable or tofu dishes.'),
          vi: ['đồ chay|ăn chay|quán chay|cơm chay|món chay|người ăn chay'], en: ['vegetarian|vegan|halal|gluten free'], route: '/booking?seg=eat'),
      _unknown(('giá hải sản theo kg', 'seafood prices per kilo'),
          ('Giá đổi theo ngày và theo mùa. Hãy hỏi giá trước khi gọi món, nhất là tôm hùm, mực, ốc bán theo kg, và cân trước mặt.',
              'Prices change with the day and season. Ask the price before you order, above all for lobster, squid and sea snails sold by the kilo, and have it weighed in front of you.'),
          vi: ['hải sản|tôm hùm|tôm|cua|mực|ốc|cá|nhum', 'kg|ký|1kg|1 ký|cân|một ký|một kg'], en: ['seafood|lobster|crab|squid|fish|snails', 'kilo|kg|per kilo|weight'],
          not: 'lên tàu|khô|hành lý', route: '/booking?seg=eat'),
      _lesson(
        vi: ['món ngon|món đặc sản|món gì|món nào|nên thử|thử món|đặc sản nên thử|đặc sản ăn|ăn món'],
        en: ['dish|dishes|local food|what food|must try|should i try|specialty food|try'], //
        not: 'mua|quà|mang về', englishNot: 'buy|take home',
        say: (
          'Nên thử các món này, theo giới thiệu của quán trong app:\n\n• Gỏi tỏi: quán Xuân Truyền, nhà hàng Long Hiền\n• Cháo nhum, sò điệp nướng mỡ hành: nhà hàng Long Hiền\n'
              '• Gỏi rong biển, chả cuốn rau câu: quán Xuân Truyền\n• Ốc hương nướng: quán ốc Chị Tư\n• Bánh ít lá gai: hỏi mua ở chợ',
          'Try these, from the restaurants in the app:\n\n• Garlic shoot salad: Xuân Truyền, Long Hiền\n• Sea urchin porridge, grilled scallops: Long Hiền\n'
              '• Seaweed salad, agar rolls: Xuân Truyền\n• Grilled sea snails: Chị Tư\n• Ramie leaf cakes: ask at the market'
        ),
        note: ('Món thay đổi theo mùa, nên gọi hỏi trước.', 'Dishes change with the season, so call first.'),
        route: '/booking?seg=eat',
        followUps: const ['Quán hải sản', 'Đặc sản nào nên mua?'],
        englishFollowUps: const ['Seafood restaurants', 'What should I buy to take home?'],
      ),

      _lesson(
        vi: ['hải sản|cá|tôm|mực|cua|ghẹ|ốc|nhum|rau', 'mua', 'ở đâu|chỗ nào|tươi|sống|chợ'],
        en: ['seafood|fish|squid|shrimp|crab', 'buy', 'where|fresh|market'],
        not: 'khô|vỏ ốc|làm quà', englishNot: 'dried', //
        reply: (_) => pointReply(Geo('shop_market', null, mapPoints.firstWhere((p) => p.id == 'shop_market'))),
      ),

      // --- Đi lại ---
      _unknown(('chỗ thuê ô tô', 'car rental'),
          ('Trên đảo khách thường đi xe máy, hoặc xe điện có tài xế nếu đi đông người.', 'Most visitors ride motorbikes, or take the electric cart with a driver if they are a group.'),
          vi: ['ô tô|xe hơi|xe 4 chỗ|xe 7 chỗ|xe 16 chỗ', 'thuê|có|đi'], en: ['car|cars|van', 'rent|hire|rental'], not: 'lên tàu|gửi|đậu|đỗ|mang|phà', englishNot: 'park|ferry|electric', route: '/booking?seg=bike'),
      _lesson(
        vi: ['đi một mình|du lịch một mình|solo|đi 1 mình|1 mình|một mình|phượt một mình|con gái đi'], en: ['alone|solo|by myself'],
        not: 'phòng|ngủ', englishNot: 'room|single', //
        say: (
          'Đi một mình được, chỉ cần thêm vài thói quen:\n\n• Báo nơi ở biết bạn định đi đâu, mấy giờ về\n• Không tắm biển, không leo núi một mình\n• Chạy xe chậm, về trước khi trời tối\n• Lưu số nơi ở và số khẩn cấp trong điện thoại',
          'You can travel alone. A few habits help:\n\n• Tell the place where you stay where you are going and when you will be back\n• Do not swim or climb alone\n• Ride slowly and be back before dark\n• Keep the number of your stay and the emergency numbers in your phone'
        ),
        route: '/handbook',
        followUps: const ['Số khẩn cấp', 'Chỗ ở trên đảo'],
        englishFollowUps: const ['Emergency numbers', 'Places to stay'],
      ),
      _lesson(
        vi: ['taxi|grab|xe ôm|xe công nghệ|xe đưa đón'], en: ['taxi|taxis|grab|uber|cab'],
        not: 'sân bay|chu lai|quảng ngãi', //
        say: (
          'Cổng cảng Bến Đình có nhiều xe ôm. Mình chưa có số của hãng taxi nào trên đảo.\n\nXe điện có tài xế chở quanh đảo thì có số trong app.',
          'There are many motorbike taxis at the gate of Bến Đình port. I do not have a number for a car taxi on the island.\n\nThe app has the number of an electric cart with a driver that goes around the island.'
        ),
        note: ('Hỏi giá trước khi lên xe.', 'Agree on the price before you get on.'),
        route: '/booking?seg=bike',
        followUps: const ['Có xe điện không?', 'Thuê xe máy ở đâu?'],
        englishFollowUps: const ['Electric cart', 'Where can I rent a motorbike?'],
      ),
      _lesson(
        vi: ['vòng đảo|vòng quanh đảo|quanh đảo|hết đảo|một vòng đảo|chạy quanh', 'bao lâu|mấy tiếng|mấy km|bao nhiêu km|bao xa|mất|hết|dài'],
        en: ['around the island|round the island|whole island|loop|coast road', 'how long|how far|how many km|drive|ride|hours'],
        not: 'tour|giá|tiền', englishNot: 'tour|cost|price', //
        reply: (_) => aroundIslandReply(),
      ),
      _lesson(
        vi: ['bằng lái|giấy phép lái xe|giấy phép lái|gplx|bằng lái xe|không có bằng|cần bằng|có bằng'],
        en: ['license|licence|driving license|driving licence|driver s license'], //
        say: (
          'Có. Chạy xe máy phải có giấy phép lái xe hợp với loại xe và đội mũ bảo hiểm. Đã uống rượu bia thì không lái.\n\nKhông có bằng thì đi xe điện có tài xế, hoặc xe ôm ở cổng cảng.',
          'Yes. To ride a motorbike you need a licence that is valid in Vietnam for that kind of bike, and a helmet. Do not ride after drinking.\n\nWithout a licence, take the electric cart with a driver or a motorbike taxi from the port gate.'
        ),
        route: '/booking?seg=bike',
        followUps: const ['Có xe điện không?', 'Thuê xe máy ở đâu?'],
        englishFollowUps: const ['Electric cart', 'Where can I rent a motorbike?'],
      ),
      _unknown(('chỗ thuê xe đạp', 'bicycle rental'),
          ('Bạn hỏi nơi đang ở, nhiều nhà có xe cho khách mượn. Đường ven biển ít dốc, còn đường lên Thới Lới rất dốc.',
              'Ask the place where you are staying. The coast road is mostly flat, but the road up Thới Lới is very steep.'),
          vi: ['xe đạp'], en: ['bicycle|bicycles|cycling|push bike'], not: 'lên tàu', englishNot: 'on the ferry', route: '/booking?seg=bike'),
      _lesson(
        vi: ['người lớn tuổi|lớn tuổi|người già|ông bà|ông nội|ông ngoại|bà nội|bà ngoại|70 tuổi|60 tuổi|65 tuổi|75 tuổi|80 tuổi|bố mẹ|ba mẹ|cha mẹ|cao tuổi|cha mẹ già|xe lăn|khó đi lại|đi lại khó|chân yếu'],
        en: ['elderly|older people|grandparents|wheelchair|seniors|cannot walk far'], //
        say: (
          'Người lớn tuổi đi được, nên chọn nơi ít bậc và ít dốc:\n\n• Đi quanh đảo bằng xe điện có tài xế\n• Ngắm ruộng tỏi, Nhà trưng bày Hải đội Hoàng Sa, đình An Vĩnh\n'
              '• Ngắm Cổng Tò Vò từ trên bờ, không xuống ghềnh đá\n\nNgồi giữa tàu cho đỡ lắc.',
          'Older visitors can enjoy the island. Choose places with few steps:\n\n• Go around the island by electric cart with a driver\n• See the garlic fields, the Hoàng Sa Fleet Museum and An Vĩnh Communal House\n'
              '• Look at Tò Vò Gate from the shore, not from the rocks\n\nSit in the middle of the ferry, where it moves least.'
        ),
        note: ('Chùa Hang phải bước xuống nhiều bậc đá. Đường lên Thới Lới dốc.', 'Chùa Hang has many stone steps going down. The road up Thới Lới is steep.'),
        route: '/booking?seg=bike',
        followUps: const ['Có xe điện không?', 'Bệnh viện ở đâu?'],
        englishFollowUps: const ['Electric cart', 'Where is the hospital?'],
      ),

      // --- Biển, thời tiết, mùa ---
      _lesson(
        vi: ['tắm|bơi|tắm biển|bãi tắm|bãi biển', 'ở đâu|chỗ nào|đâu|bãi nào|được|biển|bãi|đẹp|an toàn'],
        en: ['swim|swimming|beach|beaches', 'where|best|good|safe|can i|which|nice'],
        not: 'nước ngọt|nhà tắm|tắm nắng|đồ bơi|mua', //
        say: (
          'Chỗ tắm được nhiều người chọn là Bãi Hang và Bãi Sau trên Đảo Bé, vào ngày biển êm.\n\n• Chỉ tắm ở bãi có người, hỏi người dân chỗ nào tắm được hôm đó\n• Tránh đá ngầm và dòng chảy xiết\n• Mang giày đi biển, đá ở đây sắc',
          'Most people swim at Bãi Hang and Bãi Sau beaches on Đảo Bé, on calm days.\n\n• Only swim where other people are, and ask local people where it is safe that day\n• Keep away from rocks under the water and strong currents\n• Wear water shoes, the rocks are sharp'
        ),
        note: ('Không tắm khi sóng cao trên 1,5 m hoặc có cờ đỏ.', 'Do not swim when waves are over 1.5 m or a red flag is up.'),
        route: '/sight/sight_baihang',
        followUps: const ['Đi Đảo Bé bằng gì?', 'Thời tiết hôm nay'],
        englishFollowUps: const ['How do I get to Đảo Bé?', 'Weather today'],
      ),
      KnowledgeEntry(
        keywords: const [
          'thời tiết hôm nay', 'thời tiết', 'trời hôm nay', 'dự báo', 'dự báo thời tiết', 'nhiệt độ', 'bao nhiêu độ', 'mấy độ', 'trời thế nào', 'trời sao', 'trời có mưa', 'có mưa không', //
          'có nắng không', 'sóng cao', 'sóng lớn không', 'gió cấp mấy', 'gió mạnh không', 'biển êm không', 'biển có êm', 'êm không', 'sóng to không', 'biển hôm nay', 'hôm nay biển', 'biển thế nào', 'biển sao rồi', 'trời có lạnh', 'có lạnh không', 'có nóng không', 'nắng không', 'trời thế',
        ],
        live: LiveTopic.weather,
        route: '/home',
        followUps: const ['Lịch tàu hôm nay', 'Mùa nào đẹp nhất?'],
        english: (
          keywords: const [
            'weather', 'weather today', 'forecast', 'temperature', 'how hot', 'how cold', 'is it raining', 'will it rain', 'how high are the waves', //
            'wave height', 'windy today', 'is the sea calm', 'sea rough', 'sea calm', 'rough today', 'how is the sea', 'waves today', 'sea conditions', 'is it hot', 'is it cold', 'is it windy',
          ],
          answer: '',
          followUps: const ['Ferry times today', 'When is the best season?'],
        ),
      ),

      // --- Lịch sử, con số ---
      _lesson(
        vi: ['người dân|dân đảo|dân ở đây|đàn ông|phụ nữ|người ở đây|bà con|dân lý sơn|người lý sơn|dân', 'làm nghề|nghề gì|sống bằng|làm gì|nghề'],
        en: ['people|locals|islanders|residents', 'do for a living|jobs|job|work|live on'], //
        say: (
          'Bà con sống chủ yếu bằng nghề biển và trồng hành, tỏi. Ở Lăng Chánh, ngư dân vẫn làm lễ xuống nghề đầu mùa và lễ tạ ơn cuối mùa.',
          'People on the island mostly fish and grow shallots and garlic. At Lăng Chánh, fishermen still hold a ceremony when the season opens and another to give thanks when it ends.'
        ),
        route: '/listen/story_hanhtoi',
        followUps: const ['Mùa tỏi khi nào?', 'Lễ hội trên đảo'],
        englishFollowUps: const ['When is the garlic season?', 'Festivals'],
      ),
      _lesson(
        vi: ['buổi tối|tối|ban đêm|đêm|về đêm', 'chơi|chơi gì|vui|làm gì|đi đâu|có gì|bar|karaoke'],
        en: ['at night|evening|nightlife|bar|bars|karaoke|tonight', 'do|fun|go|what|any|where'],
        not: 'phòng|ngủ|tàu|ngày 1 đêm|ngày 2 đêm|ăn', englishNot: 'eat|stay|sleep|room|ferry|dinner', //
        reply: (_) {
          final open = placesReply('eat', Question(say('quán ăn buổi tối', 'dinner restaurant')));
          return Reply(
              '${say('App chưa có thông tin về chỗ vui chơi buổi tối. Bạn có thể ngắm hoàng hôn ở Cổng Tò Vò rồi đi ăn.', 'The app has no nightlife information yet. You could watch the sunset at Tò Vò Gate and then have dinner.')}\n\n${open.body}',
              note: open.note, route: open.route,
              followUps: AppLanguage.english ? const ['What time is sunset?', 'What dishes should I try?'] : const ['Hoàng hôn mấy giờ?', 'Nên thử món gì?'],
              about: open.about);
        },
      ),
      _lesson(
        vi: ['cù lao ré|tên cũ|tên gốc|tên xưa|tên khác|tên gọi', 'đảo|lý sơn|vì sao|tại sao|là gì|gọi|cù lao ré|cũ'],
        en: ['cu lao re|old name|original name|other name'],
        not: 'đảo bé', //
        say: (
          'Tên cũ của Lý Sơn là Cù Lao Ré. "Cù lao" là hòn đảo. Cây ré từng mọc dày trên đảo, và có mặt trong chuyện kể về những người Việt đầu tiên ra đây lập làng.',
          'The old name of Lý Sơn is Cù Lao Ré. "Cù lao" means island. Ré, a plant of the ginger family, once grew thickly here, and it appears in the story of the first Vietnamese settlers.'
        ),
        note: ('Theo sách Địa chí huyện Lý Sơn, 2024.', 'From the book Địa chí huyện Lý Sơn, 2024.'),
        route: '/listen',
        followUps: const ['Đội Hoàng Sa là gì?', 'Đảo hình thành thế nào?'],
        englishFollowUps: const ['Hoàng Sa fleet', 'How was the island formed?'],
      ),
      _lesson(
        vi: ['đảo|lý sơn|đảo lớn', 'rộng bao nhiêu|diện tích|rộng|to bao nhiêu|lớn bao nhiêu|lớn cỡ nào|bao lớn|mấy km2|to cỡ nào'],
        en: ['island|ly son', 'how big|how large|area|size'],
        not: 'đảo bé|chùa|hang|cổng|núi', englishNot: 'dao be|small island|cave|gate', //
        say: (
          'Lý Sơn rộng khoảng 10,4 km², gồm Đảo Lớn và Đảo Bé. Riêng Đảo Bé khoảng 0,67 km².',
          'Lý Sơn covers about 10.4 km², the main island and Đảo Bé together. Đảo Bé alone is about 0.67 km².'
        ),
        route: '/map',
        followUps: const ['Đi vòng đảo bao xa?', 'Đảo có bao nhiêu người?'],
        englishFollowUps: const ['How far around the island?', 'How many people live here?'],
      ),
      _lesson(
        vi: ['dân số|bao nhiêu dân|bao nhiêu người|mấy người|đông dân', 'đảo|lý sơn|sống|ở|dân|dân số'],
        en: ['population|how many people|people live'],
        not: 'đảo bé|đội|hoàng sa|tàu|phòng', englishNot: 'dao be|small island|room|boat', //
        say: (
          'Năm 2020, Lý Sơn có khoảng 18.900 người. Hồ sơ đô thị năm 2025 ghi hơn 25.800, tính cả người đến ở tạm. Đảo Bé có khoảng 500 người.',
          'In 2020 about 18,900 people lived on Lý Sơn. A 2025 urban report counts over 25,800, including people who stay for a while. About 500 people live on Đảo Bé.'
        ),
        note: ('Theo sách Địa chí huyện Lý Sơn, 2024, và đề án đô thị loại III.', 'From the book Địa chí huyện Lý Sơn, 2024, and the class III urban plan.'),
        route: '/home',
        followUps: const ['Đảo rộng bao nhiêu?', 'Lý Sơn ở đâu?'],
        englishFollowUps: const ['How big is the island?', 'Where is Lý Sơn?'],
      ),
      _lesson(
        vi: ['đảo|lý sơn|núi lửa', 'hình thành|từ đâu mà có|sinh ra|bao nhiêu núi lửa|mấy núi lửa|mấy ngọn|mấy ngọn núi|bao nhiêu ngọn|những núi lửa|các núi lửa|ngũ hành sơn'],
        en: ['island|volcano|volcanoes|ly son', 'formed|how many volcanoes|how did|created|born'],
        not: 'thới lới|giếng tiền|hòn|tò vò|đảo bé|chùa', englishNot: 'thoi loi|gieng tien|hon|to vo|dao be', //
        say: (
          'Núi lửa tạo nên cả hòn đảo, khoảng 1 triệu năm trước. Trên Đảo Lớn có năm núi lửa: Thới Lới (169 m, cao nhất), Hòn Sỏi, Hòn Tai, Giếng Tiền và Hòn Vung. Đảo Bé có thêm ba miệng núi lửa.',
          'Volcanoes built the whole island about 1 million years ago. The main island has five: Thới Lới (169 m, the highest), Hòn Sỏi, Hòn Tai, Giếng Tiền and Hòn Vung. Đảo Bé has three more craters.'
        ),
        route: '/listen/story_nuilua',
        followUps: const ['Đỉnh Thới Lới', 'Giếng Tiền'],
        englishFollowUps: const ['Thới Lới Peak', 'Giếng Tiền'],
      ),
      for (final (vi, en, group, title) in [
        ('chùa|đình|đền|lăng|miếu|dinh|chùa chiền|đình chùa', 'temple|temples|pagoda|pagodas|shrine|shrines', SightGroup.temple, ('Đình, chùa, lăng trên đảo', 'Temples and shrines on the island')),
        ('di tích hoàng sa|dấu tích hoàng sa|di tích', 'hoang sa sites|heritage sites|historic sites|historical places', SightGroup.hoangSa, ('Dấu tích Hoàng Sa trên đảo', 'Hoàng Sa sites on the island')),
      ])
        _lesson(
          vi: [vi, 'nào|những|các|mấy|bao nhiêu|danh sách|có gì|ở đâu'],
          en: ['$en|', 'which|list|what|any|where|how many|are there'],
          not: 'bậc|bậc thang|tuổi|cột|gian|thờ ai',
          reply: (_) {
            final list = sights.where((s) => s.group == group).toList();
            return Reply(
              '${AppLanguage.english ? title.$2 : title.$1}:\n\n${list.take(6).map((s) => '• ${s.shownName}').join('\n')}'
              '${list.length > 6 ? '\n\n${say('Còn ${list.length - 6} nơi nữa trong trang Điểm đến.', '${list.length - 6} more on the page Places to see.')}' : ''}',
              note: say('Đây là nơi thờ tự: mặc kín đáo và giữ yên lặng.', 'These are places of worship. Dress modestly and keep quiet.'),
              route: '/sights',
              followUps: AppLanguage.english ? const ['Chùa Hang', 'Hoàng Sa fleet'] : const ['Chùa Hang', 'Đội Hoàng Sa là gì?'],
            );
          },
        ),
      _lesson(
        vi: ['mặc|mặc gì|trang phục|quần áo|ăn mặc', 'chùa|đình|đền|lăng|gì|thế nào|mang'],
        en: ['wear|dress|clothes|dress code'], //
        say: (
          'Vào đình, chùa, lăng: mặc kín đáo, che vai và gối, giữ yên lặng.\n\nĐi chơi ngoài trời: áo dài tay chống nắng, mũ, giày hoặc dép bám tốt. Buổi tối gần biển có gió, nên mang áo khoác mỏng.',
          'In temples and pagodas, dress modestly, cover your shoulders and knees, and keep quiet.\n\nOutdoors, wear long sleeves for the sun, a hat and shoes with a good grip. It is windy by the sea in the evening, so bring a light jacket.'
        ),
        route: '/handbook',
        followUps: const ['Cần mang theo gì?', 'Chùa Hang'],
        englishFollowUps: const ['What should I pack?', 'Chùa Hang'],
      ),

      // --- Đặc sản ---
      _lesson(
        vi: ['tỏi|hành|hành tím|đặc sản|rong biển|nước mắm|hải sản khô|bánh ít', _where],
        en: ['garlic|shallots|souvenirs|gifts|seaweed|fish sauce', 'where|buy|shop'],
        not: 'nào|gì|gỏi|ăn ở|ăn tối|món|san hô|thật|giả|máy bay|trồng ở', englishNot: 'what|real|fake|salad|plane', //
        say: (
          'Tỏi và đặc sản có bán ở chợ An Vĩnh, gần bưu điện, và ở nhiều nhà dân trồng tỏi. App chưa có cửa hàng nào đã xác minh.\n\n'
              '• Chọn hàng ghi rõ tên, địa chỉ nơi bán và có mã tra nguồn gốc\n• Hỏi giá theo kg và cân trước mặt',
          'You can buy garlic and local products at the market in An Vĩnh, near the post office, and from many garlic growers. The app has no verified shop yet.\n\n'
              '• Choose packs with the name and address of the seller and a code to check where it comes from\n• Ask the price per kilo and have it weighed in front of you'
        ),
        route: '/specialties',
        followUps: const ['Chợ ở đâu?', 'Làm sao biết tỏi Lý Sơn thật?'],
        englishFollowUps: const ['Where is the market?', 'How do I know real Lý Sơn garlic?'],
      ),
      _unknown(('giá tỏi, hành và đặc sản hôm nay', 'today\'s prices of garlic and other local products'),
          ('Giá đổi theo mùa và loại củ, tỏi cô đơn đắt hơn tỏi thường. Bạn hỏi vài nơi ở chợ rồi hãy mua, và hỏi giá theo kg.',
              'The price changes with the season and type, and lonely garlic costs more. Compare a few sellers at the market and ask per kilo.'),
          vi: ['tỏi|hành|hành tím|rong biển|nước mắm|đặc sản|hải sản khô|mực khô|bánh ít', 'giá|bao nhiêu|bao nhiêu tiền|mấy tiền|đắt|rẻ'], en: ['garlic|shallots|seaweed', 'price|how much|cost|expensive'],
          not: 'gỏi', englishNot: 'salad', route: '/specialties'),
      _lesson(
        vi: ['tỏi|hành', 'thật|giả|phân biệt|chính gốc|chính hiệu|nhận biết|nguồn gốc|xịn|chuẩn'],
        en: ['garlic|shallots', 'real|fake|genuine|authentic|tell'], //
        say: (
          'Xem nhãn trước: tỏi Lý Sơn có nhãn hiệu tập thể (2009) và chỉ dẫn địa lý (2020). Chọn hàng ghi rõ tên, địa chỉ nơi bán và có mã tra nguồn gốc.\n\n'
              'Tỏi Lý Sơn củ nhỏ vừa, vỏ mỏng và trắng, cay dịu, thơm nhẹ. Nhìn bằng mắt thì khó chắc chắn, nên hỏi người bán tỏi trồng ở đâu.',
          'Check the label first. Lý Sơn garlic has a protected trademark (2009) and geographical indication (2020). Choose packs with the name and address of the seller and a code to check the origin.\n\n'
              'Lý Sơn garlic has small to medium bulbs, thin white skin and a mild taste. It is hard to be sure by looking, so ask where it was grown.'
        ),
        route: '/specialties',
        followUps: const ['Mua tỏi ở đâu?', 'Tỏi cô đơn là gì?'],
        englishFollowUps: const ['Where can I buy garlic?', 'What is lonely garlic?'],
      ),
      _lesson(
        vi: ['tỏi cô đơn|tỏi một|tỏi mồ côi'], en: ['lonely garlic|single clove|single clove garlic|solo garlic'],
        not: 'giá|bao nhiêu|mua ở', englishNot: 'price|how much|buy', //
        say: (
          'Tỏi cô đơn, còn gọi là tỏi một, là củ tỏi chỉ có một tép. Loại này ít nên thường đắt hơn tỏi nhiều tép.',
          'Lonely garlic is a bulb with only one clove. It is rare, so it usually costs more than normal garlic.'
        ),
        route: '/specialties',
        followUps: const ['Mua tỏi ở đâu?', 'Làm sao biết tỏi Lý Sơn thật?'],
        englishFollowUps: const ['Where can I buy garlic?', 'How do I know real Lý Sơn garlic?'],
      ),
      _lesson(
        vi: ['tỏi|rượu tỏi|tỏi đen', 'chữa|trị|bệnh|chữa bệnh|sức khỏe|công dụng|tác dụng|thuốc'], en: ['garlic|black garlic', 'cure|health|medicine|heal|benefits'], //
        say: (
          'Tỏi là thực phẩm và gia vị, không thay thuốc chữa bệnh. Đang uống thuốc hoặc có bệnh thì hỏi bác sĩ trước khi dùng nhiều.',
          'Garlic is a food and a spice. It does not replace medicine. If you are ill or take medicine, ask a doctor before eating a lot of it.'
        ),
        route: '/specialties',
      ),
      _lesson(
        vi: ['tỏi|hành|đặc sản|nước mắm|hải sản|rượu|mắm|quà|rong biển', 'máy bay|xách tay|ký gửi|lên tàu|hãng bay|gửi về'],
        en: ['garlic|fish sauce|seafood|food|souvenirs', 'plane|flight|airline|cabin|hand luggage|ferry'], //
        say: (
          'Nước mắm, rượu, đồ nặng mùi: hỏi hãng bay trước khi mang, nhiều hãng không cho để trong hành lý xách tay. Trên tàu cao tốc, cảng không cho mang đồ ăn nặng mùi, và mỗi khách được 20 kg hành lý.\n\nTỏi khô, hành khô, hải sản khô: gói kín nhiều lớp.',
          'For fish sauce, wine and anything with a strong smell, ask the airline first. Many do not allow it in hand luggage. The ferry does not allow strong-smelling food, and each passenger may bring 20 kg.\n\nWrap dried garlic, shallots and seafood in several layers.'
        ),
        route: '/specialties',
      ),
      _lesson(
        vi: ['tỏi|hành|mùa tỏi|mùa hành', 'mùa|tháng mấy|khi nào|thu hoạch|trồng|vụ'], en: ['garlic|shallots', 'season|harvest|when|planted|grown'],
        not: 'giá|mua|ai trồng', //
        say: (
          'Tỏi trồng từ khoảng tháng 9 âm lịch và thu hoạch khoảng tháng Giêng âm lịch, tức chừng tháng 2 đến tháng 3 dương lịch. Lúc đó khắp đồng phơi tỏi, chụp ảnh rất đẹp.',
          'Garlic is planted around the 9th lunar month and harvested around the 1st, which is about February to March. The fields are full of drying garlic then and make great photos.'
        ),
        route: '/sight/sight_toi',
        followUps: const ['Ruộng tỏi', 'Mua tỏi ở đâu?'],
        englishFollowUps: const ['Garlic fields', 'Where can I buy garlic?'],
      ),
      _lesson(
        vi: ['san hô|vỏ ốc|sao biển|ốc biển', 'mua|lấy|mang về|nhặt|hái|đem về|quà|bẻ|chạm|đạp|đứng|sờ'], en: ['coral|shells|starfish', 'buy|take|bring home|touch|stand|pick|souvenir'], //
        say: (
          'Không mua, không lấy và không chạm vào san hô, dù còn sống hay đã chết. San hô là sinh vật sống, lớn rất chậm, và tự lấy san hô có thể bị phạt.\n\nKhi lặn, đừng đứng lên san hô. Dùng kem chống nắng khoáng chất hoặc mặc áo chống nắng.',
          'Do not buy, take or touch coral, living or dead. Coral is alive and grows very slowly, and you can be fined for taking it.\n\nWhen you snorkel, do not stand on it. Use mineral sunscreen or wear a sun shirt.'
        ),
        route: '/handbook',
        followUps: const ['Lặn ngắm san hô', 'Mua gì làm quà?'],
        englishFollowUps: const ['Snorkeling', 'What should I buy to take home?'],
      ),

      _lesson(
        vi: ['mộ gió|mộ gió lính'], en: ['wind tomb|wind tombs|windy tomb|windy tombs|empty tomb|empty tombs'],
        not: 'ở đâu|đường|bao xa', englishNot: 'where|how far|directions', //
        say: (
          'Mộ gió là ngôi mộ không có thi hài. Khi người lính đi Hoàng Sa mất ngoài biển, gia đình nặn hình nhân bằng đất sét để gọi hồn về, rồi chôn thay cho người đã khuất. Ở Âm Linh Tự có mộ lính Hoàng Sa.',
          'A wind tomb is a grave without a body. When a Hoàng Sa sailor was lost at sea, the family made a clay figure to call the soul home and buried it instead. There are graves of Hoàng Sa sailors at Âm Linh Tự.'
        ),
        route: '/listen/story_hoangsa',
        followUps: const ['Âm Linh Tự', 'Đội Hoàng Sa là gì?'],
        englishFollowUps: const ['Âm Linh Tự', 'Hoàng Sa fleet'],
      ),

      // --- Lễ hội: hỏi ngày thì ngày đứng đầu ---
      for (final (name, vi, en) in [
        ('Lễ Khao lề thế lính Hoàng Sa', 'khao lề|khao lề thế lính|lễ khao lề', 'khao le|hoang sa ceremony'),
        ('Lễ hội đua thuyền Tứ linh', 'đua thuyền|tứ linh', 'boat race|boat racing|dragon boat'),
        ('Hội dồi bòng An Hải', 'dồi bòng', 'pomelo game|pomelo'),
      ])
        _lesson(
          vi: [vi, 'khi nào|ngày nào|tháng mấy|tháng nào|bao giờ|hôm nào|lúc nào|mùng mấy|ngày mấy'],
          en: [en, 'when|what day|what date|which day|which month|date'],
          reply: (_) {
            final e = lySonEvents.firstWhere((e) => e.name == name);
            return Reply('${tr(e.name)}: ${tr(e.time)}.\n\n${tr(e.description)}',
                note: say('Có năm ngày lễ thay đổi, nên hỏi trước khi đặt vé.', 'Some years the dates change, so ask before you buy tickets.'),
                route: '/handbook',
                followUps: AppLanguage.english ? const ['Festivals', 'Hoàng Sa fleet'] : const ['Lễ hội trên đảo', 'Đội Hoàng Sa là gì?'],
                about: tr(e.name));
          },
        ),

      // --- Cẩm nang ---
      _lesson(
        vi: ['quẹt thẻ|thẻ tín dụng|visa|chuyển khoản|momo|zalopay|thanh toán|trả thẻ|ví điện tử', 'được không|có|không|bằng|nhận|kiểu gì|thế nào'],
        en: ['credit card|credit cards|pay by card|debit card|visa card|apple pay|card payment', 'accept|can i|do they|take|pay|use'],
        not: 'app', //
        say: (
          'Có nơi chỉ nhận tiền mặt, nên bạn hỏi trước khi dùng dịch vụ. Nên mang đủ tiền mặt cho cả chuyến, nhất là khi sang Đảo Bé.\n\nAgribank có chi nhánh và cây ATM trên Đảo Lớn, nhưng máy có lúc hết tiền.',
          'Some places only take cash, so ask before you order. Bring enough cash for the whole trip, especially if you go to Đảo Bé.\n\nAgribank has a branch and an ATM on the main island, but it sometimes runs out of money.'
        ),
        route: '/handbook',
        followUps: const ['Lần đầu đến Lý Sơn'],
        englishFollowUps: const ['First time on Lý Sơn'],
      ),
      _lesson(
        vi: ['mang gì|mang theo|mang theo gì|đem gì|đem theo|đồ gì|những gì|chuẩn bị gì|chuẩn bị những gì|đồ đạc', 'mang|đem|chuẩn bị|đồ|hành trang'],
        en: ['pack|bring|packing', 'what|list|should|need'],
        not: 'tỏi|san hô|chó|mèo|xe máy|chùa|tàu|máy bay|về nhà|làm quà|mang về',
        englishNot: 'garlic|coral|dog|cat|motorbike|take home|on the ferry|on the boat', //
        say: (
          'Nên mang theo:\n\n• Giấy tờ: căn cước hoặc hộ chiếu, cần khi mua vé tàu\n• Tiền mặt đủ cho cả chuyến\n• Kem chống nắng, mũ, áo dài tay\n• Giày hoặc dép bám tốt\n'
              '• Thuốc cá nhân và thuốc chống say sóng\n• Sạc dự phòng, túi chống nước cho điện thoại',
          'Bring:\n\n• Passport or ID card, needed to buy ferry tickets\n• Enough cash for the whole trip\n• Sunscreen, a hat and long sleeves\n• Shoes with a good grip\n'
              '• Your own medicine and something for seasickness\n• A power bank and a waterproof bag for your phone'
        ),
        route: '/handbook',
        followUps: const ['Lịch tàu hôm nay', 'Hành lý lên tàu'],
        englishFollowUps: const ['Ferry times today', 'Luggage on the ferry'],
      ),
      _handbook('Wi-Fi', vi: ['wifi|wi fi|internet|mạng internet'], en: ['wifi|wi fi|internet'], not: 'mất mạng|không có mạng', englishNot: 'no internet|without internet|offline'),
      _handbook('Sóng điện thoại',
          vi: ['sóng điện thoại|sóng di động|sóng viettel|viettel|vinaphone|mobifone|có sóng|bắt sóng|sóng yếu|4g|5g'],
          en: ['phone signal|mobile signal|signal|coverage|cell service|reception'], not: 'mất sóng|sim|mua', englishNot: 'no signal|sim'),
      _handbook('Điện', vi: ['có điện|mất điện|cúp điện|điện lưới|điện đóm|điện không|sạc pin|điện 24'], en: ['electricity|power cut|power cuts|power outage'], not: 'xe điện|điện thoại'),
      _handbook('Tiết kiệm nước ngọt',
          vi: ['nước ngọt|nước sinh hoạt|nước máy|thiếu nước|nước uống|nước sạch|có nước'], en: ['fresh water|tap water|drinking water|water shortage|enough water'], not: 'giếng|suối'),
      _handbook('Rác thải', vi: ['rác|bỏ rác|vứt rác|đổ rác'], en: ['trash|garbage|rubbish|litter|waste']),
      _handbook('Nhà vệ sinh công cộng', vi: ['nhà vệ sinh|vệ sinh công cộng|toilet|wc|đi vệ sinh'], en: ['toilet|toilets|restroom|bathroom|wc']),
      _handbook('Dòng chảy xa bờ (rip current)',
          vi: ['nước cuốn|dòng chảy|cuốn ra xa|cuốn ra|sóng cuốn|dòng xa bờ|rip current'], en: ['rip current|rip currents|pulled out|swept out|strong current']),
      _handbook('Chống nắng', vi: ['kem chống nắng|chống nắng|cháy nắng'], en: ['sunscreen|sun cream|sunburn|sun protection']),
      _handbook('Giày dép', vi: ['giày|dép|giày dép'], en: ['shoes|footwear|sandals|boots']),
      _handbook('Tôn trọng văn hóa địa phương', vi: ['chụp ảnh người|văn hóa địa phương|phong tục|kiêng|kiêng kỵ|cấm kỵ'], en: ['customs|local culture|etiquette|taboo']),
      _handbook('Lặn ngắm san hô', vi: ['lặn', 'an toàn|nguy hiểm|lưu ý|không biết bơi|biết bơi'], en: ['snorkel|snorkeling|dive|diving', 'safe|dangerous|safety|cannot swim|can t swim']),
      _lesson(
        vi: ['đông không|đông khách|đông người|vắng|cao điểm|vắng khách|kín phòng'], en: ['crowded|busy|peak season|quiet season|high season|low season'],
        not: 'tháng', //
        say: (
          'Đông nhất là dịp 30/4–1/5 và tháng 6–7. Lúc đó nên đặt phòng và vé tàu trước 2–4 tuần.\n\nTháng 9 đến tháng 11 vắng khách và giá phòng thấp hơn, nhưng sóng lớn.',
          'The busiest times are 30 April to 1 May and June to July. Book rooms and ferry tickets 2 to 4 weeks ahead.\n\nSeptember to November is quiet and rooms cost less, but the sea is rougher.'
        ),
        route: '/handbook',
        followUps: const ['Mùa nào đẹp nhất?', 'Chỗ ở trên đảo'],
        englishFollowUps: const ['When is the best season?', 'Places to stay'],
      ),
      _lesson(
        vi: ['hiệu thuốc|nhà thuốc|tiệm thuốc|quầy thuốc|mua thuốc'], en: ['pharmacy|drugstore|chemist|buy medicine'],
        not: 'say sóng|say tàu', //
        reply: (_) => utilityPlaces('pharmacy').isNotEmpty
            ? utilityReply('pharmacy', say('Nhà thuốc có trong app:', 'Pharmacies in the app:'),
                note: say('Nên gọi hỏi trước. Cần khám bệnh hoặc cấp cứu, bạn tới Trung tâm Y tế Quân dân y, gần cảng Bến Đình, hoặc gọi ${IslandNumbers.medical}.',
                    'Call before you go. For a doctor or an emergency, go to the Medical Center near Bến Đình port, or call ${IslandNumbers.medical}.'),
                followUps: AppLanguage.english ? const ['Emergency numbers', 'What should I pack?'] : const ['Số khẩn cấp', 'Cần mang theo gì?'])
            : Reply(
                say('Mình chưa có địa chỉ nhà thuốc nào trên đảo. Cần thuốc hoặc khám bệnh, bạn tới Trung tâm Y tế Quân dân y, gần cảng Bến Đình, hoặc gọi ${IslandNumbers.medical}.',
                    'I do not have the address of a pharmacy on the island. For medicine or a doctor, go to the Medical Center near Bến Đình port, or call ${IslandNumbers.medical}.'),
                note: say('Thuốc uống hằng ngày nên mang đủ từ nhà.', 'Bring enough of your daily medicine from home.'),
                route: '/map?point=health_center', calls: [callHealth(), call115()], //
                followUps: AppLanguage.english ? const ['Emergency numbers', 'What should I pack?'] : const ['Số khẩn cấp', 'Cần mang theo gì?'],
              ),
      ),

      // --- Điều chưa có thông tin, chỉ nơi hỏi ---
      _unknown(('nơi bán SIM', 'where to buy a SIM card'), ('Nên mua SIM ở đất liền trước khi ra đảo. Trên đảo thì hỏi bưu điện ở An Vĩnh.', 'Buy one on the mainland before you come. On the island, ask at the post office in An Vĩnh.'),
          vi: ['sim|esim|thẻ cào|nạp thẻ'], en: ['sim|sim card|esim'], route: '/map?point=util_post'),
      _unknown(
          ('quy định bay flycam', 'the rules for flying a drone'),
          ('Lý Sơn là đảo tiền tiêu, nên đừng bay khi chưa hỏi. Bạn gọi Đồn Biên phòng ${IslandNumbers.borderGuard}.',
              'Lý Sơn is an outpost island, so do not fly before you ask. Call the border guard at ${IslandNumbers.borderGuard}.'),
          vi: ['flycam|drone|máy bay không người lái|fly cam'], en: ['drone|drones|flycam'], calls: () => [callBorderGuard()]),
      _unknown(('chỗ cắm trại', 'camping places'), ('Bạn hỏi nơi đang ở hoặc Công an Lý Sơn ${IslandNumbers.police} trước, vì ven biển có gió mạnh và có chỗ không cho ở lại đêm.',
              'Ask the place where you are staying or Lý Sơn police at ${IslandNumbers.police} first. The coast is windy and some places do not allow overnight stays.'),
          vi: ['cắm trại|dựng lều|lều trại|camping|ngủ lều|thuê lều|lều'], en: ['camping|camp|camp on the beach|tent']),
      _unknown(
          ('giấy phép cho khách nước ngoài', 'permits for foreign visitors'),
          ('Hãy mang hộ chiếu và thị thực còn hạn, rồi gọi hỏi trước Đồn Biên phòng ${IslandNumbers.borderGuard} hoặc nơi bạn sẽ ở.',
              'Bring your passport and a valid visa, and ask the border guard at ${IslandNumbers.borderGuard} or the place where you will stay before you come.'),
          vi: ['người nước ngoài|khách nước ngoài|khách tây|người ngoại quốc|việt kiều', 'giấy phép|được không|xin phép|thủ tục|cần gì|vào được|đi được|có được|được ra|được đi'],
          en: ['foreigner|foreigners|foreign|tourists|visa', 'permit|permission|allowed|visa|need|special|visit|go|come|travel'],
          calls: () => [callBorderGuard()]),

      // --- Lịch trình ---
      _lesson(
        vi: ['1 ngày|một ngày|trong ngày|đi về trong ngày', 'kịp|đủ|được không|đi được|có nên|về kịp'],
        en: ['1 day|one day|day trip|same day', 'enough|possible|can i|worth|is'],
        not: 'đảo bé', englishNot: 'dao be|small island', //
        say: (
          'Đi trong 1 ngày được, nếu ra chuyến sáng sớm và về chuyến chiều. Thời gian đó đủ để đi một vòng Đảo Lớn. Muốn sang Đảo Bé thì nên ở lại ít nhất một đêm.',
          'You can do it in 1 day if you take an early ferry out and an afternoon ferry back. That is enough for a loop of the main island. For Đảo Bé, stay at least one night.'
        ),
        note: ('Biển động có thể kẹt lại đảo. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.', 'Rough sea can leave you stuck on the island. Please check with Sa Kỳ port before you travel.'),
        route: '/itinerary',
        followUps: const ['Lịch tàu hôm nay', 'Lập lịch 1 ngày'],
        englishFollowUps: const ['Ferry times today', 'Plan 1 day'],
      ),
      KnowledgeEntry(
        keywords: const ['mấy ngày', 'đi mấy ngày', 'bao nhiêu ngày', 'mấy ngày là đủ', 'lịch trình', 'lịch trình mẫu', '2 ngày 1 đêm', '3 ngày 2 đêm', '1 ngày', '2 ngày', '3 ngày'],
        needs: const [],
        reply: itineraryReply,
        route: '/itinerary',
        english: (
          keywords: const ['how many days', 'what to do in one day', 'what to do in 1 day', 'what to do in 2 days', 'what to do in two days', 'day trip', 'itinerary', 'itineraries', 'sample plan', '1 day', '2 days', '3 days', 'one day', 'two days', 'three days', 'days do i need', 'how long should i stay', 'how long should we stay', 'how long to stay', 'how long do i need'],
          answer: '',
          followUps: const [],
        ),
      ),

      // --- App và trợ lý ---
      _lesson(
        vi: ['homestay|khách sạn|quán|nhà hàng|cơ sở|tour|cho thuê xe|dịch vụ|nhà nghỉ', 'đăng|đăng ký|đăng kí|hợp tác|đưa lên|đưa vào|quảng cáo|đối tác|của tôi|của mình|của em|nhà tôi|nhà mình'],
        en: ['my homestay|my hotel|my restaurant|my business|my shop|list my|partner|advertise'],
        not: 'đặt|gần|tạo tài khoản', //
        say: (
          'Bạn mở tab Cá nhân, bấm "Dành cho cơ sở dịch vụ", đăng nhập rồi gửi yêu cầu. Người quản trị duyệt xong thì bạn tự sửa được giá, giờ mở cửa và tình trạng còn phòng.',
          'Open the Profile tab, tap "For local businesses", sign in and send a request. Once it is approved, you can update your own prices, hours and availability.'
        ),
        route: '/partner',
        followUps: const ['App này của ai?', 'Cách dùng app'],
        englishFollowUps: const ['Who made this app?', 'How to use the app'],
      ),
      _lesson(
        vi: ['app|ứng dụng|web|trang này', 'iphone|ios|android|samsung|máy tính|laptop|app store|ch play|google play|chplay|cài|cài đặt|tải ở đâu'],
        en: ['app', 'iphone|android|ios|app store|google play|install|download|computer'],
        not: 'mất mạng|bản đồ', //
        say: (
          'App chạy ngay trong trình duyệt của iPhone, Android và máy tính, không cần tải từ cửa hàng ứng dụng.\n\n• iPhone: mở bằng Safari, bấm Chia sẻ, chọn "Thêm vào MH chính"\n• Android: mở bằng Chrome, bấm dấu ba chấm, chọn "Thêm vào màn hình chính"',
          'The app runs in the browser of an iPhone, Android phone or computer. There is nothing to download from an app store.\n\n• iPhone: open it in Safari, tap Share, then "Add to Home Screen"\n• Android: open it in Chrome, tap the three dots, then "Add to Home screen"'
        ),
        route: '/help',
        followUps: const ['Dùng app khi mất mạng', 'Cách dùng app'],
        englishFollowUps: const ['Use the app offline', 'How to use the app'],
      ),
      _lesson(
        vi: ['vị trí của tôi|vị trí của mình|định vị|gps|vị trí hiện tại', 'không|sao|bật|sai|lỗi|chưa|cách|làm sao'],
        en: ['my location|gps|location', 'not|wrong|turn on|enable|cannot|allow|find'],
        not: 'lưu|gửi đi|dữ liệu', englishNot: 'save|send|share|data', //
        say: (
          'App cần quyền dùng vị trí:\n\n• Mở Bản đồ, bấm nút vị trí rồi chọn Cho phép\n• Đã lỡ chọn Không: vào cài đặt của trình duyệt, tìm quyền Vị trí của trang này và bật lại\n• Ra chỗ thoáng và chờ một lát, trong nhà hay hang đá thì định vị kém',
          'The app needs permission to use your location:\n\n• Open the Map, tap the location button and choose Allow\n• If you chose Block before, open your browser settings, find Location for this site and turn it on\n• Go outside and wait a moment, GPS is weak indoors and in caves'
        ),
        note: ('Vị trí chỉ dùng trên máy bạn, không lưu và không gửi đi.', 'Your location is only used on your phone. It is not saved or sent.'),
        route: '/map',
        followUps: const ['Dùng app khi mất mạng', 'Cách dùng app'],
        englishFollowUps: const ['Use the app offline', 'How to use the app'],
      ),
      _lesson(
        vi: ['app|ứng dụng|lý sơn go', 'thu phí|mất phí|miễn phí|tốn tiền|trả phí|mất tiền|phí'], en: ['app', 'free|cost|pay for|charge|price'],
        not: 'thanh toán', //
        say: ('App miễn phí, không thu tiền và không bán vé. App cũng không có quảng cáo.', 'The app is free. It does not take payments, sell tickets or show ads.'),
        route: '/privacy',
        followUps: const ['Cách dùng app', 'App này của ai?'],
        englishFollowUps: const ['How to use the app', 'Who made this app?'],
      ),
      _lesson(
        vi: ['app này|app của|ứng dụng này|lý sơn go|ai làm app|ai tạo', 'ai|của ai|ai làm|ai tạo|là gì|công ty nào|ở đâu'], en: ['app|lyson go|ly son go', 'who made|who owns|who runs|what is this'], //
        reply: (_) => Reply(
          say('Lý Sơn Go là app du lịch riêng cho đảo Lý Sơn, do ${AppOwner.name.isEmpty ? 'người dân trên đảo' : AppOwner.name} làm. '
                  'App gom lịch tàu, nơi ở, quán ăn, bản đồ và chuyện kể về đảo vào một chỗ.',
              'Lý Sơn Go is a travel app just for Lý Sơn island, made by ${AppOwner.name.isEmpty ? 'people who live here' : AppOwner.name}. '
                  'It brings ferry times, stays, food, the map and island stories together.'),
          route: '/privacy',
          followUps: AppLanguage.english ? const ['How to use the app', 'Are you a real person?'] : const ['Cách dùng app', 'Bạn là ai?'],
        ),
      ),
      _lesson(
        vi: ['bạn là ai|em là ai|mày là ai|bạn tên gì|tên bạn|người thật|robot|chatbot|máy trả lời|ai trả lời|bạn là người|trí tuệ nhân tạo|chatgpt|trợ lý là gì|bạn biết gì|biết những gì|bạn giúp được gì|bạn làm được gì|hỏi được gì'],
        en: ['who are you|real person|human|robot|chatbot|are you ai|bot|your name|what can you do|chatgpt'], //
        say: (
          'Mình là trợ lý tự động của app Lý Sơn Go, không phải người thật. Mình trả lời từ dữ liệu trong app: lịch tàu của cảng, điểm đến, nơi ở, quán ăn, bản đồ, cẩm nang, ngày âm lịch, lễ hội và tin mới mỗi ngày. Câu nào app chưa có thì mình nói là chưa có.',
          'I am the automatic assistant of the Lý Sơn Go app, not a real person. I answer from the data in the app: the port schedule, sights, stays, food, the map, the guidebook, festivals and daily news. When the app does not know something, I say so.'
        ),
        note: ('Mình chạy ngay trên máy bạn, câu hỏi không gửi đi đâu.', 'I run on your phone. Your questions are not sent anywhere.'),
        followUps: const ['Lịch tàu hôm nay', 'Có tin gì mới?', 'Cách dùng app'],
        englishFollowUps: const ['Ferry times today', 'Any news?', 'How to use the app'],
      ),
      _lesson(
        vi: ['góp ý|báo lỗi|liên hệ app|liên hệ admin|gặp admin|gặp nhân viên|gặp người|chủ app|tổng đài'], en: ['feedback|report a bug|contact the app|talk to a person|human help|admin'], //
        reply: (_) => Reply(
          AppOwner.contact.isEmpty
              ? say('App đang bổ sung địa chỉ liên hệ, nên mình chưa có số để bạn gọi. Hỏi về tàu thì gọi cảng, hỏi về phòng, quán, tour thì gọi thẳng cơ sở.',
                  'The app is still adding a contact address, so I have no number for you yet. For ferries call the port, and for rooms, food and tours call the business directly.')
              : say('Bạn liên hệ người làm app ở đây: ${AppOwner.contact}.', 'You can reach the people who make the app here: ${AppOwner.contact}.'),
          route: '/privacy', calls: [callPort()], //
          followUps: AppLanguage.english ? const ['Port phone number', 'Emergency numbers'] : const ['Số điện thoại cảng', 'Số khẩn cấp'],
        ),
      ),
    ];

/// Lịch trình mẫu theo số ngày khách nêu.
Reply itineraryReply(Question q) {
  final text = q.text.replaceAll('one day', '1 day').replaceAll('two days', '2 days').replaceAll('three days', '3 days').replaceAll('một ngày', '1 ngày').replaceAll('hai ngày', '2 ngày').replaceAll('ba ngày', '3 ngày');
  final m = RegExp(r'(\d+) ?(?:ngày|ngay|days?|n\d)').firstMatch(text);
  final days = m == null ? null : int.parse(m[1]!);
  final fit = [for (final t in sampleItineraries) if (days == null || t.days == days) t];
  final list = (fit.isEmpty ? sampleItineraries : fit).take(4);
  return Reply(
    '${days == null ? say('2 ngày 1 đêm là vừa để đi cả Đảo Lớn và Đảo Bé. Có 1 ngày thì đi một vòng Đảo Lớn.', '2 days and 1 night is about right for the main island and Đảo Bé. With 1 day, do a loop of the main island.') : fit.isEmpty ? say('App chưa có lịch trình mẫu $days ngày. Bạn có thể tự xếp ở tab Chuyến đi, hoặc xem các mẫu này:', 'The app has no sample itinerary for $days days. Plan your own on the Trip tab, or see these:') : say('Lịch trình mẫu $days ngày trong app:', 'Sample itineraries for $days ${days == 1 ? 'day' : 'days'}:')}'
    '\n\n${list.map((t) => '• ${tr(t.name)}: ${tr(t.subtitle)}').join('\n')}',
    note: say('Giờ trong lịch trình chỉ để tham khảo. Giờ tàu thật xem ở mục Lịch tàu.', 'Times are only a guide. For the real ferry times, see Ferries.'),
    route: '/itinerary',
    more: const ['/trip/edit'],
    followUps: AppLanguage.english ? ['Plan ${days ?? 2} ${days == 1 ? 'day' : 'days'}', 'Ferry times today'] : ['Lập lịch ${days ?? 2} ngày', 'Lịch tàu hôm nay'],
    about: say('lịch trình', 'itinerary'),
  );
}

List<KnowledgeEntry>? _vi, _en;

/// Dựng riêng cho từng thứ tiếng, vì vài câu lấy chữ theo thứ tiếng đang chọn.
List<KnowledgeEntry> get lessons => AppLanguage.english ? _en ??= _build() : _vi ??= _build();
