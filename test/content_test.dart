import 'package:lyson_go/features/help/data/help_topics.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/data/contacts.dart';
import 'package:lyson_go/core/utils/vi_text.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/chat/data/chat_knowledge.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/core/data/spots.dart';
import 'package:lyson_go/features/map/data/map_tiles.g.dart';
import 'package:lyson_go/features/map/data/tile_cache.dart';

FerrySchedule _schedule({required String level, bool suspended = false}) => FerrySchedule.fromJson({
      'sea_status': {
        'level': level,
        'message': level == 'ok' ? 'Biển êm' : 'Cảng thông báo không xuất tàu',
        'detail': '',
        'updated_at': '2026-12-22T00:00:00Z',
      },
      'days': [
        {
          'date': '2026-12-22',
          'display': '22/12/2026',
          'suspended': suspended,
          'ferries': [
            {'depart': '10:30', 'from': 'Sa Kỳ', 'to': 'Lý Sơn'},
            {'depart': '07:15', 'from': 'Sa Kỳ', 'to': 'Lý Sơn'},
          ],
        },
      ],
    });

final _clock = RegExp(r'\d{1,2}:\d{2}');

void main() {
  group('trợ lý chat', () {
    test('cảng cấm tàu thì không đưa giờ tàu nào', () async {
      final chat = ChatService(loadFerry: () async => _schedule(level: 'suspended', suspended: true));
      for (final q in ['Hôm nay có tàu không?', 'Lịch tàu hôm nay', 'lich tau', 'tau chay khong', 'Mua vé ở đâu?']) {
        final a = (await chat.getResponse(q)).text;
        expect(a, contains('không xuất tàu'), reason: q);
        expect(a, isNot(matches(_clock)), reason: q);
        expect(a, contains(PortInfo.saKyPhoneLabel), reason: q);
      }
    });

    test('admin báo tạm dừng thì cũng không đưa giờ, dù lịch ngày còn chuyến', () {
      expect(ferryAnswer(_schedule(level: 'suspended')), isNot(matches(_clock)));
    });

    test('dữ liệu đang đóng gói: câu trả lời luôn kèm số cảng', () {
      final j = jsonDecode(File('assets/data/ferries.json').readAsStringSync()) as Map<String, dynamic>;
      expect(ferryAnswer(FerrySchedule.fromJson(j)), contains(PortInfo.saKyPhoneLabel));
    });

    test('tàu chạy thì đọc đúng giờ trong lịch', () {
      final a = ferryAnswer(_schedule(level: 'ok'), now: DateTime(2026, 12, 22, 5));
      expect(a, contains('Từ Sa Kỳ: 07:15, 10:30'));
      expect(a, contains('kiểm tra lại với cảng'));
    });

    test('không tải được lịch thì nói rõ, không đoán', () async {
      final chat = ChatService(loadFerry: () async => throw Exception('mất mạng'));
      final a = (await chat.getResponse('lịch tàu')).text;
      expect(a, contains('chưa tải được'));
      expect(a, isNot(matches(_clock)));
    });

    test('không viết cứng giờ, điểm sao hay số điện thoại', () {
      for (final e in [...knowledgeBase, ...helpEntries]) {
        expect(e.answer, isNot(matches(_clock)), reason: e.answer);
        expect(e.answer, isNot(contains('★')));
        expect(e.answer, isNot(matches(RegExp(r'0\d{2,3}[ .]?\d{3}'))));
      }
    });

    test('hiểu đúng ý câu hỏi, có dấu và không dấu', () {
      LiveTopic? topic(String q) => ChatService.findEntry(q)?.live;
      expect(topic('Tôi muốn thuê xe máy'), LiveTopic.bike);
      expect(topic('toi muon thue xe may'), LiveTopic.bike);
      expect(topic('ăn gì ngon'), LiveTopic.eat);
      expect(topic('hai san'), LiveTopic.eat);
      expect(topic('Tour Đảo Bé'), LiveTopic.tour);
      expect(topic('homestay ở Đảo Bé'), LiveTopic.stay);
      expect(topic('có người bị đuối nước'), LiveTopic.emergency);
      expect(topic('tau chay luc may gio'), LiveTopic.ferry);
      expect(ChatService.findEntry('trời mưa đi đâu')!.answer, contains('mưa'));
      expect(ChatService.findEntry('asdf'), isNull);
    });

    test('chỉ được cách dùng app và cách xử lý sự cố', () {
      String? route(String q) => ChatService.findEntry(q)?.route;
      expect(route('Vào đâu để đặt chuông nhắc và cách dùng'), '/booking?seg=tau');
      expect(route('dat chuong nhac gio ra cang'), '/booking?seg=tau');
      expect(route('cách dùng app'), '/help');
      expect(route('tôi bị mất ví'), '/map?point=util_police');
      expect(route('mất mạng có dùng được không'), '/settings');
      // Câu hỏi cũ không bị đổi câu trả lời.
      expect(route('lịch tàu hôm nay'), '/booking?seg=tau');
      expect(ChatService.findEntry('tàu ngừng chạy thì sao')?.live, LiveTopic.ferry);
      expect(ChatService.findEntry('bị kẹt lại đảo')!.answer, contains('ở thêm đêm'));
      expect(route('đổ xăng ở đâu'), '/map?point=util_fuel');
      expect(route('hai doi hoang sa'), '/listen/story_hoangsa');
      expect(route('lễ khao lề thế lính là gì'), '/listen/story_hoangsa');
      expect(route('kể câu chuyện của đảo'), '/listen');
    });

    test('nút trong trang Trợ giúp trỏ tới điểm có thật trên bản đồ', () {
      for (final t in [...troubleTopics, ...howToTopics]) {
        for (final a in t.actions) {
          final point = Uri.parse(a.route ?? '').queryParameters['point'];
          if (point != null) expect(builtInPoints.map((p) => p.id), contains(point), reason: a.label);
        }
      }
    });

    test('mọi câu gợi ý đều có câu trả lời', () {
      final all = {...defaultSuggestions, for (final e in [...knowledgeBase, ...helpEntries]) ...e.followUps};
      for (final q in all) {
        expect(ChatService.findEntry(q), isNotNull, reason: q);
      }
    });
  });

  test('số cảng trong lịch tàu khớp số cảng công bố', () {
    final j = jsonDecode(File('assets/data/ferries.json').readAsStringSync()) as Map<String, dynamic>;
    final s = FerrySchedule.fromJson(j);
    expect(s.saKyPort!.phone, PortInfo.saKyPhone);
    expect(s.lySonPort!.phone, PortInfo.benDinhPhone);
    expect(portContacts.map((c) => c.dial), [PortInfo.saKyPhone, PortInfo.benDinhPhone]);
  });

  test('xếp giá theo số, nơi chưa có giá nằm cuối', () {
    final tours = samplePlaces.where((p) => p.category == 'tour').toList()..sort(comparePrice);
    expect(tours.map((p) => p.minPrice), [50000, 60000, 250000, null]);
  });

  test('tìm kiếm không dấu và tìm được điểm đến', () {
    expect(foldVi('Hải Sản ĐẢO'), 'hai san dao');
    expect(searchSpots('hai san'), isNotEmpty);
    expect(searchSpots('Hải sản').length, searchSpots('hai san').length);
    expect(searchSpots('chua hang').first.sight?.name, 'Chùa Hang');
    expect(searchSpots(''), isEmpty);
  });

  test('bản đồ có sẵn trong app: đủ mảnh ở mọi mức phóng to, đủ mọi điểm có ghim', () {
    final files = {
      for (final f in Directory('assets/map').listSync(recursive: true).whereType<File>()) f.path,
    };
    final listed = {
      for (final MapEntry(key: z, value: columns) in mapTiles.entries)
        for (final MapEntry(key: x, value: rows) in columns.entries)
          for (final y in rows) IslandMap.assetPath(z, x, y),
    };
    expect(listed, files);
    expect(mapTiles.keys, [for (var z = IslandMap.minZoom; z <= IslandMap.maxZoom; z++) z]);
    // Điểm nào có ghim thì nơi đó phải có hình, kể cả Đảo Bé và cầu cảng.
    for (final p in mapPoints) {
      for (var z = IslandMap.minZoom; z <= IslandMap.maxZoom; z++) {
        final n = pow(2, z), r = p.position.latitude * pi / 180;
        final x = ((p.position.longitude + 180) / 360 * n).floor();
        final y = ((1 - log(tan(r) + 1 / cos(r)) / pi) / 2 * n).floor();
        expect(IslandMap.contains(z, x, y), isTrue, reason: '${p.name} ở mức $z');
      }
    }
    final yaml = File('pubspec.yaml').readAsStringSync();
    for (final z in mapTiles.keys) {
      expect(yaml, contains('- assets/map/$z/'));
    }
  });

  test('app không lấy hình bản đồ từ máy chủ OpenStreetMap', () {
    // Chính sách của họ cấm đóng gói sẵn và dùng khi mất mạng.
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      expect(f.readAsStringSync(), isNot(contains('//tile.openstreetmap')), reason: f.path);
    }
    expect(File('lib/features/map/screens/map_screen.dart').readAsStringSync(), contains('© OpenStreetMap contributors, Overture Maps'));
    // Màu nền ngoài các mảnh phải trùng màu biển trong hình.
    expect(IslandMap.sea, const Color(0xFFB9DFE3));
    expect(File('tools/map/draw_map.js').readAsStringSync(), contains("sea: '#B9DFE3'"));
  });
}
