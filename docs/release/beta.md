# Beta với giáo viên (US-37)

Kế hoạch và quy trình cho đợt dùng thử. Mọi việc với người thật (tuyển, phát bản thử,
thu phản hồi, nộp store) do chủ dự án làm; agent chỉ sửa lỗi từ bảng lỗi và tổng hợp
vào [`docs/beta-feedback.md`](../beta-feedback.md) từ dữ liệu chủ dự án cung cấp.
Không ghi số liệu hay phản hồi chưa có thật.

## Mục tiêu (theo AC)

| AC | Điều kiện | Ai xác nhận |
| --- | --- | --- |
| US-37-AC1 | ≥ 12 tester tham gia liên tục 14 ngày trên closed test Google Play; ≥ 8 giáo viên đã dùng cho một bài kiểm tra thật | Chủ dự án, theo Play Console và Google Form |
| US-37-AC2 | Không còn lỗi **S1** (mục [Mức độ](#mức-độ-lỗi)) ở trạng thái mở | Bảng lỗi, review PR sửa lỗi |
| US-37-AC3 | `docs/beta-feedback.md` có tổng hợp phản hồi và thứ tự ưu tiên phase 2 | Chủ dự án duyệt |
| US-37-AC4 | Đã gửi "Apply for production" trên Play Console và nộp bản xem xét App Store | Chủ dự án |

## Tuyển tester

- Tuyển 15–20 giáo viên THCS/THPT (dự phòng người bỏ giữa chừng; Play cần ≥ 12 người
  liên tục 14 ngày). Ưu tiên nhiều môn và vài người dùng iPhone.
- Mỗi người cần một tài khoản Google (Android) hoặc Apple ID (iOS) để mời.
- Ghi danh sách tester ở nơi riêng của chủ dự án, **không commit vào repo** (email, số
  điện thoại là dữ liệu cá nhân).

## Lịch

| Ngày | Việc |
| --- | --- |
| N−3 | Closed test và TestFlight sẵn sàng theo [README](README.md); tạo Google Form và nhóm Zalo |
| N | Gửi link tham gia; ghi ngày bắt đầu vào nợ phát hành của US-36 |
| N+1…N+13 | Giáo viên dùng cho một bài kiểm tra thật; dev phân loại lỗi hằng ngày, phát bản vá khi có lỗi S1 |
| N+7 | Nhắc điền Google Form; kiểm số tester đang tham gia |
| N+14 | Kiểm đủ 12 tester liên tục; chốt bảng lỗi; tổng hợp `beta-feedback.md` |
| N+14…N+16 | Apply for production (Play); nộp App Store review |

## Kịch bản dùng thử (gửi kèm link)

1. Cài app từ Play (bấm "Become a tester" trước) hoặc TestFlight.
2. Soạn hoặc dán một đề thật, trộn 4 mã đề.
3. In đề và phiếu trả lời, cho học sinh làm.
4. Chấm bằng camera cả lớp, sửa tay các bài app đánh dấu "cần xem lại".
5. Xuất Excel.
6. Điền Google Form.

## Câu hỏi Google Form

Không hỏi họ tên học sinh, SBD, điểm hay ảnh phiếu (quy tắc 7 trong `AGENTS.md`).

1. Môn, khối dạy (lựa chọn).
2. Máy dùng: Android / iPhone, tên máy (văn bản ngắn).
3. Đã dùng cho bài kiểm tra thật chưa? (Có / Chưa) — đếm cho AC1.
4. Số bài đã chấm trong lần đó (số).
5. Thời gian chấm cả lớp, tính từ lúc mở camera đến khi xong (phút).
6. Số bài phải sửa tay (số).
7. Có bài nào app chấm sai mà **không** đánh dấu "cần xem lại" không? (Có / Không / Không rõ) — có thì mô tả, đây là lỗi S1.
8. App có bị thoát đột ngột không? Lúc đang làm gì? (văn bản).
9. Có mất dữ liệu (bộ đề, kết quả chấm) không? (Có / Không) — có thì mô tả.
10. Mức dễ dùng 1–5.
11. Điều khó chịu nhất (văn bản).
12. Tính năng muốn có tiếp theo (chọn nhiều): kho câu hỏi và tag, nhập từ Word, rút đề theo ma trận, khác (ghi rõ).
13. Sẵn sàng trả 100.000 đ một lần cho gói Pro không? (Có / Có thể / Không) và vì sao.

## Nhóm Zalo

- Dùng để báo lỗi nhanh và gửi link bản vá.
- Ghim tin: "Không gửi ảnh phiếu có tên hoặc SBD học sinh. Cần ảnh thì che tên, SBD
  trước khi gửi." Ảnh lỗi có dữ liệu học sinh không đưa vào repo hay issue công khai.
- Hướng dẫn tester gửi nhật ký kỹ thuật từ Cài đặt (US-35) khi báo crash; nhật ký
  không chứa nội dung câu hỏi, SBD hay điểm.

## Mức độ lỗi

| Mức | Định nghĩa | Xử lý |
| --- | --- | --- |
| **S1** nghiêm trọng | Mất dữ liệu; chấm sai không đánh dấu "cần xem lại" (lỗi im lặng); crash khi chấm; bảng đáp án sai sau khi trộn; không cài hoặc không mở được app | Sửa ngay, phát bản vá trong 48 giờ. AC2 yêu cầu không còn S1 mở |
| **S2** cao | Chặn một bước của kịch bản nhưng có cách vòng (ví dụ in lệch phải in lại, phiếu đọc chậm, xuất Excel thiếu cột); crash ngoài màn chấm | Sửa trong đợt beta nếu kịp |
| **S3** thường | Khó dùng, chữ sai, bố cục lệch, chậm nhưng dùng được | Gom vào bản sau hoặc phase 2 |
| **Đề xuất** | Tính năng mới | Đưa vào thứ tự ưu tiên phase 2 trong `beta-feedback.md` |

Chấm sai **có** đánh dấu "cần xem lại" không phải S1; ghi số lượng vào mục đo đạc để
xem lại ngưỡng OMR (không hạ ngưỡng Gate 1, Gate 2 khi chưa hỏi chủ dự án).

## Bảng lỗi

- Mỗi lỗi là một GitHub issue nhãn `beta` và một nhãn `S1`/`S2`/`S3`. Nội dung: phiên
  bản app, máy, bước tái hiện, kết quả mong đợi. Không dán dữ liệu học sinh.
- Lỗi S1 sửa theo `docs/agents/playbooks/review-and-debug.md`: test tái hiện trước,
  sửa, PR riêng mang tiêu đề `US-37: …` và số issue. Lỗi chấm ảnh thêm ảnh (đã che
  dữ liệu, chủ dự án cung cấp) vào `test/fixtures/omr/`.
- Kiểm AC2: `gh issue list --label beta --label S1 --state open` trả về rỗng.

## Bản vá cho tester

1. Tăng `version` trong `pubspec.yaml` (build number +1).
2. Build theo [README](README.md) (`tool/build_release_android.dart`, `flutter build ipa`).
3. Tải lên đúng track closed test / TestFlight; gửi ghi chú bản vá trong nhóm Zalo.

## Sau beta

1. Tổng hợp Google Form và bảng lỗi vào `docs/beta-feedback.md`.
2. Sắp xếp lại thứ tự phase 2 trong `docs/02-ke-hoach-phat-hanh.md` theo đề xuất đã
   được chủ dự án duyệt.
3. Apply for production (Play), nộp App Store review; ghi ngày vào nợ phát hành.
