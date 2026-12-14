# PDF đề thi, phiếu trả lời và in

Áp dụng cho US-04, US-19 đến US-22 và mọi thay đổi trong `lib/core/pdf/`.

1. **Font.** Nhúng TTF có dấu tiếng Việt (Be Vietnam Pro cho tiêu đề, Noto Sans hoặc Be Vietnam Pro cho nội dung) qua `pw.Font.ttf` từ `assets/fonts/`. Font mặc định của `pdf` lỗi dấu. Test: render một trang có đủ dấu (ă, ơ, ư, ạ, ỹ, Đ) và so golden.
2. **Phiếu trả lời** vẽ từ `SheetLayout` (xem [omr-correctness](omr-correctness.md)); không vẽ lưới bằng số đo riêng. QR theo payload `1001|v1|<short_id>|<mã đề>|<số câu>|<checksum>`.
3. **Đề thi.** Thứ tự câu và đáp án lấy từ mã đề đã lưu. Đầu đề lấy từ Cài đặt (US-19). Câu dài và ảnh không bị cắt giữa trang; khối câu không tách khỏi đáp án của nó.
4. **Kích thước.** A4, lề theo AC. Không thu nhỏ chữ hay lề để nhét vừa trang; chữ nội dung không dưới 11 pt.
5. **Hiệu năng.** Dựng PDF nhiều mã đề chạy ngoài isolate UI và có tiến độ; 24 mã đề 60 câu không làm treo màn hình.
6. **Golden.** `test/golden/` giữ ảnh raster (150 dpi) của trang đề mẫu và phiếu mẫu. Đổi bố cục thì cập nhật golden trong cùng PR (`flutter test --update-goldens test/golden`) và ghi lý do; reviewer mở ảnh golden đổi.
7. **Chia sẻ và in** (US-21) qua `printing`/`share_plus`. Kiểm trên máy ảo tới bảng chia sẻ; in thử trên giấy thật và đo toạ độ phiếu (US-22) là việc trên máy thật, ghi kết quả đo vào ghi chú story.
8. **Dữ liệu.** Tệp PDF tạm nằm trong thư mục cache của app và được dọn sau khi chia sẻ.
