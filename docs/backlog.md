# Backlog

Thứ tự trong tệp này là thứ tự làm. Đánh dấu `[x]` khi task đạt Definition of Done (xem `docs/stories/README.md`). Ghi chú ngắn ngay dưới task nếu có phần dang dở, quyết định mới, hoặc AC cần chủ dự án xem.

Không sửa tiêu đề dòng checkbox khi thêm ghi chú. Ước lượng tính bằng giờ làm khi có AI agent hỗ trợ. Lộ trình, gate và phạm vi từng phase: `docs/02-ke-hoach-phat-hanh.md`.

## MVP (177 giờ, khoảng 10 tuần)

### M1 · Spike rủi ro (tuần 1–2, 38 giờ)

- [ ] [BD-01](stories/BD-01.md) Khởi tạo project Flutter và CI build (4 giờ, Must)
- [ ] [BD-02](stories/BD-02.md) Spike: chạy opencv_dart trên Android và iPhone (8 giờ, Must)
- [ ] [BD-03](stories/BD-03.md) SheetLayout v1: đặc tả toạ độ phiếu (6 giờ, Must)
- [ ] [BD-04](stories/BD-04.md) Sinh PDF phiếu trả lời mẫu (6 giờ, Must)
- [ ] [BD-05](stories/BD-05.md) Prototype OMR trên ảnh tĩnh (10 giờ, Must)
- [ ] [BD-06](stories/BD-06.md) Bộ ảnh test OMR, script hồi quy, Gate 1 (4 giờ, Must)
  - Gate 1: ≥ 98% ô đọc đúng trên 30 phiếu thật. Chưa đạt thì không mở M2.

### M2 · Khung app và soạn đề (tuần 3, 22 giờ)

- [ ] [BD-07](stories/BD-07.md) Khung điều hướng và design system (3 giờ, Must)
- [ ] [BD-08](stories/BD-08.md) CSDL Drift: schema và repository (3 giờ, Must)
- [ ] [BD-45](stories/BD-45.md) Schema kho câu hỏi, nhóm tag và tag (3 giờ, Must)
- [ ] [BD-09](stories/BD-09.md) Danh sách bộ đề (2 giờ, Must)
- [ ] [BD-10](stories/BD-10.md) Tạo và sửa thông tin bộ đề (2 giờ, Must)
- [ ] [BD-11](stories/BD-11.md) Soạn câu hỏi và 4 đáp án (4 giờ, Must)
- [ ] [BD-12](stories/BD-12.md) Ảnh minh họa cho câu hỏi và đáp án (2 giờ, Should)
- [ ] [BD-13](stories/BD-13.md) Quản lý danh sách câu hỏi (2 giờ, Must)
- [ ] [BD-14](stories/BD-14.md) Giữ vị trí câu và khóa thứ tự đáp án (1 giờ, Must)

### M3 · Trộn đề (tuần 4, 17 giờ)

- [ ] [BD-15](stories/BD-15.md) Dán nhanh khối văn bản để tạo nhiều câu (4 giờ, Should)
- [ ] [BD-16](stories/BD-16.md) Thư viện trộn đề và unit test (6 giờ, Must)
- [ ] [BD-17](stories/BD-17.md) Sinh mã đề và khóa bộ đề (4 giờ, Must)
- [ ] [BD-18](stories/BD-18.md) Xem trước mã đề và bảng đáp án (3 giờ, Must)

### M4 · Xuất PDF (tuần 5, 17 giờ)

- [ ] [BD-19](stories/BD-19.md) Thông tin đầu đề trong Cài đặt (2 giờ, Should)
- [ ] [BD-20](stories/BD-20.md) Dựng PDF đề thi theo mã đề (8 giờ, Must)
- [ ] [BD-21](stories/BD-21.md) Xuất, chia sẻ và in gói PDF (4 giờ, Must)
- [ ] [BD-22](stories/BD-22.md) In thử thực tế và chỉnh bố cục (3 giờ, Must)

### M5 · Chấm bằng camera (tuần 6–7, 38 giờ)

