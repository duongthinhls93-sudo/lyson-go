import 'package:flutter/material.dart';

/// Tên và biểu tượng của từng mục chức năng.
/// Mọi màn hình lấy từ đây, để cùng một mục luôn cùng tên và cùng hình.
enum ServiceKind {
  ferry('Lịch tàu', Icons.directions_boat_outlined),
  stay('Lưu trú', Icons.hotel_outlined),
  eat('Ăn uống', Icons.restaurant_outlined),
  bike('Thuê xe', Icons.two_wheeler_outlined),
  // Lá cờ của hướng dẫn viên: hình thuyền dễ nhầm với Lịch tàu.
  tour('Tour', Icons.tour_outlined),
  scan('Quét QR', Icons.qr_code_scanner_rounded),
  handbook('Cẩm nang', Icons.menu_book_outlined),
  // Không dùng bong bóng chat: hình đó dành cho nút nhắn Zalo.
  assistant('Hỏi trợ lý', Icons.help_outline_rounded);

  const ServiceKind(this.label, this.icon);
  final String label;
  final IconData icon;

  /// Tra theo mã nhóm trong dữ liệu cơ sở (stay, eat, bike, tour).
  static ServiceKind? of(String category) => values.asNameMap()[category];
}
