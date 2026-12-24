# Kế hoạch phát hành

Các mốc của MVP, điều kiện qua mốc và phạm vi sau MVP. Story chi tiết: `docs/stories/US-xx.md`.

## Lộ trình MVP

Mỗi ô là một mốc, độ rộng tỷ lệ với số tuần. Hai gate là điểm dừng bắt buộc: chưa đạt thì không chuyển sang mốc sau.

![Lộ trình MVP: 7 mốc, 2 gate, 10 tuần](images/lo-trinh-mvp.png)

Closed test của Google Play chạy song song với US-37, nên cần tuyển đủ 12 giáo viên ngay từ tuần 8.

## Các mốc

### M1 – Spike rủi ro (tuần 1–2, 38 giờ)

Mục tiêu của mốc này là chứng minh app đọc được phiếu tự in trước khi đầu tư vào giao diện. Mốc kết thúc bằng Gate 1.

### M2 – Khung app và soạn đề (tuần 3, 22 giờ)

Kết thúc mốc này, giáo viên tạo được một bộ đề hoàn chỉnh trên app, dữ liệu lưu bền vững.

### M3 – Trộn đề (tuần 4, 17 giờ)

Kết thúc mốc này, từ một bộ đề gốc giáo viên sinh được N mã đề khác nhau và xem được đáp án của từng mã.

### M4 – Xuất PDF (tuần 5, 17 giờ)

Kết thúc mốc này, giáo viên có file PDF đề thi và phiếu trả lời của từng mã đề, sẵn sàng để in.

### M5 – Chấm bằng camera (tuần 6–7, 38 giờ)

Kết thúc mốc này, giáo viên chấm được cả lớp bằng camera, sửa được bài đọc sai và xuất bảng điểm. Đây là mốc nặng nhất, nên làm US-23 và US-24 song song theo từng lát mỏng: camera chỉ tìm marker trước, rồi mới nối dần các bước sau.

### M6 – Hiệu chỉnh độ chính xác (tuần 8, 17 giờ)

Kết thúc mốc này, bộ chấm đạt Gate 2 và app đủ an toàn để giao cho giáo viên thật dùng thử.

### M7 – Phát hành (tuần 9–10, 28 giờ)

Kết thúc mốc này, app có bản beta trên cả hai store và đủ điều kiện xin lên production của Google Play. US-37 là giờ dự phòng để sửa lỗi từ phản hồi thật.

### Phase 2 (sau MVP, 93 giờ)

Thứ tự dưới đây là đề xuất ban đầu; sắp xếp lại theo phản hồi beta trong `docs/beta-feedback.md` trước khi bắt đầu.

Nhóm **Kho câu hỏi & tag** (US-46 → US-52) đứng đầu phase 2: nhập từ Word (US-38) có thể đổ thẳng vào kho, và rút đề theo ma trận ở phase 3 dựa trên kho và tag. Phần dữ liệu đã làm sẵn ở US-45 trong M2. Mockup: [trang Kho câu hỏi & tag](../design/mockups/DS-08-kho-cau-hoi-tag.html).

## Tất cả story

Ticket đã xếp theo thứ tự nên làm. MVP gồm 7 mốc, tổng 177 giờ; phase 2 khoảng 93 giờ.