- [ ] [BD-23](stories/BD-23.md) Màn hình camera chấm bài (8 giờ, Must)
- [ ] [BD-24](stories/BD-24.md) Pipeline OMR bản production (10 giờ, Must)
- [ ] [BD-25](stories/BD-25.md) Hiển thị kết quả và lưu bài làm (5 giờ, Must)
- [ ] [BD-26](stories/BD-26.md) Danh sách bài đã chấm (3 giờ, Must)
- [ ] [BD-27](stories/BD-27.md) Xem lại và sửa tay bài làm (5 giờ, Must)
- [ ] [BD-28](stories/BD-28.md) Sửa đáp án đúng và chấm lại (3 giờ, Should)
- [ ] [BD-29](stories/BD-29.md) Xuất điểm ra Excel/CSV (2 giờ, Must)
- [ ] [BD-30](stories/BD-30.md) Chấm từ ảnh trong thư viện (2 giờ, Could)

### M6 · Hiệu chỉnh độ chính xác (tuần 8, 17 giờ)

- [ ] [BD-31](stories/BD-31.md) Hiệu chỉnh OMR và Gate 2 (10 giờ, Must)
  - Gate 2: ≥ 99,5% ô đọc đúng và 0 lỗi im lặng. Chưa đạt thì không phát hành.
- [ ] [BD-32](stories/BD-32.md) Sao lưu và khôi phục dữ liệu (4 giờ, Should)
- [ ] [BD-33](stories/BD-33.md) Onboarding và bộ đề mẫu (3 giờ, Should)

### M7 · Phát hành (tuần 9–10, 28 giờ)

- [ ] [BD-34](stories/BD-34.md) Màn hình Cài đặt hoàn chỉnh (2 giờ, Should)
- [ ] [BD-35](stories/BD-35.md) Báo lỗi crash và nhật ký (2 giờ, Should)
- [ ] [BD-36](stories/BD-36.md) Chuẩn bị phát hành lên store (8 giờ, Must)
- [ ] [BD-37](stories/BD-37.md) Beta với giáo viên và xử lý phản hồi (16 giờ, Must)

## Phase 2 · sau MVP (93 giờ)

- [ ] [BD-46](stories/BD-46.md) Quản lý nhóm tag và tag (5 giờ, Must)
- [ ] [BD-47](stories/BD-47.md) Bộ chọn tag (component dùng chung) (3 giờ, Must)
- [ ] [BD-48](stories/BD-48.md) Kho câu hỏi: danh sách, tìm, lọc, sắp xếp, nhóm (6 giờ, Must)
- [ ] [BD-49](stories/BD-49.md) Soạn và sửa câu hỏi trong kho (4 giờ, Must)
- [ ] [BD-50](stories/BD-50.md) Thêm câu hỏi từ kho vào bộ đề (5 giờ, Must)
- [ ] [BD-51](stories/BD-51.md) Lưu câu hỏi từ bộ đề vào kho (3 giờ, Must)
- [ ] [BD-52](stories/BD-52.md) Gắn tag bộ đề; lọc, sắp xếp, nhóm danh sách bộ đề (5 giờ, Must)
- [ ] [BD-38](stories/BD-38.md) Nhập câu hỏi từ file Word (16 giờ, Must)
- [ ] [BD-39](stories/BD-39.md) Công thức Toán (LaTeX) (16 giờ, Must)
- [ ] [BD-40](stories/BD-40.md) Nhóm câu hỏi dùng chung đoạn dẫn (6 giờ, Should)
- [ ] [BD-41](stories/BD-41.md) Lớp học và danh sách học sinh (8 giờ, Should)
- [ ] [BD-42](stories/BD-42.md) Thống kê bài kiểm tra (6 giờ, Should)
- [ ] [BD-43](stories/BD-43.md) Gói Pro và giới hạn bản miễn phí (8 giờ, Must)
- [ ] [BD-44](stories/BD-44.md) In phiếu trả lời trống hàng loạt (2 giờ, Could)

## Phase 3 · epic chưa chia story

Các epic này sẽ được chia thành ticket chi tiết sau khi có số liệu bán hàng và phản hồi từ phase 2.

