import 'package:flutter/widgets.dart';

/// Khoảng trống cuối trang của năm tab, để dòng cuối không nằm dưới thanh năm mục.
///
/// Khung chính báo chiều cao thật của thanh qua `paddingOf`, tính cả khi chữ phóng to và máy có vạch vuốt ở đáy.
double barSpace(BuildContext context) => MediaQuery.paddingOf(context).bottom + 32;
