# Kế hoạch phát hành

Các mốc của MVP, điều kiện qua mốc và phạm vi sau MVP. Story chi tiết: `docs/stories/BD-xx.md`.

## Lộ trình MVP

Mỗi ô là một mốc, độ rộng tỷ lệ với số tuần. Hai gate là điểm dừng bắt buộc: chưa đạt thì không chuyển sang mốc sau.

![Lộ trình MVP: 7 mốc, 2 gate, 10 tuần](images/lo-trinh-mvp.png)

Closed test của Google Play chạy song song với BD-37, nên cần tuyển đủ 12 giáo viên ngay từ tuần 8.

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

Kết thúc mốc này, giáo viên chấm được cả lớp bằng camera, sửa được bài đọc sai và xuất bảng điểm. Đây là mốc nặng nhất, nên làm BD-23 và BD-24 song song theo từng lát mỏng: camera chỉ tìm marker trước, rồi mới nối dần các bước sau.

### M6 – Hiệu chỉnh độ chính xác (tuần 8, 17 giờ)

Kết thúc mốc này, bộ chấm đạt Gate 2 và app đủ an toàn để giao cho giáo viên thật dùng thử.

### M7 – Phát hành (tuần 9–10, 28 giờ)

Kết thúc mốc này, app có bản beta trên cả hai store và đủ điều kiện xin lên production của Google Play. BD-37 là giờ dự phòng để sửa lỗi từ phản hồi thật.

### Phase 2 (sau MVP, 93 giờ)

Thứ tự dưới đây là đề xuất ban đầu; sắp xếp lại theo phản hồi beta trong `docs/beta-feedback.md` trước khi bắt đầu.

Nhóm **Kho câu hỏi & tag** (BD-46 → BD-52) đứng đầu phase 2: nhập từ Word (BD-38) có thể đổ thẳng vào kho, và rút đề theo ma trận ở phase 3 dựa trên kho và tag. Phần dữ liệu đã làm sẵn ở BD-45 trong M2. Mockup: [trang Kho câu hỏi & tag](../design/mockups/DS-08-kho-cau-hoi-tag.html).

## Tất cả story

Ticket đã xếp theo thứ tự nên làm. MVP gồm 7 mốc, tổng 177 giờ; phase 2 khoảng 93 giờ.

