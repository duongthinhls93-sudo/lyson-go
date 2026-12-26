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

  /// Lời ghi thêm khi các nguồn nói khác nhau.
  final String? note;
  final String? noteEn;
  final List<SightSource> sources;

  const Story({
    required this.id,
    required this.title,
    required this.sub,
    required this.icon,
    this.photoOf,
    this.places = const [],
    this.note,
    this.noteEn,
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
    note: 'Nhiều trang du lịch ghi đảo có tuổi 25–30 triệu năm. Con số này không khớp với kết quả đo tuổi đá, '
        'nên app không dùng.',
    noteEn: 'Many travel pages say the island is 25 to 30 million years old. That does not match the dating '
        'of the rocks, so this app does not use it.',
    sources: [
      SightSource.book('33–42, 63, 118'),
      basaltStudy,
      SightSource('Znews: Đảo Lý Sơn hình thành từ phun trào núi lửa',
          'https://znews.vn/dao-ly-son-hinh-thanh-tu-phun-trao-nui-lua-lien-tuc-200000-nam-post902977.html'),
      SightSource('Wikipedia: Lý Sơn', 'https://vi.wikipedia.org/wiki/L%C3%BD_S%C6%A1n'),
    ],
  ),
  Story(
    id: 'story_hanhtoi',
    title: 'Cây hành, cây tỏi trên cát',
    sub: 'Nghề trồng hành tỏi',
    icon: LucideIcons.sprout,
    photoOf: ('sight_toi', 1),
    places: ['sight_toi'],
    sources: [
      SightSource.book('257–262'),
      SightSource('Tạp chí Kinh tế và Phát triển, số 190 (2013)',
          'https://ktpt.neu.edu.vn/Uploads/Bai%20bao/2013/So%20190%20(II)/373660.pdf'),
      SightSource('Báo Văn Hóa: Nghề trồng hành tỏi ở đảo Lý Sơn',
          'https://baovanhoa.vn/kinh-te/nghe-trong-hanh-toi-o-dao-ly-son-93301.html'),
      SightSource('VOV: Nông dân Lý Sơn lo lắng vì thiếu cát',
          'https://vov.vn/kinh-te/nong-dan-ly-son-lo-lang-vi-thieu-cat-trong-hanh-toi-post942783.vov'),
      SightSource('VnExpress: Tỏi Lý Sơn có chỉ dẫn địa lý',
          'https://vnexpress.net/toi-ly-son-co-chi-dan-dia-ly-4123238.html'),
    ],
  ),
  Story(
    id: 'story_hoangsa',
    title: 'Những người lính Hoàng Sa',
    sub: 'Đội Hoàng Sa và lễ khao lề',
    icon: LucideIcons.sailboat,
    photoOf: ('sight_amlinhtu', 0),
    places: ['sight_amlinhtu', 'sight_dinhanvinh', 'sight_nhatrungbay', 'sight_vovankhiet', 'sight_phamquanganh'],
    sources: [
      SightSource.book('212–239, 486–488, 507–510'),
      SightSource('Wikipedia: Hải đội Hoàng Sa, dẫn Phủ biên tạp lục',
          'https://vi.wikipedia.org/wiki/H%E1%BA%A3i_%C4%91%E1%BB%99i_Ho%C3%A0ng_Sa'),
      SightSource('Wikipedia: Lễ khao lề thế lính',
          'https://vi.wikipedia.org/wiki/L%E1%BB%85_khao_l%E1%BB%81_th%E1%BA%BF_l%C3%ADnh'),
    ],
  ),
];

Story? storyById(String id) => stories.where((s) => s.id == id).firstOrNull;

Story? storyAbout(String sightId) => stories.where((s) => s.places.contains(sightId)).firstOrNull;
