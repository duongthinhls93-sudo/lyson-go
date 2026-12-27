import '../../../core/utils/vi_text.dart';
import '../../sights/data/sights.dart';
import 'chat_knowledge.dart';

/// Mục trả lời cho những điểm đến chưa có mục viết riêng trong [knowledgeBase].
/// Từ khóa lấy từ tên và cách gọi khác của điểm, nên thêm điểm mới là chat biết ngay.
final sightEntries = [
  for (final s in sights)
    if (knowledgeBase.every((e) => e.sightId != s.id))
      KnowledgeEntry(
        keywords: [s.name, ...s.aliases],
        live: LiveTopic.sight,
        sightId: s.id,
        route: '/sight/${s.id}',
        followUps: const ['Đi đâu trên đảo?', 'Thuê xe máy ở đâu?'],
        english: (
          keywords: {for (final n in [s.name, s.english.name.split(' (').first, ...s.aliases]) foldVi(n)}.toList(),
          answer: '',
          followUps: const ['What should I see on the island?', 'Where can I rent a motorbike?'],
        ),
      ),
];

/// Điểm đến của một mục.
Sight sightOf(KnowledgeEntry e) => sightById(e.sightId!)!;
