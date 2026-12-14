# Hướng dẫn cho agent

**1001 bộ đề** là app di động (iOS và Android) cho giáo viên THCS/THPT: soạn đề trắc nghiệm 4 đáp án, trộn thành nhiều mã đề, xuất PDF đề kèm phiếu trả lời có QR, chấm phiếu bằng camera (OMR), quản lý kho câu hỏi và tag. Kế hoạch, story và mockup đã chốt. Việc của bạn là triển khai đúng thứ tự trong `docs/backlog.md`. Phạm vi hiện tại là **MVP** (mốc M1 đến M7); không làm story phase 2 khi chủ dự án chưa yêu cầu.

Tệp này được nạp vào mọi phiên, nên chỉ chứa những gì luôn cần. Chi tiết nằm ở các tệp được trỏ tới; chỉ mở khi việc đang làm cần đến.

## Đọc gì, khi nào

| Khi | Đọc |
| --- | --- |
| Bắt đầu một việc | `docs/backlog.md`, rồi đúng một tệp `docs/stories/BD-XX.md` |
| Quy ước chung, Definition of Done | `docs/stories/README.md` |
| Làm giao diện | Tệp `design/mockups/*.html` mà story trỏ tới, `design/tokens.json`, `design/README.md` |
| Mô hình dữ liệu, trộn đề, phiếu trả lời, OMR | Mục tương ứng trong `docs/01-ke-hoach-san-pham.md` |
| Gate, phạm vi mốc | `docs/02-ke-hoach-phat-hanh.md` |

Không đọc cả thư mục `docs/stories/` hay `design/mockups/`. Không đọc `design/canvas-source/` khi code app.

## Công nghệ đã chốt

- Flutter (chốt phiên bản bằng fvm), Dart, Riverpod, go_router. Material 3, giao diện theo `design/tokens.json`, font Be Vietnam Pro.
- Lưu trữ: Drift (SQLite) trên máy. Không backend, không đăng nhập ở MVP. Mọi tính năng chạy được khi mất mạng.
- PDF: `pdf` + `printing`, nhúng font có dấu tiếng Việt. QR: vẽ bằng `pdf`, đọc bằng OpenCV.
- Xử lý ảnh: `opencv_dart` 2.x (hoặc `opencv_core`), chạy trong isolate. Camera: `camera`.
- Logic thuần tách thành package Dart riêng để test không cần máy: `packages/omr`, `packages/shuffler`.
- Kiểm tra: `flutter analyze`, `flutter test`, CI GitHub Actions build APK mỗi PR. Build iOS trên Mac.

BD-02 có thể đổi lựa chọn thư viện OpenCV; khi đó cập nhật mục này theo `docs/spikes/opencv.md`.

## Quy tắc

- Một story một nhánh, một PR. Tên nhánh `bd-XX-mo-ta-ngan`. Đánh dấu `[x]` trong `docs/backlog.md` khi story đạt Definition of Done.
- Mọi chuỗi giao diện là tiếng Việt có dấu, lấy từ tệp l10n, không viết cứng.
- `SheetLayout` (BD-03) là nguồn toạ độ duy nhất cho cả bộ vẽ PDF lẫn bộ chấm; không viết cứng số đo ở nơi khác.
- Bộ đề đã trộn thì khoá: không sửa câu hỏi, đáp án; chỉ BD-28 được đổi đáp án đúng và chấm lại.
- Thêm câu từ kho vào đề là sao chép (`source_bank_id`), không tham chiếu.
- Khi không chắc chắn, bộ chấm đánh dấu "cần xem lại", không đoán. Không có lỗi im lặng.
- Không gửi nội dung câu hỏi, SBD, điểm hay ảnh phiếu ra ngoài máy, kể cả trong log báo lỗi.

## Câu hỏi mở

Danh sách ở cuối `docs/backlog.md`. Chúng không chặn việc code; dùng phương án đề xuất trong tài liệu và ghi chú dưới task khi gặp.