| Epic | Nội dung chính | Ghi chú kỹ thuật |
| --- | --- | --- |
| Câu Đúng/Sai 4 ý | Mỗi câu có 4 ý, học sinh tô Đ/S từng ý; chấm theo thang điểm số ý đúng của [Quyết định 764/QĐ-BGDĐT](https://luatvietnam.vn/tin-van-ban-moi/ban-hanh-cau-truc-de-thi-tot-nghiep-thpt-tu-2025-186-97053-article.html) (ví dụ đúng 1 ý được 0,1 điểm, 2 ý được 0,25 điểm) | Cần SheetLayout v2 có vùng phần II; trộn được thứ tự ý a–d |
| Câu trả lời ngắn | Học sinh tô đáp số gồm dấu trừ, dấu phẩy và chữ số | Lưới tô theo cột ký tự; giáo viên khai báo các cách viết đáp số được chấp nhận |
| Đề 3 phần theo khung của Bộ | Một bộ đề gồm phần I (ABCD), phần II (Đúng/Sai), phần III (trả lời ngắn); trộn riêng trong từng phần | Xây trên hai epic trên; PDF đề và phiếu theo mẫu 3 phần |
| Rút đề theo ma trận | Tự rút đề từ kho câu hỏi theo ma trận tag, ví dụ 4 câu Nhận biết Chương 1 + 2 câu Vận dụng Chương 2 | Dựa trên kho câu hỏi và tag (BD-45 → BD-52); không cần đổi cấu trúc dữ liệu |
| Đồng bộ đám mây | Đăng nhập, tự sao lưu, dùng trên nhiều máy | Cần backend; gắn với gói năm |
| Chia sẻ bộ đề | Gửi bộ đề cho đồng nghiệp qua file hoặc link, nhập vào máy họ | File định dạng riêng dựa trên định dạng sao lưu BD-32 |

## Câu hỏi mở

Các quyết định dưới đây đã có đề xuất trong kế hoạch. Chủ dự án xác nhận hoặc đổi trước khi làm story liên quan.

Năm quyết định dưới đây ảnh hưởng đến mô hình dữ liệu và bố cục phiếu, nên chốt trước để không phải làm lại.

| # | Câu hỏi | Đề xuất |
| --- | --- | --- |
| 1 | Chỉ hỗ trợ câu 4 đáp án, hay cả định dạng thi mới? | MVP chỉ ABCD; thiết kế dữ liệu theo "loại câu hỏi" để phase 3 thêm Đúng/Sai và trả lời ngắn |
| 2 | Câu hỏi có công thức, hình ảnh không? | MVP: chữ + 1 ảnh/câu; công thức Toán/Lý (LaTeX) để phase 2 |
| 3 | Giáo viên nhập câu hỏi bằng gì? | MVP gõ trên app; phase 2 nhập từ file Word/văn bản theo cú pháp quy ước |
| 4 | Cách tính điểm? | Điểm/câu = điểm tối đa ÷ số câu; cho chọn làm tròn 0,25 / 0,1 / không làm tròn |
| 5 | Đánh số mã đề thế nào? | Theo thói quen trường VN: 3 chữ số (101, 102…); tối đa 24 mã/bộ đề ở MVP |

Về quyết định 1: từ năm 2025, đề thi tốt nghiệp THPT các môn trắc nghiệm có tới ba dạng câu hỏi là nhiều lựa chọn, Đúng/Sai và trả lời ngắn ([Tuyển Sinh Số](https://tuyensinhso.vn/?p=339748)). Ví dụ môn Toán gồm 12 câu chọn đáp án, 4 câu Đúng/Sai, 6 câu trả lời ngắn ([Hocmai](https://huongnghiep.hocmai.vn/?p=23161)). Trường THPT sẽ dần ra đề kiểm tra theo khung này, nên đây là tính năng quyết định bán được cho giáo viên cấp 3 hay không. Giáo viên THCS và các bài kiểm tra 15 phút vẫn dùng ABCD thuần, đủ để ra mắt MVP.

Về quyết định 3: giáo viên thường đã có sẵn câu hỏi trong Word. Gõ 40 câu × 5 ô nhập trên điện thoại rất mệt, nên tính năng nhập file là ưu tiên số 1 của phase 2.

- Thêm câu từ kho vào đề là sao chép, không tham chiếu (BD-45).
- Lọc theo tag: cùng nhóm là "một trong", khác nhóm là "tất cả" (BD-48).
- Giá gói Pro: đang để `[GIÁ BÁN]` trong mockup T04 (BD-43).
