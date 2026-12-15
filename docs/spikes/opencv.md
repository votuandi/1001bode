# Spike US-02: Đánh giá `opencv_dart` cho OMR trên Android và iOS

- **Story:** [US-02](../stories/US-02.md)
- **Ngày thực hiện:** 2026-12-14
- **SDK:** Flutter `3.50.3` (FVM `.fvmrc`), Dart `3.14.3`
- **Thư viện thử nghiệm:** `opencv_dart` `^2.3.3` (bọc `dartcv4` `^2.3.3`, OpenCV `4.13.0`) + `image_picker` `^1.2.4`

## 1. Quyết định thư viện

**Quyết định: dùng `opencv_dart` 2.3.3 (`dartcv4` 2.3.3) với cấu hình chọn module tối giản.**

Lý do:

1. **`opencv_core` đã ngừng duy trì** và được hợp nhất vào dòng `opencv_dart` 2.x / `dartcv4` 2.x (sử dụng Dart Native Assets / `hooks`).
2. **Tách kiến trúc sạch cho `packages/omr`:** `packages/omr` chỉ phụ thuộc `dartcv4: ^2.3.3` (thuần Dart, không import Flutter) nên chạy được `dart test` trực tiếp trên máy dev và CI Linux; ứng dụng Flutter khai báo `opencv_dart: ^2.3.3` + `omr` (path dependency).
3. **Chọn lọc module giúp giảm dung lượng và bỏ FFMPEG:** cấu hình `hooks.user_defines.dartcv4.include_modules` chỉ bật 5 module cần cho phiếu trả lời và OMR:
   - `imgcodecs` (giải mã/mã hoá JPEG/PNG/WebP)
   - `imgproc` (ảnh xám, ngưỡng Otsu, `getPerspectiveTransform`, `warpPerspective`, Laplacian)
   - `calib3d` (phụ thuộc bắt buộc của `objdetect` và `aruco`)
   - `objdetect` (`QRCodeDetector` cho US-05 và phụ thuộc của `aruco`)
   - `aruco` (`ArucoDetector`, `ArucoDictionary`, `DICT_4X4_50`)
   - Các module nặng không cần thiết (`dnn`, `videoio`, `highgui`, `ml`, `photo`, `stitching`, `video`, `freetype`, …) bị tắt hoàn toàn.
4. **Hiệu năng và tính ổn định:** phát hiện 4 marker ArUco (`DICT_4X4_50`) trên ảnh 12 MP (`4000 × 3000`) chỉ mất ~80–90 ms trên máy dev Linux x64, chạy trong `Isolate.run` nên không chặn luồng UI. Không cần chuyển sang phương án dự phòng bằng Dart thuần (`package:image`).
5. **Tối ưu tiếp theo cho bản phát hành:** `dartcv4` 2.3.3 hỗ trợ `treeshake: true` trên Dart 3.13+ cho bản AOT (release); có thể bật sau khi hoàn tất US-05/US-06 để cắt thêm dung lượng binary nếu cần.

## 2. Dung lượng APK tăng thêm (Android)

Đo bằng `fvm flutter build apk --release --split-per-abi` trước và sau khi thêm `opencv_dart` 2.3.3 + `image_picker` 1.2.4 + `packages/omr`:

| Artifact | Trước spike (US-01) | Sau spike (US-02) | Tăng thêm |
| --- | --- | --- | --- |
| `app-armeabi-v7a-release.apk` | 12.7 MB | 21.3 MB | +8.6 MB |
| `app-arm64-v8a-release.apk` | 15.2 MB | 28.7 MB | +13.5 MB |
| `app-x86_64-release.apk` | 16.4 MB | 33.8 MB | +17.4 MB |

> Ghi chú: khi phát hành qua Android App Bundle (AAB) trên Google Play, mỗi thiết bị chỉ tải đúng một ABI (chủ yếu `arm64-v8a`, tổng ~28.7 MB, tăng +13.5 MB so với khung trống). Thời gian build lần đầu cả 3 ABI trên máy dev (NDK 28.2 + Ninja): ~18 phút; các lần build tiếp theo dùng lại cache `.dart_tool/hooks_runner/shared/dartcv4/build/`.

- **IPA (iOS):** chưa đo được trên máy Linux hiện tại (thiếu Mac/Xcode); ghi vào nợ kiểm chứng iOS (`docs/agents/ios-regression.md`) và bổ sung khi build trên Mac.

## 3. Thời gian xử lý ảnh 12 MP

- **Từ điển marker:** `DICT_4X4_50` (4×4 bit, khoảng cách Hamming tối thiểu 4, ô bit lớn nên bền với ảnh chụp mờ và bản photocopy).
- **Cách xử lý:** giải mã trực tiếp sang ảnh xám (`IMREAD_GRAYSCALE`) và chạy `ArucoDetector.detectMarkers` trong `Isolate.run` (`lib/core/vision/aruco_isolate_service.dart`), giải phóng toàn bộ handle native (`Mat`, `ArucoDetector`, `Vec*`) trong khối `finally`.

