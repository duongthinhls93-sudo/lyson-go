import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

const imageSaveSupported = true;

web.ShareData _data(Uint8List image, String name) => web.ShareData(
      files: [web.File([image.toJS].toJS, name, web.FilePropertyBag(type: 'image/jpeg'))].toJS,
    );

/// Trình duyệt có mở được bảng chia sẻ của điện thoại với một file ảnh không.
bool canShareImage(Uint8List image, String name) {
  try {
    return web.window.navigator.has('canShare') && web.window.navigator.canShare(_data(image, name));
  } catch (_) {
    return false;
  }
}

/// Mở bảng chia sẻ. Phải gọi thẳng trong lúc khách bấm nút, Safari không cho gọi trễ.
Future<void> shareImage(Uint8List image, String name) async {
  try {
    await web.window.navigator.share(_data(image, name)).toDart;
  } catch (e) {
    // Khách đóng bảng chia sẻ thì không phải lỗi.
    if (!'$e'.contains('AbortError')) rethrow;
  }
}

void saveImage(Uint8List image, String name) {
  final url = web.URL.createObjectURL(web.Blob([image.toJS].toJS, web.BlobPropertyBag(type: 'image/jpeg')));
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = name;
  web.document.body!.append(a);
  a.click();
  a.remove();
  Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
}

/// Cho khách chọn một ảnh trong máy, thu nhỏ rồi trả về. Ảnh không rời khỏi máy.
/// Trả về null nếu khách không chọn; báo lỗi nếu file không đọc được.
Future<Uint8List?> pickPhoto() => _pick(_shrink);

/// Chọn một ảnh, cắt giữa theo đúng khổ và nén cho tới khi không quá [maxBytes].
/// Vẽ lại nên vị trí chụp ghi trong file gốc cũng mất theo.
Future<Uint8List?> pickCover(int width, int height, int maxBytes) => _pick((file) async {
      final bitmap = await web.window.createImageBitmap(file).toDart;
      final scale = min(bitmap.width / width, bitmap.height / height);
      final w = width * scale, h = height * scale;
      try {
        for (final quality in const [.85, .75, .65, .5, .35]) {
          final jpeg = await _jpeg(bitmap, ((bitmap.width - w) / 2, (bitmap.height - h) / 2, w, h), width, height, quality);
          if (jpeg.length <= maxBytes) return jpeg;
        }
      } finally {
        bitmap.close();
      }
      throw StateError('Ảnh quá nặng');
    });

Future<Uint8List?> _pick(Future<Uint8List> Function(web.File) read) {
  final done = Completer<Uint8List?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';
  input.style.display = 'none';
  web.document.body!.append(input);
  void finish(FutureOr<Uint8List?> value) {
    input.remove();
    if (!done.isCompleted) done.complete(value);
  }

  input.addEventListener(
      'change',
      ((web.Event _) {
        final file = input.files?.item(0);
        finish(file == null ? null : read(file));
      }).toJS);
  input.addEventListener('cancel', ((web.Event _) => finish(null)).toJS);
  input.click();
  return done.future;
}

/// Ảnh máy chụp thường rất lớn: thu về cạnh dài 2000 điểm cho nhẹ máy.
Future<Uint8List> _shrink(web.File file) async {
  final bitmap = await web.window.createImageBitmap(file).toDart;
  final scale = min(1.0, 2000 / max(bitmap.width, bitmap.height));
  final small = await _jpeg(
    bitmap,
    (0, 0, bitmap.width.toDouble(), bitmap.height.toDouble()),
    (bitmap.width * scale).round(),
    (bitmap.height * scale).round(),
  );
  bitmap.close();
  return small;
}

double get drawPixelRatio => web.window.devicePixelRatio;

/// Cắt viền trong suốt mà Flutter web chừa quanh ảnh (một điểm màn hình mỗi
/// bên), đưa về đúng khổ và nén JPEG cho nhẹ.
Future<Uint8List> finishImage(Uint8List png, int width, int height) async {
  final bitmap =
      await web.window.createImageBitmap(web.Blob([png.toJS].toJS, web.BlobPropertyBag(type: 'image/png'))).toDart;
  final edge = drawPixelRatio + .5;
  final done = await _jpeg(bitmap, (edge, edge, width - 1, height - 1), width, height);
  bitmap.close();
  return done;
}

/// Vẽ phần [from] (trái, trên, rộng, cao) của ảnh vào khổ mới.
Future<Uint8List> _jpeg(web.ImageBitmap bitmap, (double, double, double, double) from, int width, int height,
    [double quality = .92]) async {
  final canvas = web.HTMLCanvasElement()
    ..width = width
    ..height = height;
  (canvas.getContext('2d')! as web.CanvasRenderingContext2D)
      .drawImage(bitmap, from.$1, from.$2, from.$3, from.$4, 0, 0, width.toDouble(), height.toDouble());
  final blob = Completer<web.Blob?>();
  canvas.toBlob(((web.Blob? b) => blob.complete(b)).toJS, 'image/jpeg', quality.toJS);
  final result = await blob.future;
  canvas.width = canvas.height = 0; // Safari giữ bộ nhớ của khung vẽ nếu không thu về 0.
  if (result == null) throw StateError('Không tạo được ảnh');
  return (await result.arrayBuffer().toDart).toDart.asUint8List();
}
