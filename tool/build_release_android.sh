#!/usr/bin/env bash
# US-36: Google Play release bundle, signed with the upload key and obfuscated.
#
#   SENTRY_DSN=... tool/build_release_android.sh
#
# Needs android/key.properties or BODE_UPLOAD_* variables (docs/release/README.md).
# Refuses to build without them: a debug-signed bundle cannot go to the store.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ ! -f android/key.properties && -z "${BODE_UPLOAD_STORE_FILE:-}" ]]; then
  echo "Thiếu upload key: tạo android/key.properties (xem android/key.properties.example)" >&2
  echo "hoặc đặt BODE_UPLOAD_STORE_FILE, BODE_UPLOAD_STORE_PASSWORD, BODE_UPLOAD_KEY_ALIAS, BODE_UPLOAD_KEY_PASSWORD." >&2
  exit 1
fi
if [[ -z "${SENTRY_DSN:-}" ]]; then
  echo "Cảnh báo: SENTRY_DSN rỗng, bản này không gửi báo lỗi (US-35)." >&2
fi

version=$(grep -E '^version:' pubspec.yaml | awk '{print $2}')
symbols="build/symbols/android/$version"

fvm flutter build appbundle --release \
  --obfuscate --split-debug-info="$symbols" \
  --dart-define=SENTRY_DSN="${SENTRY_DSN:-}"

echo "Bundle: build/app/outputs/bundle/release/app-release.aab ($version)"
echo "Lưu thư mục $symbols ngoài repo: cần nó để đọc stack trace đã obfuscate."