| Thiết bị / Môi trường | Ảnh thử | Thời gian xử lý (`elapsedMs`) | Trạng thái |
| --- | --- | --- | --- |
| Máy dev Linux x64 (`packages/omr/example/omr_example.dart`) | Ảnh tổng hợp 12 MP (`4000 × 3000`, 4 marker ID `0, 1, 2, 3`) | 87 ms / 84 ms / 79 ms (3 lần chạy) | Đã đo |
| Máy Android giá rẻ thật | Ảnh chụp thật 12 MP (tờ giấy 4 marker ArUco) | _Chờ kiểm trên máy thật_ | Nợ thiết bị thật (`android-device`) |
| iPhone thật | Ảnh chụp thật 12 MP (tờ giấy 4 marker ArUco) | _Chờ kiểm trên máy thật (cần Mac/Xcode)_ | Nợ thiết bị thật (`ios-device`) |

> Lưu ý: ảnh tổng hợp chỉ dùng cho unit test và đo thời gian thô trên máy dev, không dùng để tuyên bố đạt Gate 1 hay thay thế kiểm chứng trên máy thật.

## 4. Các lỗi build đã gặp và cách sửa

1. **Module `aruco` và `objdetect` bị tắt mặc định trong `dartcv4` 2.3.3:**
   - *Hiện tượng:* gọi `ArucoDetector` sẽ thiếu symbol native nếu không bật module trong hook.
   - *Cách sửa:* khai báo `hooks.user_defines.dartcv4.include_modules: [imgcodecs, imgproc, calib3d, objdetect, aruco]` trong cả `pubspec.yaml` gốc và `packages/omr/pubspec.yaml`.
2. **Lỗi `Exception: Failed to find cmake version: latest` khi chạy `dart test` ở `packages/omr` trên Linux host:**
   - *Nguyên nhân:* `native_toolchain_cmake` tìm `cmake` trên `PATH` cho `targetOS: linux`; máy dev chỉ có `cmake` 3.22.1 nằm trong Android SDK (`/home/votuandi/Android/Sdk/cmake/3.22.1/bin`).
   - *Cách sửa:* thêm thư mục `cmake` của Android SDK vào `PATH` (hoặc cài gói `cmake` hệ thống). Trên GitHub Actions `ubuntu-latest`, `cmake` đã có sẵn trên `PATH`.
3. **Biên dịch OpenCV 4.13.0 từ mã nguồn lần đầu tốn thời gian (`DARTCV_BUILD_OPENCV_FROM_SOURCE=ON`):**
   - *Hiện tượng:* lần build đầu tải và biên dịch OpenCV 4.13.0 + `opencv_contrib` qua CMake (trên Linux x64 GCC 15 mất ~11 phút, trong đó `agast_score.cpp` do `calib3d` kéo theo `features2d` tốn ~2 phút; trên Android NDK Clang + Ninja nhanh hơn). Các lần build/test sau tái sử dụng cache trong `.dart_tool/hooks_runner/shared/dartcv4/build/` gần như tức thì.
   - *CI đã xử lý (PR riêng cho workflow, không nằm trong PR story):* PR #3 thêm `actions/cache` cho bản build OpenCV của hook `dartcv4` (`.dart_tool/hooks_runner/shared/dartcv4`, cả ở gốc và `packages/omr`) và nâng `timeout-minutes` của `app-checks` lên 75 phút cho lần build cold cache. Sau đó CI vẫn đỏ vì runner hết đĩa ở bước "Android debug build" (đĩa trống ~15 GB không đủ cho OpenCV dựng cho nhiều ABI, bước lưu cache cũng thất bại); PR #4 thêm bước giải phóng đĩa đầu job (~34 GB trống) và cho build debug CI chỉ `android-arm64`.
4. **Quyền đọc thư viện ảnh trên iOS cho `image_picker`:**
   - *Cách sửa:* bổ sung `NSPhotoLibraryUsageDescription` vào `ios/Runner/Info.plist` để tránh crash khi chạm "Chọn ảnh" trên iPhone thật.

## 5. Phạm vi đã kiểm và phần còn nợ máy thật

- **Đã kiểm:**
  - Unit test `packages/omr`: phát hiện đủ 4 marker + toạ độ 4 góc, ảnh trắng trả danh sách rỗng không crash, dữ liệu hỏng ném `ArucoDetectionException`, ảnh 12 MP (`4000 × 3000`).
  - Widget test `test/features/scan/opencv_check_screen_test.dart`: mở màn hình "OpenCV check" từ menu dev (chỉ hiện ở bản debug), trạng thái rỗng, trạng thái đang xử lý trong isolate không đứng UI, hiển thị khung xanh + ID + thống kê (ms, kích thước), thông báo "Không tìm thấy marker", và trạng thái lỗi không crash.
  - Build APK release cho Android (`armeabi-v7a`, `arm64-v8a`, `x86_64`).
- **Còn chờ kiểm trên máy thật (chưa đánh dấu `[x]` DoD):**
  - Chạy màn hình "OpenCV check" trên 1 máy Android giá rẻ thật với ảnh chụp thật 12 MP, ghi lại thời gian xử lý thực tế.
  - Build và chạy trên 1 iPhone thật qua Mac/Xcode, ghi lại dung lượng IPA tăng thêm và thời gian xử lý.
