#!/bin/bash
# Build bản web, kèm giờ đóng gói (giờ Việt Nam) hiện ở cuối tab Cá nhân. Xong thì chạy tools/deploy_web.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
flutter build web --release --base-href "/lyson-go/" --web-renderer html \
  --dart-define=BUILD="$(TZ=Asia/Ho_Chi_Minh date '+%H:%M %d/%m/%Y')"
# Thiếu dòng này thì khung quét mã QR không chạy.
grep -q MobileScannerWeb .dart_tool/flutter_build/*/web_plugin_registrant.dart
