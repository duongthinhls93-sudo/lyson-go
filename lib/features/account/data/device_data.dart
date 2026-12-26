import '../../../core/services/account.dart';
import '../../../core/services/favorites.dart';
import '../../../core/services/storage_service.dart';
import '../../around/data/around_me.dart';
import '../../journey/data/trip_notes.dart';
import '../../journey/data/trip_stage.dart';
import '../../passport/data/passport.dart';
import '../../passport/screens/keepsake_screen.dart';
import '../../reviews/data/visits.dart';
import '../../reviews/screens/review_screen.dart';
import '../../trip/data/trip_money.dart';
import '../../trip/data/trip_plan.dart';
import 'account_sync.dart';

/// Xoá mọi thứ khách đã tạo trên máy này. Thêm một nơi lưu mới thì thêm vào đây
/// và vào trang "Quyền riêng tư và điều khoản".
///
/// Khách đang đăng nhập thì app đăng xuất trước, bản sao trong tài khoản vẫn còn.
/// Trả về false khi chưa sao lưu được: lúc đó đã đăng xuất nhưng chưa xoá gì.
Future<bool> eraseDeviceData() async {
  if (Account.instance.isSignedIn && !await AccountSync.instance.signOut()) return false;
  Favorites.instance.replace({});
  Passport.instance.replace(stamps: {}, heard: {});
  TripStore.instance.clear(everything: true);
  TripMoney.instance.clear();
  TripNotes.instance.clear();
  TripStageStore.instance.clear();
  Visits.instance.clear();
  AroundMe.instance.forget();
  await StorageService.remove(KeepsakeScreen.nameKey);
  await StorageService.removeAll(ReviewScreen.draftPrefix);
  return true;
}
