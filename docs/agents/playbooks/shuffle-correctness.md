# Tính đúng của trộn đề

Một đáp án sai trong bảng đáp án là cả lớp bị chấm sai. Trộn đề (`packages/shuffler`, US-16, US-17) và mọi chỗ đọc kết quả trộn đi qua các bước sau, theo thứ tự.

1. **Đọc AC và mục "Thuật toán trộn đề"** trong `docs/01-ke-hoach-san-pham.md`. Không đọc cả tệp kế hoạch.
2. **Viết test trước** bằng `package:test` (skill `dart-add-unit-test`). Trường hợp biên từ AC: đề 1 câu, mọi câu giữ vị trí, mọi câu khoá thứ tự đáp án, đề ngắn hơn số mã (cảnh báo `LOW_DIVERSITY`), hai đáp án trùng nội dung.
3. **Property test cho bất biến**, gắn tag `property` (`@Tags(['property'])`), chạy trên ít nhất 1.000 bộ đề ngẫu nhiên sinh từ seed cố định:
   - Mỗi mã đề chứa đủ mọi câu, mỗi câu đúng một lần.
   - `answer_key[i]` trỏ về đúng nội dung đáp án đúng gốc của câu ở vị trí i.
   - Câu giữ vị trí ở đúng chỗ; câu khoá thứ tự đáp án giữ nguyên A–D.
   - Cùng seed, cùng đầu vào thì cùng kết quả, byte nào ra byte nấy.
   - Phân bố chữ cái đúng nằm trong biên của AC (ví dụ đề 40 câu: 8–12 mỗi chữ, không quá 3 chữ giống nhau liên tiếp).
4. **Hàm thuần.** `generateVariants` không đọc giờ máy, `Random()` không seed, DB hay cấu hình. PRNG có seed truyền qua tham số; seed lưu cùng mã đề.
5. **Lưu kết quả, không tính lại.** Mỗi mã đề lưu sẵn thứ tự câu, hoán vị đáp án và `answer_key`. Bộ chấm, PDF và màn xem trước chỉ đọc bản đã lưu; không gọi lại thuật toán để "đoán" thứ tự.
6. **Khoá sau khi trộn** (US-17). Sửa câu hỏi hoặc đáp án của bộ đề đã khoá bị chặn ở repository, không chỉ ở giao diện. Chỉ US-28 đổi đáp án đúng, và phải chấm lại mọi bài đã lưu.
7. **Hiệu năng.** 24 mã cho đề 60 câu dưới 1 giây trên máy dev; đo bằng test có `Stopwatch`, không bằng cảm giác.
8. **Khi tìm ra lỗi:** thêm test tái hiện với seed cụ thể trước, rồi mới sửa. Không sửa kỳ vọng cho khớp mã.

Khi AC và kế hoạch sản phẩm khác nhau, AC thắng; nếu AC tự mâu thuẫn, dừng, ghi trong backlog và hỏi chủ dự án.
