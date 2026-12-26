import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../sights/data/sights.dart';

/// Câu chuyện của đảo, nghe được ở bất cứ đâu. Lời đọc nằm trong
/// tools/audio/scripts.json, cùng chỗ với bài thuyết minh của điểm tham quan.
class Story {
  /// Trùng với mã bài trong scripts.json, bắt đầu bằng "story_".
  final String id;
  final String title;
  final String sub;
  final IconData icon;

  /// Ảnh mượn của một điểm tham quan: mã điểm và thứ tự ảnh.
  final (String, int)? photoOf;

  /// Các điểm nhắc tới trong chuyện, để khách đi xem tận nơi.
  final List<String> places;

  final List<SightSource> sources;

  const Story({
    required this.id,
    required this.title,
    required this.sub,
    required this.icon,
    this.photoOf,
    this.places = const [],
    required this.sources,
  });

  SightPhoto? get photo => photoOf == null ? null : sightById(photoOf!.$1)!.photos[photoOf!.$2];
}

const stories = <Story>[
  Story(
    id: 'story_nuilua',
    title: 'Hòn đảo sinh ra từ lửa',
    sub: 'Núi lửa Lý Sơn',
    icon: LucideIcons.mountain,
    photoOf: ('sight_thoiloi', 0),
    places: ['sight_thoiloi', 'sight_giengtien', 'sight_honvung', 'sight_hontai', 'sight_honsoi', 'sight_tovo'],
    sources: [SightSource.book('33–42, 63, 118')],
  ),
  Story(
    id: 'story_hanhtoi',
    title: 'Cây hành, cây tỏi trên cát',
    sub: 'Nghề trồng hành tỏi',
    icon: LucideIcons.sprout,
    photoOf: ('sight_toi', 1),
    places: ['sight_toi'],
    sources: [SightSource.book('37, 257–262')],
  ),
  Story(
    id: 'story_hoangsa',
    title: 'Những người lính Hoàng Sa',
    sub: 'Đội Hoàng Sa và lễ khao lề',
    icon: LucideIcons.sailboat,
    photoOf: ('sight_amlinhtu', 0),
    places: ['sight_amlinhtu', 'sight_dinhanvinh', 'sight_nhatrungbay', 'sight_vovankhiet', 'sight_phamquanganh'],
    sources: [SightSource.book('157, 212–239, 486–488, 507–510')],
  ),
];

Story? storyById(String id) => stories.where((s) => s.id == id).firstOrNull;

Story? storyAbout(String sightId) => stories.where((s) => s.places.contains(sightId)).firstOrNull;
