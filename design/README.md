# Thiết kế

Mockup của app di động "1001 bộ đề", xuất từ canvas Claude Design [1001 bộ đề – UI mockup](https://claude.ai/artifact/RiBSLpKcg13fM2Z2uNouff). Phong cách: nền trắng, xanh dương cho thao tác, vàng cho hành động đặc trưng (trộn đề, mở camera, nâng cấp) và điểm số; chữ lớn, nút cao từ 48 px để giáo viên mọi lứa tuổi dùng dễ.

## Tệp

- `mockups/XX-ten.html`: HTML tĩnh, mở trực tiếp bằng trình duyệt. Màn hình khổ 390 × 844; bảng component (`DS-*`) rộng 1200. Không có logic; liên kết chỉ để minh hoạ.
- `screenshots/XX-ten.png`: ảnh của từng mockup ở độ phân giải gấp đôi.
- `tokens.json`: màu, chữ, bo góc, khoảng cách, màu nhóm tag.
- `canvas-source/`: tệp gốc `.dc.html` và `canvas.json` của canvas Claude Design, để dựng lại hoặc sửa canvas. Không dùng khi code app.

Ảnh chụp dùng font thay thế vì máy dựng ảnh không tải được Be Vietnam Pro. Bố cục đúng, nét chữ khác đôi chút. Mở tệp HTML khi có mạng để thấy đúng font.

**Dùng cho agent:** mã HTML là nguồn chính cho bố cục, chuỗi và giá trị style; chỉ đọc tệp của đúng màn đang làm. Ảnh PNG chỉ mở khi bố cục trong HTML khó hình dung, vì mỗi lần xem tốn nhiều token.

## Component và hệ thống thiết kế

| Mã | Nội dung | Tệp | Story |
| --- | --- | --- | --- |
| DS-01 | Hệ thống thiết kế: màu, chữ, khoảng cách, icon | [DS-01-he-thong-thiet-ke.html](mockups/DS-01-he-thong-thiet-ke.html) | [US-07](../docs/stories/US-07.md) |
| DS-02 | Nút bấm | [DS-02-nut-bam.html](mockups/DS-02-nut-bam.html) | [US-07](../docs/stories/US-07.md) |
| DS-03 | Form và ô nhập | [DS-03-form-o-nhap.html](mockups/DS-03-form-o-nhap.html) | [US-07](../docs/stories/US-07.md), [US-11](../docs/stories/US-11.md) |
| DS-04 | Trạng thái và phản hồi | [DS-04-trang-thai-phan-hoi.html](mockups/DS-04-trang-thai-phan-hoi.html) | [US-07](../docs/stories/US-07.md) |
| DS-05 | Điều hướng | [DS-05-dieu-huong.html](mockups/DS-05-dieu-huong.html) | [US-07](../docs/stories/US-07.md), [US-48](../docs/stories/US-48.md) |
| DS-06 | Dialog xác nhận | [DS-06-dialog.html](mockups/DS-06-dialog.html) | [US-07](../docs/stories/US-07.md), [US-09](../docs/stories/US-09.md), [US-10](../docs/stories/US-10.md), [US-17](../docs/stories/US-17.md), [US-23](../docs/stories/US-23.md), [US-25](../docs/stories/US-25.md), [US-28](../docs/stories/US-28.md), [US-32](../docs/stories/US-32.md) |
| DS-07 | Bảng trượt và menu | [DS-07-bang-truot-menu.html](mockups/DS-07-bang-truot-menu.html) | [US-07](../docs/stories/US-07.md), [US-09](../docs/stories/US-09.md), [US-12](../docs/stories/US-12.md), [US-13](../docs/stories/US-13.md), [US-26](../docs/stories/US-26.md), [US-29](../docs/stories/US-29.md), [US-50](../docs/stories/US-50.md), [US-52](../docs/stories/US-52.md) |
| DS-08 | Component kho câu hỏi và tag | [DS-08-kho-cau-hoi-tag.html](mockups/DS-08-kho-cau-hoi-tag.html) | [US-46](../docs/stories/US-46.md), [US-47](../docs/stories/US-47.md), [US-48](../docs/stories/US-48.md), [US-50](../docs/stories/US-50.md), [US-51](../docs/stories/US-51.md) |

## Màn hình

Mã màn: `S` soạn và trộn đề, `C` chấm bài, `O` giới thiệu, `T` cài đặt và Pro, `K` kho câu hỏi và tag.

| Mã | Màn hình | Tệp | Story |
| --- | --- | --- | --- |
| S01 | Bộ đề – trống | [S01-bo-de-trong.html](mockups/S01-bo-de-trong.html) | [US-09](../docs/stories/US-09.md), [US-33](../docs/stories/US-33.md) |
| S02 | Danh sách bộ đề | [S02-danh-sach-bo-de.html](mockups/S02-danh-sach-bo-de.html) | [US-09](../docs/stories/US-09.md) |
| S03 | Tạo bộ đề | [S03-tao-bo-de.html](mockups/S03-tao-bo-de.html) | [US-10](../docs/stories/US-10.md), [US-52](../docs/stories/US-52.md) |
| S04 | Soạn câu hỏi | [S04-soan-cau-hoi.html](mockups/S04-soan-cau-hoi.html) | [US-11](../docs/stories/US-11.md), [US-12](../docs/stories/US-12.md), [US-14](../docs/stories/US-14.md) |
| S05 | Danh sách câu hỏi | [S05-danh-sach-cau-hoi.html](mockups/S05-danh-sach-cau-hoi.html) | [US-13](../docs/stories/US-13.md), [US-14](../docs/stories/US-14.md) |
| S06 | Dán nhiều câu | [S06-dan-nhieu-cau.html](mockups/S06-dan-nhieu-cau.html) | [US-15](../docs/stories/US-15.md) |
| S07 | Xem trước khi thêm | [S07-xem-truoc-khi-them.html](mockups/S07-xem-truoc-khi-them.html) | [US-15](../docs/stories/US-15.md) |
| S08 | Trộn đề | [S08-tron-de.html](mockups/S08-tron-de.html) | [US-17](../docs/stories/US-17.md) |
| S09 | Danh sách mã đề | [S09-danh-sach-ma-de.html](mockups/S09-danh-sach-ma-de.html) | [US-18](../docs/stories/US-18.md) |
| S10 | Xem trước mã đề | [S10-xem-truoc-ma-de.html](mockups/S10-xem-truoc-ma-de.html) | [US-18](../docs/stories/US-18.md) |
| S11 | Bảng đáp án | [S11-bang-dap-an.html](mockups/S11-bang-dap-an.html) | [US-18](../docs/stories/US-18.md) |
| S12 | Xuất PDF | [S12-xuat-pdf.html](mockups/S12-xuat-pdf.html) | [US-21](../docs/stories/US-21.md) |
| S13 | Xuất xong | [S13-xuat-xong.html](mockups/S13-xuat-xong.html) | [US-21](../docs/stories/US-21.md) |
| C01 | Chọn bộ đề để chấm | [C01-chon-bo-de-de-cham.html](mockups/C01-chon-bo-de-de-cham.html) | [US-23](../docs/stories/US-23.md), [US-30](../docs/stories/US-30.md) |
| C02 | Camera tìm phiếu | [C02-camera-tim-phieu.html](mockups/C02-camera-tim-phieu.html) | [US-23](../docs/stories/US-23.md), [US-30](../docs/stories/US-30.md) |
| C03 | Kết quả tức thì | [C03-ket-qua-tuc-thi.html](mockups/C03-ket-qua-tuc-thi.html) | [US-25](../docs/stories/US-25.md) |
| C04 | Danh sách kết quả | [C04-danh-sach-ket-qua.html](mockups/C04-danh-sach-ket-qua.html) | [US-26](../docs/stories/US-26.md), [US-29](../docs/stories/US-29.md) |
| C05 | Xem lại và sửa tay | [C05-xem-lai-sua-tay.html](mockups/C05-xem-lai-sua-tay.html) | [US-27](../docs/stories/US-27.md) |
| O01 | Giới thiệu | [O01-gioi-thieu.html](mockups/O01-gioi-thieu.html) | [US-33](../docs/stories/US-33.md) |
| T01 | Cài đặt | [T01-cai-dat.html](mockups/T01-cai-dat.html) | [US-34](../docs/stories/US-34.md), [US-46](../docs/stories/US-46.md) |
| T02 | Thông tin in trên đề | [T02-thong-tin-in-tren-de.html](mockups/T02-thong-tin-in-tren-de.html) | [US-19](../docs/stories/US-19.md) |
| T03 | Sao lưu và khôi phục | [T03-sao-luu-khoi-phuc.html](mockups/T03-sao-luu-khoi-phuc.html) | [US-32](../docs/stories/US-32.md) |
| T04 | Nâng cấp Pro | [T04-nang-cap-pro.html](mockups/T04-nang-cap-pro.html) | [US-43](../docs/stories/US-43.md) |
| K01 | Kho câu hỏi | [K01-kho-cau-hoi.html](mockups/K01-kho-cau-hoi.html) | [US-48](../docs/stories/US-48.md) |
| K02 | Lọc, sắp xếp, nhóm | [K02-loc-sap-xep-nhom.html](mockups/K02-loc-sap-xep-nhom.html) | [US-48](../docs/stories/US-48.md) |
| K03 | Soạn câu hỏi trong kho | [K03-soan-cau-hoi-kho.html](mockups/K03-soan-cau-hoi-kho.html) | [US-49](../docs/stories/US-49.md) |
| K04 | Bộ chọn tag | [K04-bo-chon-tag.html](mockups/K04-bo-chon-tag.html) | [US-47](../docs/stories/US-47.md) |
| K05 | Thêm câu từ kho vào đề | [K05-them-cau-tu-kho.html](mockups/K05-them-cau-tu-kho.html) | [US-50](../docs/stories/US-50.md) |
| K06 | Lưu câu từ đề vào kho | [K06-luu-cau-vao-kho.html](mockups/K06-luu-cau-vao-kho.html) | [US-51](../docs/stories/US-51.md) |
| K07 | Nhóm tag và tag | [K07-nhom-tag-va-tag.html](mockups/K07-nhom-tag-va-tag.html) | [US-46](../docs/stories/US-46.md) |
| K08 | Sửa nhóm tag | [K08-sua-nhom-tag.html](mockups/K08-sua-nhom-tag.html) | [US-46](../docs/stories/US-46.md) |
| K09 | Bộ đề nhóm theo tag | [K09-bo-de-nhom-theo-tag.html](mockups/K09-bo-de-nhom-theo-tag.html) | [US-52](../docs/stories/US-52.md) |

## Mẫu bố cục

- **Màn gốc của tab** (S01, S02, K01, K09, C01, T01): tiêu đề lớn, không có nút quay lại, thanh điều hướng 4 tab ở dưới (Bộ đề, Kho câu hỏi, Chấm bài, Cài đặt).
- **Màn trong bộ đề** (S05, S09, S11, C04): thanh tiêu đề có nút quay lại và phụ đề, ba tab Câu hỏi / Mã đề / Kết quả. Không có thanh điều hướng dưới.
- **Màn form** (S03, S04, K03, T02, K08): nhãn nằm trên ô, nút chính trong thanh dính đáy màn hình.
- **Bảng trượt** (S08, S12, K02, K04, K06): kéo từ dưới lên, nền phía sau tối 45%.
- **Camera** (C02, C03): nền tối toàn màn, khung ngắm theo tỷ lệ A4, 4 góc chuyển xanh khi thấy marker.

## Từ mockup sang app thật

Mockup quyết định bố cục, thứ bậc nội dung, màu và chữ. Khi dựng bằng Flutter, thanh điều hướng, tab, công tắc, bảng trượt và hộp thoại dùng widget Material 3 có sẵn và chỉnh theo `tokens.json`, không vẽ lại từng pixel. Thanh trạng thái hệ thống không có trong mockup.

## Quy tắc

- Mỗi màn hình chỉ một nút màu đầy (xanh hoặc vàng). Chữ trên nền vàng dùng màu chữ chính, không dùng trắng.
- Đúng / sai / cần xem lại phân biệt bằng cả biểu tượng (✓ ✗ ⚠), chữ và màu.
- Vùng chạm tối thiểu 44 px; chữ trong ô nhập 16 px để điện thoại không tự phóng to.
- Màu tag theo nhóm tag; mọi tag trong một nhóm dùng chung màu (`tokens.json` › `tagColor`).

## Lưu ý về nội dung mockup

- Câu hỏi, tên bài kiểm tra, SBD, điểm là ví dụ.
- Chỗ ghi trong ngoặc vuông như `[GIÁ BÁN]`, `[TÊN TRƯỜNG]`, `[TỈNH]` là nơi điền dữ liệu thật.
