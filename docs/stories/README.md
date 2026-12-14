# User story

Mỗi story có mã `US-xx`, nằm trong tệp `US-xx.md`. Chỉ đọc story đang làm; thứ tự làm nằm ở `docs/backlog.md`.

Mỗi story có, một dòng thông tin (loại · ưu tiên · ước lượng · phụ thuộc), rồi đến mô tả, user journey và AC.

- **Loại:** Spike (thử nghiệm kỹ thuật, có thể bỏ code), Tech (hạ tầng, không có màn hình), Feature (tính năng người dùng thấy), Chore (việc vận hành, phát hành).
- **Ưu tiên:** Must (thiếu thì không ra MVP), Should (nên có trong MVP, có thể dời nếu trễ), Could (làm nếu còn thời gian).
- **Ước lượng:** số giờ làm thực tế khi có AI agent hỗ trợ code, gồm cả test. Sau mốc M1, so giờ thật với giờ ước lượng để điều chỉnh các mốc sau.
- **User journey:** từng bước *thao tác → kết quả mong đợi*. Với ticket Spike/Tech, journey là các bước dev hoặc tester làm để kiểm chứng.
- **Người dùng chính:** giáo viên THCS/THPT, dùng điện thoại Android tầm trung hoặc iPhone.

**Definition of Done (áp dụng cho mọi ticket)**

- [ ] Đạt hết AC, đã chạy trên 1 máy Android thật và 1 iPhone thật
- [ ] Có unit test cho phần logic (không bắt buộc với UI thuần)
- [ ] Không còn lỗi analyzer/lint; đã merge vào `main` qua PR
- [ ] Mọi chữ trên giao diện là tiếng Việt có dấu đầy đủ, lấy từ file chuỗi (l10n), không viết cứng trong code
- [ ] Màn hình mới có trạng thái rỗng, đang tải và lỗi
- [ ] Dữ liệu người dùng không bị mất khi tắt app giữa chừng
