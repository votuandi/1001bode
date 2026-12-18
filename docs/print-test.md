# In thử thực tế (US-22)

Kết quả in và photo phiếu trả lời trên máy in thật. Mỗi lần đổi bố cục phiếu (phiên bản mới của `SheetLayout`) thì in thử lại và thêm bảng mới; không xoá kết quả cũ.

Trạng thái: **chưa in thử trên giấy**. Phần đã làm trên máy dev nằm ở [Kiểm chứng trên ảnh tổng hợp](#kiểm-chứng-trên-ảnh-tổng-hợp). Phần in, đo và photo là việc của chủ dự án (các bảng bên dưới), làm trước phát hành.

## Chuẩn bị

- Bản build **debug** của app (menu Dev chỉ có ở bản debug) trên điện thoại thật.
- Một bộ đề 40 câu đã trộn, ít nhất 1 mã đề. Xuất "Gộp để in" hoặc "Chỉ phiếu trả lời" từ S09 → "Xuất PDF" (US-21).
- Thước kẻ thép hoặc thước nhựa có vạch mm, dài ≥ 30 cm. Đọc tới 0,5 mm.
- Ba máy: laser văn phòng, in phun, máy photocopy của trường. Ghi đúng tên máy và hãng.
- Bảng khoảng đo danh định lấy từ SheetLayout, không chép tay:

```bash
fvm dart run packages/omr/tool/print_reference.dart --questions 40
```

Kết quả cho SheetLayout v1, 40 câu (mm; cột 97% và 95% là khi máy in co và đặt giữa trang):

| Mã | Khoảng đo | 100% | 97% | 95% |
| --- | --- | --- | --- | --- |
| M1 | Ngang: mép trái marker trên trái → mép phải marker trên phải | 190,0 | 184,3 | 180,5 |
| M2 | Dọc: mép trên marker trên trái → mép dưới marker dưới trái | 277,0 | 268,7 | 263,1 |
| M3 | Lề trái: mép giấy → mép trái marker trên trái | 10,0 | 12,9 | 14,8 |
| M4 | Lề trên: mép giấy → mép trên marker trên trái | 10,0 | 14,2 | 16,9 |
| M5 | Cạnh marker trên trái | 10,0 | 9,7 | 9,5 |
| M6 | Cạnh QR | 22,0 | 21,3 | 20,9 |
| M7 | Câu 1: tâm ô A → tâm ô D | 21,0 | 20,4 | 19,9 |

Tỷ lệ in = M1 đo / 190,0 (ngang) và M2 đo / 277,0 (dọc). Không suy tỷ lệ từ M3, M4 vì lề còn phụ thuộc cách máy đặt trang.

## Các bước cho mỗi máy

1. **In 100%.** Trong hộp thoại in chọn "Kích thước thực tế" / "100%" / tắt "Vừa trang". In 1 trang đề và 1 phiếu. Đo M1–M7 trên phiếu, ghi vào bảng.
2. **In "Vừa trang".** In lại phiếu với "Vừa trang" (Fit to page) bật. Đo M1, M2, tính tỷ lệ co, ghi lại.
3. **Kiểm bằng mắt** trên cả hai bản: chữ tiếng Việt có dấu đủ và rõ trên đề và phiếu; viền ô tròn và chữ A–D trong ô thấy rõ; 4 marker đen đặc, đủ, không bị cắt mép; QR không nhoè.
4. **Tô phiếu.** Trên bản in 100%, tô SBD và 40 câu theo đáp án biết trước (ghi lại đáp án đã tô; để trống 2–3 câu). Tô bằng bút chì 2B hoặc bút bi đen.
5. **Photo 2 lần.** Photo phiếu đã tô trên máy photocopy của trường (100%, chế độ chữ), rồi photo tiếp bản photo đó. Giữ cả 3 tờ: bản gốc, photo lần 1, photo lần 2.
6. **Chấm.** Mở app → menu Dev → "Chấm ảnh tĩnh". Chụp từng tờ (bản in 100%, bản "Vừa trang" đã tô nếu có, photo lần 2), ánh sáng phòng bình thường, chụp thẳng. Ghi: chấm được hay mã lỗi; số câu đúng/40; số câu "cần xem lại"; SBD đúng hay sai; mã đề đọc từ QR hay lưới.
7. Ảnh chụp không chứa tên học sinh thật. Nếu muốn đưa ảnh vào bộ hồi quy, làm theo `test/fixtures/omr/README.md`.

## Tiêu chí đạt

- In 100%: M1, M2 lệch ≤ 1% (≤ 1,9 mm và ≤ 2,8 mm). Lệch hơn thì ghi lại và kiểm cài đặt máy trước khi sửa bố cục.
- "Vừa trang": co không quá 5% (M1 ≥ 180,5 mm, M2 ≥ 263,1 mm) và phiếu vẫn chấm đúng.
- Photo 2 lần: chấm đúng 40/40 câu và SBD, không lỗi im lặng. Câu "cần xem lại" được phép nhưng ghi số lượng; từ chối ảnh (thiếu marker, mờ) ghi mã lỗi.
- Không marker nào bị cắt mép ở bất kỳ bản in hay bản photo nào.

## Kết quả theo máy in

Điền mỗi máy một bảng. "—" là chưa đo.

### Máy 1: laser văn phòng — chưa đo

- Máy: — · Giấy: — · Người đo, ngày: —

| Chế độ | M1 | M2 | M3 | M4 | M5 | M6 | M7 | Tỷ lệ ngang/dọc | Marker, QR, chữ | Chấm (đúng/40, xem lại, SBD) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 100% | — | — | — | — | — | — | — | — | — | — |
| Vừa trang | — | — | — | — | — | — | — | — | — | — |

### Máy 2: in phun — chưa đo

- Máy: — · Giấy: — · Người đo, ngày: —

| Chế độ | M1 | M2 | M3 | M4 | M5 | M6 | M7 | Tỷ lệ ngang/dọc | Marker, QR, chữ | Chấm (đúng/40, xem lại, SBD) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 100% | — | — | — | — | — | — | — | — | — | — |
| Vừa trang | — | — | — | — | — | — | — | — | — | — |

### Máy 3: photocopy của trường — chưa đo

- Máy: — · Bản gốc in từ máy: — · Người đo, ngày: —

| Bản | M1 | M2 | M3 | M4 | Tỷ lệ ngang/dọc | Marker, QR, chữ, ô tròn | Chấm (đúng/40, xem lại, SBD) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Photo lần 1 | — | — | — | — | — | — | — |
| Photo lần 2 | — | — | — | — | — | — | — |

### Kết luận

— (điền sau khi đo: đạt/không đạt từng tiêu chí, có cần chỉnh bố cục không)

## Kiểm chứng trên ảnh tổng hợp

Đã làm trên máy dev (2026-12-18), không thay cho in thật. Test `packages/omr/test/print_robustness_test.dart` vẽ phiếu 40 câu từ SheetLayout, giả lập in rồi chụp nghiêng 8–12°, và yêu cầu đọc đúng mọi câu, SBD và mã đề từ QR, không câu nào "cần xem lại":

| Tình huống | Kết quả |
| --- | --- |
| Co đều 3%, co đều 5% | Đúng hoàn toàn |
| Co lệch: ngang 5% dọc 3%; ngang 2% dọc 5% | Đúng hoàn toàn |
| Photo 2 lần (lệch 0,4–0,5°, dời 1–1,5 mm, phóng 99–100,5%, mờ 0,12 mm, tương phản ×1,25, nền xám, hạt mực), bút bi và bút chì | Đúng hoàn toàn |
| Phiếu trắng photo 2 lần rồi mới tô | Đúng hoàn toàn |
| Co 5% rồi photo 2 lần; có câu bỏ trống và câu tô 2 ô | Đúng hoàn toàn; câu trống báo trống, câu 2 ô báo tô nhiều |
| Máy photo rất đậm (tương phản ×1,6 mỗi lần, nền xám đậm, nhiều hạt mực) | Từ chối ảnh "thiếu marker", không đoán (xem R1) |

Bộ chấm nắn phiếu theo 4 marker nên không phụ thuộc kích thước in tuyệt đối; co đều hay co lệch đến 5% không ảnh hưởng.

## Rủi ro và việc tiếp theo

- **R1. Máy photo rất đậm làm mất marker.** Trên ảnh tổng hợp có nhiễu hạt như bản photo thường, tương phản ×1,55 mỗi lần photo vẫn chấm đúng, ×1,6 thì bộ dò ArUco (tham số mặc định của OpenCV, trên ảnh thu nhỏ) mất marker; bỏ nhiễu thì ×1,6 vẫn đạt. Bộ chấm từ chối rõ ràng, không chấm sai. Cần xác nhận bằng bản photo thật ở bước 5; nếu bản photo thật bị từ chối, chỉnh tham số dò marker (ngưỡng thích nghi, khử nhiễu trước khi dò) thuộc US-24, không đổi bố cục.
- **R2. Marker sát mép khi photo lệch.** Marker cách mép giấy 10 mm. Máy photo thường không in được 3–5 mm sát mép và đặt giấy lệch vài mm; photo 2 lần cộng dồn lệch. Đo M3, M4 trên bản photo lần 2: còn dưới 5 mm thì cân nhắc tăng lề in ở phiên bản phiếu sau.
- **Chỉnh bố cục.** Chưa đổi gì: chưa có số đo thật nào cho thấy cần sửa. Nếu số đo cho thấy cần sửa lề hay kích thước, đổi trong `packages/omr/lib/src/sheet_layout/` bằng một phiên bản mới (v2), không sửa v1 (phiếu đã in vẫn phải chấm được), rồi chạy lại test SheetLayout (US-03) và golden phiếu.
