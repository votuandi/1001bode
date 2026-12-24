# Phát hành lên store (US-36)

Quy trình đưa 1001 bộ đề lên Google Play và App Store, và danh sách việc còn lại trước
khi phát hành. Những gì làm được trong repo đã có sẵn; phần cần tài khoản store, khoá
ký thật hay quyết định của chủ dự án nằm ở mục **Nợ phát hành**.

| Tệp | Nội dung |
| --- | --- |
| [privacy-policy.md](privacy-policy.md) | Chính sách quyền riêng tư để đăng trên tên miền riêng (US-36-AC3) |
| [data-safety.md](data-safety.md) | Câu trả lời Data safety (Google), App Privacy (Apple), chuỗi giải thích quyền |
| [store-listing.md](store-listing.md) | Mô tả ngắn và dài, 5 ảnh chụp kèm chú thích, kịch bản video 30 giây |
| [beta.md](beta.md) | Kế hoạch beta với giáo viên, câu hỏi Google Form, mức độ lỗi, bản vá (US-37) |
| `android/key.properties.example` | Mẫu cấu hình upload key |
| `tool/build_release_android.dart` | Build `.aab` release đã ký và obfuscate |

## Bản release không có công cụ dev (US-36-AC2)

- Menu dev (biểu tượng trên tab Bộ đề) và các màn `…/dev/…` (component gallery, kiểm
  OpenCV, SheetLayout, phiếu mẫu, chấm ảnh tĩnh) chỉ có khi `kDebugMode`
  (`devToolsEnabledProvider`). Bản release và profile không có menu và không đăng ký
  route dev, nên không mở được bằng địa chỉ.
- "Tạo dữ liệu mẫu", "Xoá toàn bộ dữ liệu" và "Gây crash thử" chỉ nằm trong menu dev.
  Bản release không tự tạo dữ liệu: chỉ có nhóm tag mặc định (dữ liệu nền của sản
  phẩm) và bộ đề mẫu khi giáo viên bấm "Dùng thử bộ đề mẫu" ở màn giới thiệu (US-33).
- `debugPrint` thành no-op ở release (`silenceDebugLogs` trong `lib/main.dart`), kể cả
  dòng in từ package. Lỗi vẫn vào nhật ký kỹ thuật trên máy và Sentry (US-35).
- Kiểm: `test/features/dev/release_build_test.dart`,
  `test/core/diagnostics/release_logging_test.dart`.

## Upload key (US-36-AC4)

Google Play dùng **Play App Signing**: Google giữ khoá ký app; ta chỉ giữ **upload key**
để ký bản tải lên. Mất upload key thì xin Google đặt lại được, nhưng mất vài ngày.

1. Tạo key **ngoài repo** (một lần):

   ```bash
   keytool -genkeypair -v -keystore ~/bode-keys/bode1001-upload.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Chép `android/key.properties.example` thành `android/key.properties` (git bỏ qua
   tệp này cùng `*.jks`, `*.keystore`) và điền đường dẫn tuyệt đối, mật khẩu.
   Trên CI dùng biến môi trường thay cho tệp: `BODE_UPLOAD_STORE_FILE`,
   `BODE_UPLOAD_STORE_PASSWORD`, `BODE_UPLOAD_KEY_ALIAS`, `BODE_UPLOAD_KEY_PASSWORD`
   (keystore giải từ secret base64 vào thư mục tạm).
3. Sao lưu an toàn ngoài repo, ít nhất hai nơi độc lập:
   - tệp `.jks` trong trình quản lý mật khẩu (tệp đính kèm) hoặc ổ mã hoá;
   - mật khẩu store, mật khẩu key và alias trong trình quản lý mật khẩu;
   - bản thứ hai ngoại tuyến (USB mã hoá cất riêng).
   Ghi vào checklist bên dưới nơi đã cất (không ghi mật khẩu vào repo).
4. Thiếu upload key, `build.gradle.kts` ký bản release bằng debug key và in cảnh báo,
   để CI và `flutter run --release` vẫn chạy; Play Console từ chối bản ký debug, nên
   bản đó không thể lên store. `tool/build_release_android.dart` từ chối build khi thiếu key.

iOS: chứng chỉ phân phối và provisioning profile do Xcode quản lý (Automatically
manage signing) trong tài khoản Apple Developer; xuất `.p12` của chứng chỉ phân phối và
cất cùng chỗ với upload key.

## Số phiên bản

`version: x.y.z+n` trong `pubspec.yaml`: `x.y.z` là `versionName` / `CFBundleShortVersionString`
(hiện trong Cài đặt), `n` là `versionCode` / `CFBundleVersion`. Mỗi bản tải lên store
tăng `n` (store không nhận lại số cũ); đổi `x.y.z` khi có thay đổi người dùng thấy.
Bản đầu tiên: `1.0.0+1`.

## Build release

Android (`.aab` cho Play, ký upload key, obfuscate Dart):

```bash
SENTRY_DSN=<DSN từ Sentry> fvm dart run tool/build_release_android.dart
```

Thư mục `build/symbols/android/<phiên bản>` chứa symbol để đọc stack trace; cất cùng
bản phát hành (hoặc tải lên Sentry, xem Nợ phát hành). Không commit DSN.

iOS (trên Mac):

```bash
fvm flutter build ipa --release --obfuscate --split-debug-info=build/symbols/ios/<phiên bản> \
  --dart-define=SENTRY_DSN=<DSN>
