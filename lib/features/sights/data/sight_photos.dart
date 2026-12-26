import '../../booking/data/places.dart';
import 'sights.dart';

/// Lần đổi gần nhất của ảnh chủ app tự chụp cho điểm này. Null khi chưa đưa ảnh lên.
///
/// Ảnh nằm chung kho với ảnh cơ sở, mỗi điểm một ảnh, và hiện trước ảnh có sẵn trong app.
String? ownPhotoAt(Sight s) => Places.instance.photoAt(s.id);

/// Có ảnh để hiện không: ảnh có sẵn trong app, hoặc ảnh chủ app đưa lên.
bool showsPhoto(Sight s) => s.hasPhoto || ownPhotoAt(s) != null;