| ID | Ticket | Mốc | Loại | Ưu tiên | Giờ | Phụ thuộc |
| --- | --- | --- | --- | --- | --- | --- |
| BD-01 | Khởi tạo project Flutter và CI build | M1 | Tech | Must | 4 | – |
| BD-02 | Spike: chạy opencv\_dart trên Android và iPhone | M1 | Spike | Must | 8 | 01 |
| BD-03 | SheetLayout v1: đặc tả toạ độ phiếu | M1 | Tech | Must | 6 | 01 |
| BD-04 | Sinh PDF phiếu trả lời mẫu | M1 | Tech | Must | 6 | 03 |
| BD-05 | Prototype OMR trên ảnh tĩnh | M1 | Spike | Must | 10 | 02, 03, 04 |
| BD-06 | Bộ ảnh test OMR, script hồi quy, Gate 1 | M1 | Tech | Must | 4 | 05 |
| BD-07 | Khung điều hướng và design system | M2 | Tech | Must | 3 | 01 |
| BD-08 | CSDL Drift: schema và repository | M2 | Tech | Must | 3 | 01 |
| BD-45 | Schema kho câu hỏi, nhóm tag và tag | M2 | Tech | Must | 3 | 08 |
| BD-09 | Danh sách bộ đề | M2 | Feature | Must | 2 | 07, 08 |
| BD-10 | Tạo và sửa thông tin bộ đề | M2 | Feature | Must | 2 | 09 |
| BD-11 | Soạn câu hỏi và 4 đáp án | M2 | Feature | Must | 4 | 10 |
| BD-12 | Ảnh minh họa cho câu hỏi và đáp án | M2 | Feature | Should | 2 | 11 |
| BD-13 | Quản lý danh sách câu hỏi | M2 | Feature | Must | 2 | 11 |
| BD-14 | Giữ vị trí câu và khóa thứ tự đáp án | M2 | Feature | Must | 1 | 11 |
| BD-15 | Dán nhanh khối văn bản để tạo nhiều câu | M3 | Feature | Should | 4 | 11 |
| BD-16 | Thư viện trộn đề và unit test | M3 | Tech | Must | 6 | 08 |
| BD-17 | Sinh mã đề và khóa bộ đề | M3 | Feature | Must | 4 | 13, 16 |
| BD-18 | Xem trước mã đề và bảng đáp án | M3 | Feature | Must | 3 | 17 |
| BD-19 | Thông tin đầu đề trong Cài đặt | M4 | Feature | Should | 2 | 07 |
| BD-20 | Dựng PDF đề thi theo mã đề | M4 | Feature | Must | 8 | 18, 19 |
| BD-21 | Xuất, chia sẻ và in gói PDF | M4 | Feature | Must | 4 | 04, 20 |
| BD-22 | In thử thực tế và chỉnh bố cục | M4 | Chore | Must | 3 | 21 |
| BD-23 | Màn hình camera chấm bài | M5 | Feature | Must | 8 | 06, 17 |
| BD-24 | Pipeline OMR bản production | M5 | Tech | Must | 10 | 05, 23 |
| BD-25 | Hiển thị kết quả và lưu bài làm | M5 | Feature | Must | 5 | 24 |
| BD-26 | Danh sách bài đã chấm | M5 | Feature | Must | 3 | 25 |
| BD-27 | Xem lại và sửa tay bài làm | M5 | Feature | Must | 5 | 26 |
| BD-28 | Sửa đáp án đúng và chấm lại | M5 | Feature | Should | 3 | 27 |
| BD-29 | Xuất điểm ra Excel/CSV | M5 | Feature | Must | 2 | 26 |
| BD-30 | Chấm từ ảnh trong thư viện | M5 | Feature | Could | 2 | 24 |
| BD-31 | Hiệu chỉnh OMR và Gate 2 | M6 | Tech | Must | 10 | 24–27 |
| BD-32 | Sao lưu và khôi phục dữ liệu | M6 | Feature | Should | 4 | 08 |
| BD-33 | Onboarding và bộ đề mẫu | M6 | Feature | Should | 3 | 21, 25 |
| BD-34 | Màn hình Cài đặt hoàn chỉnh | M7 | Feature | Should | 2 | 19 |
| BD-35 | Báo lỗi crash và nhật ký | M7 | Tech | Should | 2 | 01 |
| BD-36 | Chuẩn bị phát hành lên store | M7 | Chore | Must | 8 | 31 |
| BD-37 | Beta với giáo viên và xử lý phản hồi | M7 | Chore | Must | 16 | 36 |
| BD-46 | Quản lý nhóm tag và tag | P2 | Feature | Must | 5 | 45 |
| BD-47 | Bộ chọn tag (component dùng chung) | P2 | Feature | Must | 3 | 46 |
| BD-48 | Kho câu hỏi: danh sách, tìm, lọc, sắp xếp, nhóm | P2 | Feature | Must | 6 | 47 |
| BD-49 | Soạn và sửa câu hỏi trong kho | P2 | Feature | Must | 4 | 11, 12, 48 |
| BD-50 | Thêm câu hỏi từ kho vào bộ đề | P2 | Feature | Must | 5 | 13, 48 |
| BD-51 | Lưu câu hỏi từ bộ đề vào kho | P2 | Feature | Must | 3 | 47, 48 |
| BD-52 | Gắn tag bộ đề; lọc, sắp xếp, nhóm danh sách bộ đề | P2 | Feature | Must | 5 | 09, 10, 47 |
| BD-38 | Nhập câu hỏi từ file Word | P2 | Feature | Must | 16 | 11 |
| BD-39 | Công thức Toán (LaTeX) | P2 | Feature | Must | 16 | 11, 20 |
| BD-40 | Nhóm câu hỏi dùng chung đoạn dẫn | P2 | Feature | Should | 6 | 16, 20 |
| BD-41 | Lớp học và danh sách học sinh | P2 | Feature | Should | 8 | 26 |
| BD-42 | Thống kê bài kiểm tra | P2 | Feature | Should | 6 | 26 |
| BD-43 | Gói Pro và giới hạn bản miễn phí | P2 | Feature | Must | 8 | 37 |
| BD-44 | In phiếu trả lời trống hàng loạt | P2 | Feature | Could | 2 | 21 |

## Phase 3

Các epic này sẽ được chia thành ticket chi tiết sau khi có số liệu bán hàng và phản hồi từ phase 2.

| Epic | Nội dung chính | Ghi chú kỹ thuật |
| --- | --- | --- |
| Câu Đúng/Sai 4 ý | Mỗi câu có 4 ý, học sinh tô Đ/S từng ý; chấm theo thang điểm số ý đúng của [Quyết định 764/QĐ-BGDĐT](https://luatvietnam.vn/tin-van-ban-moi/ban-hanh-cau-truc-de-thi-tot-nghiep-thpt-tu-2025-186-97053-article.html) (ví dụ đúng 1 ý được 0,1 điểm, 2 ý được 0,25 điểm) | Cần SheetLayout v2 có vùng phần II; trộn được thứ tự ý a–d |
| Câu trả lời ngắn | Học sinh tô đáp số gồm dấu trừ, dấu phẩy và chữ số | Lưới tô theo cột ký tự; giáo viên khai báo các cách viết đáp số được chấp nhận |
| Đề 3 phần theo khung của Bộ | Một bộ đề gồm phần I (ABCD), phần II (Đúng/Sai), phần III (trả lời ngắn); trộn riêng trong từng phần | Xây trên hai epic trên; PDF đề và phiếu theo mẫu 3 phần |
| Rút đề theo ma trận | Tự rút đề từ kho câu hỏi theo ma trận tag, ví dụ 4 câu Nhận biết Chương 1 + 2 câu Vận dụng Chương 2 | Dựa trên kho câu hỏi và tag (BD-45 → BD-52); không cần đổi cấu trúc dữ liệu |
| Đồng bộ đám mây | Đăng nhập, tự sao lưu, dùng trên nhiều máy | Cần backend; gắn với gói năm |
| Chia sẻ bộ đề | Gửi bộ đề cho đồng nghiệp qua file hoặc link, nhập vào máy họ | File định dạng riêng dựa trên định dạng sao lưu BD-32 |
