import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/sights/data/sights.dart';

void main() {
  test('mỗi ảnh điểm đến có file, tác giả, giấy phép và link nguồn', () {
    for (final s in sights) {
      for (final p in [...s.photos.map((p) => p.asset), if (s.thumb != null) s.thumb!]) {
        expect(File(p).existsSync(), isTrue, reason: '${s.id}: thiếu file $p');
      }
      for (final p in s.photos) {
        expect(p.author.trim(), isNotEmpty, reason: '${s.id}: thiếu tác giả');
        expect(p.license.trim(), isNotEmpty, reason: '${s.id}: thiếu giấy phép');
        expect(p.licenseUrl, startsWith('https://creativecommons.org/'));
        expect(p.sourceUrl, startsWith('https://commons.wikimedia.org/wiki/File:'));
      }
    }
  });

  test('điểm đến có thông tin thì phải ghi nguồn', () {
    for (final s in sights.where((s) => s.facts.isNotEmpty)) {
      expect(s.sources, isNotEmpty, reason: '${s.id}: có thông tin nhưng không ghi nguồn');
    }
  });

  test('điểm đến gắn bản đồ trỏ tới điểm có thật', () {
    final ids = mapPoints.map((p) => p.id).toSet();
    for (final s in sights.where((s) => s.mapPointId != null)) {
      expect(ids, contains(s.mapPointId), reason: s.id);
    }
  });

  test('id điểm đến không trùng nhau', () {
    final ids = sights.map((s) => s.id).toList();
    expect(ids.toSet().length, ids.length);
  });
}
