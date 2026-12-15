# omr

Package Dart thuần cho nhận dạng ảnh phiếu trả lời (OMR) và đọc QR của **1001 bộ đề**, dùng `dartcv4` (OpenCV 4.13.0 qua `dart:ffi`), không phụ thuộc Flutter UI.

## Tính năng hiện có (US-02)

- `detectArucoMarkers(Uint8List imageBytes)`: giải mã ảnh xám và phát hiện marker ArUco (`DICT_4X4_50`), trả về danh sách ID, toạ độ 4 góc, kích thước ảnh và thời gian xử lý (ms).
- `generateSyntheticArucoSheet(...)` và `generateBlankImage(...)`: sinh ảnh tổng hợp cho unit test và benchmark (không dùng để tuyên bố đạt Gate 1/Gate 2).

## Chạy test

Cần `cmake` trên `PATH` (trên Linux có thể thêm thư mục `cmake` của Android SDK vào `PATH`):

```bash
cd packages/omr
fvm dart test
```