```

rồi mở `build/ios/archive/Runner.xcarchive` bằng Xcode Organizer › Distribute App ›
App Store Connect, hoặc `xcrun altool`/Transporter.

## Closed test Google Play (US-36-AC1)

Tài khoản Google Play cá nhân tạo sau 13/11/2023 phải chạy closed test với **ít nhất
12 tester tham gia liên tục 14 ngày** trước khi được xin production.

1. Play Console › Testing › Closed testing › tạo track, thêm danh sách email tester
   (Google Group hoặc danh sách email), tối thiểu 12 người, nên tuyển 15–20 để dự phòng.
2. Tải `.aab` lên, điền trang store, Data safety, xếp hạng nội dung, chính sách quyền
   riêng tư; gửi duyệt.
3. Gửi link tham gia cho tester; mỗi người phải bấm "Become a tester" và cài app từ
   Play. Theo dõi số tester đang tham gia hằng ngày; ghi ngày bắt đầu và ngày đủ
   14 ngày vào checklist.
4. Sau 14 ngày: Dashboard › Apply for production, trả lời bảng câu hỏi về closed test.

## TestFlight

App Store Connect › tạo app (bundle id `vn.bode1001.bode1001`), tải build từ Xcode,
điền App Privacy theo `data-safety.md`, thêm tester nội bộ hoặc nhóm tester ngoài
(cần duyệt Beta App Review), mời qua email.

## Nợ phát hành

Mục nào chưa xong thì không phát hành. Người làm: chủ dự án, trừ khi ghi khác.

- [ ] **AC1:** tài khoản Google Play, closed test ≥ 12 tester liên tục 14 ngày, ngày
  bắt đầu `____`, ngày đủ `____`.
- [ ] **AC4:** tạo upload key, sao lưu ở hai nơi ngoài repo; nơi cất: `____`.
- [ ] **AC3:** điền các `[GIỮ CHỖ]` trong `privacy-policy.md`, đăng trên tên miền riêng;
  cập nhật `lib/core/links/external_links.dart` (tên miền, hộp thư góp ý, mã App Store).
- [ ] Sentry: tạo project, bật "Prevent Storing of IP Addresses", DSN vào secret CI;
  cân nhắc `sentry_dart_plugin` để tải symbol obfuscate (hiện cất thủ công).
- [ ] Icon app và splash: chưa có thiết kế (đang là icon mặc định của Flutter); khi có
  ảnh nguồn 1024×1024 thì sinh icon Android, iOS và màn khởi động theo màu chính.
- [ ] 5 ảnh chụp màn hình và video 30 giây theo `store-listing.md` (video cần máy thật).
- [ ] Duyệt mô tả store, danh mục, xếp hạng nội dung.
- [ ] Apple Developer, bản TestFlight đầu tiên (cần Mac).
- [ ] Gate 1 và Gate 2 (`docs/gates.md`) vẫn chặn phát hành.
- [ ] **US-61, `gate2-v2`:** phiếu 3 phần chỉ phát hành khi đạt ngưỡng Gate 2 đo riêng
  trên ≥ 200 ảnh chụp thật của phiếu v2 (`docs/gates.md`). Trạng thái: chưa đo, chưa có
  ảnh nào; ảnh phiếu "4 đáp án" và ảnh tổng hợp không tính.
- [ ] **US-37-AC1:** chạy beta theo [beta.md](beta.md): ≥ 12 tester liên tục 14 ngày,
  ≥ 8 giáo viên dùng cho bài kiểm tra thật (đếm từ Google Form).
- [ ] **US-37-AC2:** không còn issue `beta` + `S1` mở.
- [ ] **US-37-AC3:** điền [`docs/beta-feedback.md`](../beta-feedback.md) từ dữ liệu thật,
  duyệt thứ tự phase 2.
- [ ] **US-37-AC4:** Apply for production trên Play Console; nộp App Store review.
- Quyết định (2026-12-19, chủ dự án): merge phần tài liệu US-37 (PR #47) ở cổng phát
  triển; US-37-AC1..AC4 thành nợ kiểm chứng phát hành (`before_release`), do chủ dự
  án chạy beta và nộp store. Chưa AC nào đạt; checkbox US-37 trong backlog giữ `[ ]`.
