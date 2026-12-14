# Review và gỡ lỗi

## Review

Đọc AC của story, `docs/agents/rules.md`, diff từ base đến head và bằng chứng kiểm chứng. Thứ tự ưu tiên khi soát:

1. Chấm sai hoặc lỗi im lặng: bộ chấm đoán khi lẽ ra phải đánh dấu "cần xem lại"; ngưỡng tô cứng không theo Otsu; QR đọc sai mà vẫn chấm; tính điểm sai bước làm tròn.
2. Đề sai sau trộn: `answer_key` không trỏ về đáp án đúng gốc, câu giữ vị trí bị đổi chỗ, câu khoá thứ tự đáp án bị trộn, seed không cho kết quả lặp lại.
3. Lệch toạ độ: PDF và bộ chấm không cùng đọc từ `SheetLayout`, số đo viết cứng ở nơi khác.
4. Mất dữ liệu: migration Drift thiếu bước, tự lưu mất quá 1 giây, sao lưu/khôi phục, bộ đề đã khoá bị sửa ngoài US-28.
5. Dữ liệu học sinh (SBD, điểm, ảnh phiếu, nội dung câu hỏi) bị gửi ra ngoài máy, kể cả trong log báo lỗi.
6. Quyền gói Pro bị lọt hoặc chặn nhầm; màn hình tự kiểm gói thay vì qua lớp quyền.
7. Việc nặng chạy trên isolate UI (OpenCV, dựng PDF lớn) gây giật.
8. Hồi quy ở tính năng khác, rồi mới đến phong cách.

Mỗi phát hiện nêu: tệp và dòng, tình huống kích hoạt cụ thể, hành vi thực tế và mong đợi, ảnh hưởng tới giáo viên hoặc học sinh, cách kiểm lại. Phân biệt lỗi với sở thích. Không bịa phát hiện cho đủ số.

Một người viết trên một nhánh. Bàn giao review nêu SHA base và head, vùng thay đổi, lệnh đã chạy. Sau khi sửa, review lại các dòng đã đổi và chạy lại kiểm tra bị ảnh hưởng trên head cuối.

## Gỡ lỗi

1. Tái hiện bằng kịch bản nhỏ nhất; ghi thiết bị, hệ điều hành, phiên bản Flutter (`fvm flutter --version`), build, dữ liệu đầu vào (bộ đề, seed, ảnh phiếu).
2. Lần theo ranh giới. Trộn đề: dữ liệu bộ đề, seed, hoán vị câu, hoán vị đáp án, `answer_key`, PDF. Chấm: ảnh, marker, phép biến đổi phối cảnh, QR, lưới ô theo `SheetLayout`, ngưỡng, kết quả, điểm. So giá trị trung gian với một trường hợp đã biết.
3. Nêu một giả thuyết và quan sát nào sẽ bác bỏ nó. Thu quan sát đó trước khi sửa mã không liên quan. Lỗi runtime theo skill `dart-fix-runtime-errors`; lỗi bố cục theo `flutter-fix-layout-issues`; xung đột package theo `dart-resolve-package-conflicts`.
4. Sửa ở tầng sở hữu lỗi. Lỗi trộn: thêm test tái hiện (seed cố định) trước, rồi sửa. Lỗi chấm: thêm ảnh tái hiện vào `test/fixtures/omr/` kèm kết quả mong đợi trước, rồi sửa.
5. Báo nguyên nhân gốc, cách sửa, kiểm chứng và giới hạn còn lại. Không ghi một kiểm tra bị bỏ qua là đã đạt.

Một bản sửa sẵn sàng khi bằng chứng cho thấy hành vi đúng và các kiểm tra bắt buộc đạt. Câu "mã trông đúng" không phải kiểm chứng.
