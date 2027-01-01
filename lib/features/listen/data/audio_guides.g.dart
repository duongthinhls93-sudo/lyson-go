// File tạo tự động bởi tools/audio/make_audio.py. Sửa lời đọc trong tools/audio/scripts.json, scripts_en.json.
import 'audio_guides.dart';

const generatedGuides = <AudioGuide>[
  AudioGuide(
    sightId: 'sight_daobe',
    seconds: {
      GuideVoice.female: 58,
      GuideVoice.male: 58,
      GuideVoice.english: 73,
    },
    english: EnglishGuide(title: 'Đảo Bé (Small Island)', sub: 'Clear blue water'),
  ),
  AudioGuide(
    sightId: 'sight_tovo',
    seconds: {
      GuideVoice.female: 50,
      GuideVoice.male: 51,
      GuideVoice.english: 67,
    },
    english: EnglishGuide(title: 'Tò Vò Gate', sub: 'Sunset by the sea'),
  ),
  AudioGuide(
    sightId: 'sight_chuahang',
    seconds: {
      GuideVoice.female: 55,
      GuideVoice.male: 57,
      GuideVoice.english: 75,
    },
    english: EnglishGuide(title: 'Chùa Hang (Cave Pagoda)', sub: 'A pagoda inside a cave'),
  ),
  AudioGuide(
    sightId: 'sight_thoiloi',
    seconds: {
      GuideVoice.female: 53,
      GuideVoice.male: 53,
      GuideVoice.english: 73,
    },
    english: EnglishGuide(title: 'Thới Lới Peak', sub: 'The highest volcano on the island'),
  ),
  AudioGuide(
    sightId: 'sight_toi',
    seconds: {
      GuideVoice.female: 49,
      GuideVoice.male: 50,
      GuideVoice.english: 65,
    },
    english: EnglishGuide(title: 'Lý Sơn Garlic Fields', sub: 'The island\'s famous crop'),
  ),
  AudioGuide(
    sightId: 'sight_hangcau',
    seconds: {
      GuideVoice.female: 40,
      GuideVoice.male: 41,
      GuideVoice.english: 55,
    },
    english: EnglishGuide(title: 'Hang Câu Cave', sub: 'A beach under a cliff'),
  ),
  AudioGuide(
    sightId: 'sight_giengtien',
    seconds: {
      GuideVoice.female: 46,
      GuideVoice.male: 47,
      GuideVoice.english: 64,
    },
    english: EnglishGuide(title: 'Giếng Tiền Volcano', sub: 'A round crater'),
  ),
  AudioGuide(
    sightId: 'sight_honsoi',
    seconds: {
      GuideVoice.female: 39,
      GuideVoice.male: 40,
      GuideVoice.english: 52,
    },
    english: EnglishGuide(title: 'Hòn Sỏi Volcano', sub: 'Garlic fields in a crater'),
  ),
  AudioGuide(
    sightId: 'sight_hontai',
    seconds: {
      GuideVoice.female: 37,
      GuideVoice.male: 37,
      GuideVoice.english: 49,
    },
    english: EnglishGuide(title: 'Hòn Tai Volcano', sub: 'Old lava flows you can see'),
  ),
  AudioGuide(
    sightId: 'sight_honvung',
    seconds: {
      GuideVoice.female: 37,
      GuideVoice.male: 37,
      GuideVoice.english: 46,
    },
    english: EnglishGuide(title: 'Hòn Vung Volcano', sub: 'A round hill of red soil'),
  ),
  AudioGuide(
    sightId: 'sight_mucu',
    seconds: {
      GuideVoice.female: 47,
      GuideVoice.male: 48,
      GuideVoice.english: 63,
    },
    english: EnglishGuide(title: 'Hòn Mù Cu Islet', sub: 'Watch the sunrise'),
  ),
  AudioGuide(
    sightId: 'sight_baihang',
    seconds: {
      GuideVoice.female: 42,
      GuideVoice.male: 43,
      GuideVoice.english: 50,
    },
    english: EnglishGuide(title: 'Bãi Hang Beach', sub: 'Sea caves and cliffs'),
  ),
  AudioGuide(
    sightId: 'sight_baisau',
    seconds: {
      GuideVoice.female: 36,
      GuideVoice.male: 36,
      GuideVoice.english: 43,
    },
    english: EnglishGuide(title: 'Bãi Sau Beach', sub: 'White sand, still wild'),
  ),
  AudioGuide(
    sightId: 'sight_hondun',
    seconds: {
      GuideVoice.female: 39,
      GuideVoice.male: 39,
      GuideVoice.english: 51,
    },
    english: EnglishGuide(title: 'Hòn Đụn', sub: 'A small red-brown volcano'),
  ),
  AudioGuide(
    sightId: 'sight_momtau',
    seconds: {
      GuideVoice.female: 34,
      GuideVoice.male: 35,
      GuideVoice.english: 43,
    },
    english: EnglishGuide(title: 'Mom Tàu', sub: 'Rocks just off the shore'),
  ),
  AudioGuide(
    sightId: 'sight_tovonuoc',
    seconds: {
      GuideVoice.female: 41,
      GuideVoice.male: 42,
      GuideVoice.english: 52,
    },
    english: EnglishGuide(title: 'Underwater Tò Vò Gate', sub: 'A rock arch under the sea'),
  ),
  AudioGuide(
    sightId: 'sight_bichhoa',
    seconds: {
      GuideVoice.female: 42,
      GuideVoice.male: 42,
      GuideVoice.english: 57,
    },
    english: EnglishGuide(title: 'An Bình Mural Village', sub: '3D paintings on house walls'),
  ),
  AudioGuide(
    sightId: 'sight_nhatrungbay',
    seconds: {
      GuideVoice.female: 56,
      GuideVoice.male: 57,
      GuideVoice.english: 75,
    },
    english: EnglishGuide(title: 'Hoàng Sa Fleet Museum', sub: 'The story of the Hoàng Sa sailors'),
  ),
  AudioGuide(
    sightId: 'sight_amlinhtu',
    seconds: {
      GuideVoice.female: 53,
      GuideVoice.male: 55,
      GuideVoice.english: 66,
    },
    english: EnglishGuide(title: 'Âm Linh Tự Shrine', sub: 'For the Hoàng Sa sailors'),
  ),
  AudioGuide(
    sightId: 'sight_dinhanvinh',
    seconds: {
      GuideVoice.female: 56,
      GuideVoice.male: 57,
      GuideVoice.english: 75,
    },
    english: EnglishGuide(title: 'An Vĩnh Communal House', sub: 'Home of the big ceremony'),
  ),
  AudioGuide(
    sightId: 'sight_phamquanganh',
    seconds: {
      GuideVoice.female: 43,
      GuideVoice.male: 45,
      GuideVoice.english: 53,
    },
    english: EnglishGuide(title: 'Tomb and Shrine of Phạm Quang Ảnh', sub: 'A Hoàng Sa captain'),
  ),
  AudioGuide(
    sightId: 'sight_vovankhiet',
    seconds: {
      GuideVoice.female: 53,
      GuideVoice.male: 55,
      GuideVoice.english: 72,
    },
    english: EnglishGuide(title: 'Tomb and Shrine of Võ Văn Khiết', sub: 'An early captain'),
  ),
  AudioGuide(
    sightId: 'sight_tocvo',
    seconds: {
      GuideVoice.female: 37,
      GuideVoice.male: 38,
      GuideVoice.english: 50,
    },
    english: EnglishGuide(title: 'Võ Văn Family Shrine', sub: 'A family of sailors'),
  ),
  AudioGuide(
    sightId: 'sight_haidang',
    seconds: {
      GuideVoice.female: 46,
      GuideVoice.male: 46,
      GuideVoice.english: 54,
    },
    english: EnglishGuide(title: 'Lý Sơn Lighthouse', sub: 'A tower 45 m tall'),
  ),
  AudioGuide(
    sightId: 'sight_xola',
    seconds: {
      GuideVoice.female: 51,
      GuideVoice.male: 52,
      GuideVoice.english: 68,
    },
    english: EnglishGuide(title: 'Xó La Well (King\'s Well)', sub: 'Fresh water by the sea'),
  ),
  AudioGuide(
    sightId: 'sight_cangca',
    seconds: {
      GuideVoice.female: 37,
      GuideVoice.male: 38,
      GuideVoice.english: 51,
    },
    english: EnglishGuide(title: 'Morning Fishing Harbor', sub: 'Boats and fresh seafood'),
  ),
  AudioGuide(
    sightId: 'sight_suoichinh',
    seconds: {
      GuideVoice.female: 47,
      GuideVoice.male: 49,
      GuideVoice.english: 62,
    },
    english: EnglishGuide(title: 'Suối Chình and Xóm Ốc Sites', sub: 'Traces of the Sa Huỳnh people'),
  ),
  AudioGuide(
    sightId: 'sight_khaocogt',
    seconds: {
      GuideVoice.female: 39,
      GuideVoice.male: 40,
      GuideVoice.english: 48,
    },
    english: EnglishGuide(title: 'Giếng Tiền Stone Age Site', sub: 'People 300,000 years ago'),
  ),
  AudioGuide(
    sightId: 'sight_chuaduc',
    seconds: {
      GuideVoice.female: 50,
      GuideVoice.male: 50,
      GuideVoice.english: 59,
    },
    english: EnglishGuide(title: 'Chùa Đục (pagoda)', sub: 'A tall statue facing the sea'),
  ),
  AudioGuide(
    sightId: 'sight_dinhanhai',
    seconds: {
      GuideVoice.female: 60,
      GuideVoice.male: 60,
      GuideVoice.english: 81,
    },
    english: EnglishGuide(title: 'An Hải Communal House', sub: 'Restored in 1820'),
  ),
  AudioGuide(
    sightId: 'sight_langtan',
    seconds: {
      GuideVoice.female: 52,
      GuideVoice.male: 52,
      GuideVoice.english: 69,
    },
    english: EnglishGuide(title: 'Lăng Tân Whale Skeletons', sub: 'Two giant whale skeletons'),
  ),
  AudioGuide(
    sightId: 'sight_langdonghai',
    seconds: {
      GuideVoice.female: 39,
      GuideVoice.male: 40,
      GuideVoice.english: 51,
    },
    english: EnglishGuide(title: 'Lăng Đông Hải Whale Temple', sub: 'Where fishermen pray'),
  ),
  AudioGuide(
    sightId: 'sight_thuylong',
    seconds: {
      GuideVoice.female: 40,
      GuideVoice.male: 41,
      GuideVoice.english: 54,
    },
    english: EnglishGuide(title: 'Shrine of Bà Thủy Long', sub: 'Daughter of the Sea King'),
  ),
  AudioGuide(
    sightId: 'sight_chuayang',
    seconds: {
      GuideVoice.female: 42,
      GuideVoice.male: 43,
      GuideVoice.english: 51,
    },
    english: EnglishGuide(title: 'Shrine of Bà Chúa Yàng', sub: 'A Cham goddess'),
  ),
  AudioGuide(
    sightId: 'sight_dinhdun',
    seconds: {
      GuideVoice.female: 38,
      GuideVoice.male: 39,
      GuideVoice.english: 49,
    },
    english: EnglishGuide(title: 'Dinh Đụn Shrine', sub: 'The snake goddess'),
  ),
  AudioGuide(
    sightId: 'sight_baroi',
    seconds: {
      GuideVoice.female: 40,
      GuideVoice.male: 41,
      GuideVoice.english: 49,
    },
    english: EnglishGuide(title: 'Bà Roi Shrine', sub: 'The girl who warned them'),
  ),
  AudioGuide(
    sightId: 'sight_thienyana_av',
    seconds: {
      GuideVoice.female: 43,
      GuideVoice.male: 45,
      GuideVoice.english: 57,
    },
    english: EnglishGuide(title: 'Shrine of Thiên Y A Na, An Vĩnh', sub: 'At the foot of Hòn Tai'),
  ),
  AudioGuide(
    sightId: 'sight_dinhong',
    seconds: {
      GuideVoice.female: 39,
      GuideVoice.male: 39,
      GuideVoice.english: 57,
    },
    english: EnglishGuide(title: 'Dinh Ông Shrine', sub: 'For the god of thunder'),
  ),
  AudioGuide(
    sightId: 'sight_thienyana_ah',
    seconds: {
      GuideVoice.female: 52,
      GuideVoice.male: 52,
      GuideVoice.english: 66,
    },
    english: EnglishGuide(title: 'Temple of Thiên Y A Na, An Hải', sub: 'In an old forest'),
  ),
  AudioGuide(
    sightId: 'sight_thannong',
    seconds: {
      GuideVoice.female: 36,
      GuideVoice.male: 36,
      GuideVoice.english: 47,
    },
    english: EnglishGuide(title: 'Thần Nông Shrine', sub: 'For the god of farming'),
  ),
  AudioGuide(
    sightId: 'sight_tamtoa',
    seconds: {
      GuideVoice.female: 41,
      GuideVoice.male: 41,
      GuideVoice.english: 55,
    },
    english: EnglishGuide(title: 'Dinh Tam Tòa Shrine', sub: 'Finely carved roofs'),
  ),
  AudioGuide(
    sightId: 'sight_langchanh',
    seconds: {
      GuideVoice.female: 44,
      GuideVoice.male: 45,
      GuideVoice.english: 58,
    },
    english: EnglishGuide(title: 'Lăng Chánh Whale Temple', sub: 'An old whale temple'),
  ),
  AudioGuide(
    sightId: 'sight_langthu',
    seconds: {
      GuideVoice.female: 35,
      GuideVoice.male: 36,
      GuideVoice.english: 47,
    },
    english: EnglishGuide(title: 'Lăng Thứ Whale Temple', sub: 'The second whale temple'),
  ),
  AudioGuide(
    sightId: 'sight_langcon',
    seconds: {
      GuideVoice.female: 38,
      GuideVoice.male: 39,
      GuideVoice.english: 47,
    },
    english: EnglishGuide(title: 'Lăng Cồn Whale Temple', sub: 'Beside a big sand dune'),
  ),
  AudioGuide(
    sightId: 'sight_controng',
    seconds: {
      GuideVoice.female: 36,
      GuideVoice.male: 38,
      GuideVoice.english: 43,
    },
    english: EnglishGuide(title: 'Lăng Cồn Trong Temple', sub: 'Whale god and five goddesses'),
  ),
  AudioGuide(
    sightId: 'sight_amhon',
    seconds: {
      GuideVoice.female: 42,
      GuideVoice.male: 43,
      GuideVoice.english: 49,
    },
    english: EnglishGuide(title: 'Dinh Âm Hồn Shrine', sub: 'For those lost at sea'),
  ),
  AudioGuide(
    sightId: 'sight_vinhhoa',
    seconds: {
      GuideVoice.female: 42,
      GuideVoice.male: 43,
      GuideVoice.english: 54,
    },
    english: EnglishGuide(title: 'Lân Vĩnh Hòa Shrine (Dinh Chàm)', sub: 'A freshwater pool by the sea'),
  ),
  AudioGuide(
    sightId: 'sight_vinhloc',
    seconds: {
      GuideVoice.female: 34,
      GuideVoice.male: 34,
      GuideVoice.english: 41,
    },
    english: EnglishGuide(title: 'Lân Vĩnh Lộc Shrine', sub: 'On a rocky hill by Hòn Tai'),
  ),
  AudioGuide(
    sightId: 'sight_tanthanh',
    seconds: {
      GuideVoice.female: 44,
      GuideVoice.male: 44,
      GuideVoice.english: 58,
    },
    english: EnglishGuide(title: 'Lân Tân Thành Shrine', sub: 'In the shade of a great tree'),
  ),
  AudioGuide(
    sightId: 'story_nuilua',
    seconds: {
      GuideVoice.female: 50,
      GuideVoice.male: 51,
      GuideVoice.english: 63,
    },
    english: EnglishGuide(title: 'An Island Born of Fire', sub: 'The volcanoes of Lý Sơn'),
  ),
  AudioGuide(
    sightId: 'story_hanhtoi',
    seconds: {
      GuideVoice.female: 57,
      GuideVoice.male: 57,
      GuideVoice.english: 70,
    },
    english: EnglishGuide(title: 'Onions and Garlic on Sand', sub: 'Farming on Lý Sơn'),
  ),
  AudioGuide(
    sightId: 'story_hoangsa',
    seconds: {
      GuideVoice.female: 68,
      GuideVoice.male: 69,
      GuideVoice.english: 91,
    },
    english: EnglishGuide(title: 'The Sailors of Hoàng Sa', sub: 'The Hoàng Sa fleet and its ceremony'),
  ),
];
