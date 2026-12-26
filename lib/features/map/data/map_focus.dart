import 'package:flutter/foundation.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/services/language.dart';

/// Danh sách khách đang xem ở tab Dịch vụ, sau khi đã lọc theo mục, đảo và từ khoá.
/// Bản đồ hiện đúng những nơi này, không lọc lại từ đầu.
class PickedPlaces {
  final String category;

  /// Null là cả hai đảo.
  final bool? smallIsland;
  final String keyword;
  final List<String> placeIds;
  const PickedPlaces({required this.category, this.smallIsland, this.keyword = '', required this.placeIds});

  /// "Lưu trú · Đảo Bé"
  String get label => [
        ServiceKind.of(category)?.title ?? '',
        if (smallIsland case final small?) small ? say('Đảo Bé', 'Đảo Bé') : say('Đảo Lớn', 'Main island'),
        if (keyword.isNotEmpty) '"$keyword"',
      ].join(' · ');
}

/// Yêu cầu tab Bản đồ mở sẵn một điểm (ví dụ từ trang chi tiết điểm đến).
///
/// Màn hình bản đồ nghe giá trị này, chọn điểm có id tương ứng rồi đặt lại
/// về null.
class MapFocus {
  MapFocus._();
  static final pointId = ValueNotifier<String?>(null);

  /// Đặt true trước khi đặt [pointId] để chỉ đường luôn, khỏi bấm thêm lần nữa.
  static bool directions = false;

  /// Yêu cầu mở sẵn một lớp, ví dụ 'util' (Tiện ích).
  static final layer = ValueNotifier<String?>(null);

  /// Yêu cầu chỉ hiện các cơ sở trong danh sách này.
  static final picked = ValueNotifier<PickedPlaces?>(null);

  /// Yêu cầu đưa mọi nơi khớp với từ khoá đang tìm vào khung nhìn.
  static final results = ValueNotifier<bool>(false);
}
