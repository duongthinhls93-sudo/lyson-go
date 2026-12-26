import 'dart:typed_data';

/// App cài trên máy chưa có cách lưu và gửi ảnh, khách chụp màn hình để giữ.
const imageSaveSupported = false;

const drawPixelRatio = 1.0;

Future<Uint8List> finishImage(Uint8List png, int width, int height) async => png;

bool canShareImage(Uint8List png, String name) => false;

Future<void> shareImage(Uint8List png, String name) async {}

void saveImage(Uint8List png, String name) {}

Future<Uint8List?> pickPhoto() async => null;

Future<Uint8List?> pickCover(int width, int height, int maxBytes) async => null;
