# Trang store (giữ chỗ)

Nội dung nháp cho Google Play và App Store. Ảnh chụp, video và icon cuối cùng là nợ
phát hành (xem [README](README.md)); chữ dưới đây chủ dự án duyệt lại trước khi nhập.

## Tên và mô tả

- Tên app: **1001 bộ đề** (Play tối đa 30 ký tự, App Store tối đa 30 ký tự).
- Phụ đề App Store (tối đa 30 ký tự): `Trộn đề, in phiếu, chấm nhanh`
- Mô tả ngắn Google Play (tối đa 80 ký tự):
  `Soạn đề trắc nghiệm, trộn mã đề, in phiếu có QR và chấm bằng camera.`

Mô tả dài (Play tối đa 4.000 ký tự, App Store tối đa 4.000 ký tự):

```text
1001 bộ đề giúp thầy cô THCS, THPT làm trọn một bài kiểm tra trắc nghiệm ngay trên điện thoại:
soạn đề, trộn mã đề, in đề kèm phiếu trả lời và chấm phiếu bằng camera.

SOẠN ĐỀ NHANH
• Câu hỏi 4 đáp án, có ảnh minh hoạ
• Dán nhiều câu một lần từ văn bản có sẵn
• Kho câu hỏi theo tag (môn, lớp, chương, mức độ) để dùng lại

TRỘN MÃ ĐỀ
• Trộn thứ tự câu và đáp án thành nhiều mã đề
• Mỗi mã đề có bảng đáp án riêng, khoá lại sau khi trộn để không lệch đáp án

IN ĐỀ VÀ PHIẾU
• Xuất PDF đề cho từng mã kèm phiếu trả lời có mã QR
• In trực tiếp hoặc chia sẻ tệp PDF

CHẤM BẰNG CAMERA
• Đưa camera vào phiếu, app tự nhận mã đề và số báo danh
• Phiếu tô mờ, tô hai ô được đánh dấu "cần xem lại", không đoán
• Danh sách điểm, sửa tay, đổi đáp án đúng và chấm lại

DỮ LIỆU Ở TRÊN MÁY THẦY CÔ
• Không cần tài khoản, không cần mạng
• Không thu thập dữ liệu học sinh
• Sao lưu và khôi phục bằng một tệp

Góp ý: [GIỮ CHỖ: hộp thư góp ý]
```

- Danh mục: Google Play **Giáo dục**; App Store **Education** (phụ: Productivity).
- Từ khoá App Store (tối đa 100 ký tự):
  `trắc nghiệm,trộn đề,chấm thi,phiếu trả lời,giáo viên,kiểm tra,đề thi,OMR,mã đề`
- Xếp hạng nội dung: mọi lứa tuổi (bảng câu hỏi IARC: không bạo lực, không nội dung
  người dùng chia sẻ công khai, không mua hàng ở MVP).
- Chính sách quyền riêng tư: [GIỮ CHỖ: địa chỉ trang, xem `privacy-policy.md`].

## 5 ảnh chụp màn hình

Chụp trên máy ảo Pixel (1080×2400) và iPhone 6.7" (1290×2796), dữ liệu là bộ đề mẫu
(không dùng tên học sinh thật). Chú thích đặt phía trên ảnh, nền màu chính trong
`design/tokens.json`.

| # | Màn hình | Chú thích |
| --- | --- | --- |
| 1 | Danh sách câu hỏi của bộ đề (S05) | Soạn đề trắc nghiệm ngay trên điện thoại |
| 2 | Trộn đề (S08) và danh sách mã đề (S09) | Trộn thành nhiều mã đề chỉ trong vài giây |
| 3 | Xuất PDF (S12) | In đề và phiếu trả lời có mã QR |
| 4 | Camera tìm phiếu (C02) và kết quả tức thì (C03) | Chấm phiếu bằng camera, có điểm ngay |
| 5 | Danh sách kết quả (C04) | Dữ liệu ở trên máy, không cần tài khoản |

## Video demo 30 giây

| Giây | Cảnh |
| --- | --- |
| 0–5 | Mở bộ đề mẫu, lướt danh sách câu hỏi |
| 5–12 | Trộn 4 mã đề, mở bảng đáp án |
| 12–17 | Xuất PDF đề và phiếu |
| 17–28 | Chấm liên tiếp 10 phiếu đã in, thẻ điểm hiện sau mỗi phiếu |
| 28–30 | Danh sách kết quả, logo và tên app |

Quay trên máy thật (camera không quay được trên máy ảo); phiếu tô bởi người thật, không
có tên học sinh thật.