| ID | Ticket | Mốc | Loại | Ưu tiên | Giờ | Phụ thuộc |
| --- | --- | --- | --- | --- | --- | --- |
| US-01 | Khởi tạo project Flutter và CI build | M1 | Tech | Must | 4 | – |
| US-02 | Spike: chạy opencv\_dart trên Android và iPhone | M1 | Spike | Must | 8 | 01 |
| US-03 | SheetLayout v1: đặc tả toạ độ phiếu | M1 | Tech | Must | 6 | 01 |
| US-04 | Sinh PDF phiếu trả lời mẫu | M1 | Tech | Must | 6 | 03 |
| US-05 | Prototype OMR trên ảnh tĩnh | M1 | Spike | Must | 10 | 02, 03, 04 |
| US-06 | Bộ ảnh test OMR, script hồi quy, Gate 1 | M1 | Tech | Must | 4 | 05 |
| US-07 | Khung điều hướng và design system | M2 | Tech | Must | 3 | 01 |
| US-08 | CSDL Drift: schema và repository | M2 | Tech | Must | 3 | 01 |
| US-45 | Schema kho câu hỏi, nhóm tag và tag | M2 | Tech | Must | 3 | 08 |
| US-09 | Danh sách bộ đề | M2 | Feature | Must | 2 | 07, 08 |
| US-10 | Tạo và sửa thông tin bộ đề | M2 | Feature | Must | 2 | 09 |
| US-11 | Soạn câu hỏi và 4 đáp án | M2 | Feature | Must | 4 | 10 |
| US-12 | Ảnh minh họa cho câu hỏi và đáp án | M2 | Feature | Should | 2 | 11 |
| US-13 | Quản lý danh sách câu hỏi | M2 | Feature | Must | 2 | 11 |
| US-14 | Giữ vị trí câu và khóa thứ tự đáp án | M2 | Feature | Must | 1 | 11 |
| US-15 | Dán nhanh khối văn bản để tạo nhiều câu | M3 | Feature | Should | 4 | 11 |
| US-16 | Thư viện trộn đề và unit test | M3 | Tech | Must | 6 | 08 |
| US-17 | Sinh mã đề và khóa bộ đề | M3 | Feature | Must | 4 | 13, 16 |
| US-18 | Xem trước mã đề và bảng đáp án | M3 | Feature | Must | 3 | 17 |
| US-19 | Thông tin đầu đề trong Cài đặt | M4 | Feature | Should | 2 | 07 |
| US-20 | Dựng PDF đề thi theo mã đề | M4 | Feature | Must | 8 | 18, 19 |
| US-21 | Xuất, chia sẻ và in gói PDF | M4 | Feature | Must | 4 | 04, 20 |
| US-22 | In thử thực tế và chỉnh bố cục | M4 | Chore | Must | 3 | 21 |
| US-23 | Màn hình camera chấm bài | M5 | Feature | Must | 8 | 06, 17 |
| US-24 | Pipeline OMR bản production | M5 | Tech | Must | 10 | 05, 23 |
| US-25 | Hiển thị kết quả và lưu bài làm | M5 | Feature | Must | 5 | 24 |
| US-26 | Danh sách bài đã chấm | M5 | Feature | Must | 3 | 25 |
| US-27 | Xem lại và sửa tay bài làm | M5 | Feature | Must | 5 | 26 |
| US-28 | Sửa đáp án đúng và chấm lại | M5 | Feature | Should | 3 | 27 |
| US-29 | Xuất điểm ra Excel/CSV | M5 | Feature | Must | 2 | 26 |
| US-30 | Chấm từ ảnh trong thư viện | M5 | Feature | Could | 2 | 24 |
| US-31 | Hiệu chỉnh OMR và Gate 2 | M6 | Tech | Must | 10 | 24–27 |
| US-32 | Sao lưu và khôi phục dữ liệu | M6 | Feature | Should | 4 | 08 |
| US-33 | Onboarding và bộ đề mẫu | M6 | Feature | Should | 3 | 21, 25 |
| US-34 | Màn hình Cài đặt hoàn chỉnh | M7 | Feature | Should | 2 | 19 |
| US-35 | Báo lỗi crash và nhật ký | M7 | Tech | Should | 2 | 01 |
| US-36 | Chuẩn bị phát hành lên store | M7 | Chore | Must | 8 | 31 |
| US-37 | Beta với giáo viên và xử lý phản hồi | M7 | Chore | Must | 16 | 36 |
| US-46 | Quản lý nhóm tag và tag | P2 | Feature | Must | 5 | 45 |
| US-47 | Bộ chọn tag (component dùng chung) | P2 | Feature | Must | 3 | 46 |
| US-48 | Kho câu hỏi: danh sách, tìm, lọc, sắp xếp, nhóm | P2 | Feature | Must | 6 | 47 |
| US-49 | Soạn và sửa câu hỏi trong kho | P2 | Feature | Must | 4 | 11, 12, 48 |
| US-50 | Thêm câu hỏi từ kho vào bộ đề | P2 | Feature | Must | 5 | 13, 48 |
| US-51 | Lưu câu hỏi từ bộ đề vào kho | P2 | Feature | Must | 3 | 47, 48 |
| US-52 | Gắn tag bộ đề; lọc, sắp xếp, nhóm danh sách bộ đề | P2 | Feature | Must | 5 | 09, 10, 47 |
| US-38 | Nhập câu hỏi từ file Word | P2 | Feature | Must | 16 | 11 |
| US-39 | Công thức Toán (LaTeX) | P2 | Feature | Must | 16 | 11, 20 |
| US-40 | Nhóm câu hỏi dùng chung đoạn dẫn | P2 | Feature | Should | 6 | 16, 20 |
| US-41 | Lớp học và danh sách học sinh | P2 | Feature | Should | 8 | 26 |
| US-42 | Thống kê bài kiểm tra | P2 | Feature | Should | 6 | 26 |
| US-43 | Gói Pro và giới hạn bản miễn phí | P2 | Feature | Must | 8 | 37 |
| US-44 | In phiếu trả lời trống hàng loạt | P2 | Feature | Could | 2 | 21 |

## Phase 3

Chủ dự án mở Phase 3 ngày 2026-12-24. Sáu epic được chia thành US-54 → US-67; US-43 làm sau cùng. Thứ tự làm nằm trong `docs/backlog.md`.

| ID | Ticket | Loại | Ưu tiên | Phụ thuộc |
| --- | --- | --- | --- | --- |
| US-54 | Dữ liệu câu Đúng/Sai, trả lời ngắn và cấu trúc 3 phần | Tech | Must | 45, 32, 40 |
| US-55 | SheetLayout v2 và phiếu trả lời 3 phần | Tech | Must | 03, 04, 54 |
| US-56 | Soạn câu Đúng/Sai 4 ý | Feature | Must | 11, 49, 54 |
| US-57 | Soạn câu trả lời ngắn | Feature | Must | 11, 49, 54 |
| US-58 | Bộ đề 3 phần: cấu trúc và điểm từng phần | Feature | Must | 10, 13, 50, 51, 56, 57 |
| US-59 | Trộn đề 3 phần | Feature | Must | 16, 17, 18, 58 |
| US-60 | PDF đề, phiếu và đáp án cho đề 3 phần | Feature | Must | 20, 21, 55, 59 |
| US-61 | Chấm ảnh phiếu 3 phần | Tech | Must | 24, 31, 55 |
| US-62 | Tính điểm, xem lại và xuất kết quả đề 3 phần | Feature | Must | 25, 26, 27, 28, 29, 30, 42, 59, 61 |
| US-63 | Bộ máy rút đề theo ma trận | Tech | Must | 48, 50, 54 |
| US-64 | Tạo đề từ ma trận | Feature | Must | 47, 52, 58, 63 |
| US-65 | Chia sẻ bộ đề qua tệp | Feature | Must | 32, 54 |
| US-66 | Đăng nhập Google và sao lưu mã hoá lên Drive | Feature | Should | 32, 34 |
| US-67 | Tự sao lưu và dùng trên nhiều máy | Feature | Should | 66 |

Phiếu 3 phần chỉ được phát hành khi đạt ngưỡng Gate 2 trên ảnh chụp thật của phiếu v2 (US-61).
