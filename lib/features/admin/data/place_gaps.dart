import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../map/data/map_data.dart' show mapLayers;
import '../../partner/data/partner_access.dart';

/// Số đang hiện cho khách nhưng gọi không được, ví dụ di động dư một chữ số.
bool wrongPhone(Place p) => p.hasPhone && formatPhone(p.phone) == null;

/// Thiếu thứ khách cần nhất: số gọi được, và giá (tiệm thuốc, cây xăng thì không cần giá).
bool needsWork(Place p) => !p.hasPhone || wrongPhone(p) || (!p.isUtility && !p.hasPrice);

/// Những mục cơ sở còn thiếu, theo thứ tự nên hỏi.
List<String> gapsOf(Place p) => [
      if (!p.hasPhone) 'số điện thoại',
      if (!p.isUtility && !p.hasPrice) 'giá',
      if (!p.hasHours) 'giờ mở cửa',
      if (p.photoAt == null) 'ảnh',
      if (mapLayers.containsKey(p.category) && pointOf(p.id) == null) 'vị trí',
    ];
