# Tính đúng của phiếu trả lời và chấm ảnh (OMR)

Mục tiêu sản phẩm: chấm đúng hoặc nói rõ là không chắc. Lỗi im lặng (chấm sai mà không cảnh báo) tệ hơn mọi lỗi khác. Áp dụng cho `lib/core/sheet_layout/` (US-03), `packages/omr` (US-05, US-24, US-31), camera (US-23) và chấm từ ảnh (US-30).

## SheetLayout là nguồn duy nhất

1. Mọi toạ độ (marker ArUco, vùng QR, khung SBD, lưới ô, cỡ ô) nằm trong `SheetLayout`, đơn vị mm, có số phiên bản (`v1`). PDF vẽ từ nó, bộ chấm đọc từ nó. Thấy một số đo ở nơi khác là lỗi.
2. Đổi bố cục phiếu là đổi phiên bản: payload QR mang phiên bản (`1001|v1|…`), bộ chấm chọn layout theo phiên bản, phiếu cũ vẫn chấm được.
3. Test của SheetLayout: vẽ phiếu ra ảnh (raster PDF), rồi cho bộ chấm đọc lại phiếu tô giả lập; kết quả phải khớp 100%. Test này chạy trên máy dev, không cần camera.

## Pipeline chấm

1. Tìm 4 marker; thiếu marker thì từ chối ảnh với lý do cụ thể ("Không thấy góc dưới phải"), không đoán.
2. Biến đổi phối cảnh về khổ chuẩn theo SheetLayout.
3. Đọc QR, kiểm checksum. QR sai hoặc không thuộc bộ đề nào thì dừng, không chấm theo mã đề đoán.
4. Ngưỡng tô tính theo từng phiếu (Otsu trên vùng ô), không dùng hằng số.
5. Mỗi câu: không tô, tô một ô, tô nhiều ô, tô mờ/tẩy chưa sạch. Mọi trường hợp không rõ ràng ra "cần xem lại" kèm lý do; không chọn hộ.
6. SBD đọc như câu hỏi: thiếu chữ số hay mơ hồ thì "cần xem lại".
7. Chạy trong isolate. Một khung hình lỗi không làm rơi app; camera stream bỏ khung khi isolate còn bận.

## Bộ ảnh hồi quy (US-06 trở đi)

- `test/fixtures/omr/` chứa ảnh chụp thật (nhiều máy, ánh sáng, góc nghiêng, giấy nhăn, bút chì/bút bi) và một tệp kết quả mong đợi cho mỗi ảnh. `README.md` của thư mục ghi nguồn ảnh, ngưỡng gate và cách thêm ảnh.
- Check `omr-fixtures` chạy `packages/omr/tool/regress.dart` trên toàn bộ thư mục, in tỉ lệ ô đọc đúng, số ô "cần xem lại", số lỗi im lặng, và thoát khác 0 khi thấp hơn ngưỡng hoặc có lỗi im lặng.
- Gate 1 (US-06): ≥ 98% ô đọc đúng trên 30 phiếu thật. Gate 2 (US-31): ≥ 99,5% và 0 lỗi im lặng. Báo số thật, không làm tròn lên.
- Thêm ảnh vào bộ là thay đổi có review. Không xoá ảnh khó để tăng tỉ lệ.
- Ảnh không chứa tên hay mặt học sinh thật; dùng SBD giả.

## Thiết bị

Camera, lấy nét, đèn flash và tốc độ xử lý chỉ kiểm được trên máy thật. Báo rõ máy, hệ điều hành, điều kiện ánh sáng. Máy ảo chỉ chứng minh luồng chấm từ ảnh thư viện.

## Dấu hiệu làm sai

Một hằng số pixel trong bộ chấm; ngưỡng tô cố định; nhánh `else` chọn đáp án "gần nhất"; QR lỗi nhưng vẫn ra điểm; OpenCV chạy trên isolate UI; tỉ lệ gate tính trên ảnh tổng hợp.
