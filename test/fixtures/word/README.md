# Bộ đề Word thật cho US-38-AC1

Chưa có file Word thật do giáo viên cung cấp trong workspace. Các file DOCX
do `test/support/docx_fixture.dart` tạo chỉ kiểm hồi quy; không dùng chúng để
kết luận đạt AC1 hoặc suy ra tỉ lệ nhận đúng trên đề thật. Kết quả mô phỏng
được đo riêng ở [mock/RESULTS.md](mock/RESULTS.md).

Ngày 2026-12-21, chủ dự án quyết định tự test AC1 sau và tiếp tục PR #57.
Phép đo đề thật được hoãn đến **trước phát hành** (`before_release`), theo
quyết định ghi tại [backlog](../../../docs/backlog.md). Đây là nợ kiểm chứng
phát hành trong check thiết bị thật; AC1 chưa đạt, story chưa hoàn tất DoD.
Merge phát triển vẫn cần các check phát triển, CI và review toàn bộ US-38.

Trước khi đánh dấu AC1 đạt, kiểm ít nhất 10 file `.docx` từ 10 giáo viên khác
nhau, trên máy thật. Giữ file và nội dung đề trên máy; không đẩy đề có dữ liệu
riêng tư lên GitHub, log hoặc dịch vụ phân tích.

Với mỗi file, ghi mã mẫu ẩn danh, nguồn giáo viên ẩn danh, số câu trong file,
số câu nhận đúng hoàn toàn **trước khi sửa**, số câu sai/tách thiếu và lý do.
Một câu chỉ tính nhận đúng khi nội dung, thứ tự và nội dung A–D, đáp án đúng,
ảnh của câu và ảnh của từng đáp án khớp bản gốc. “Hợp lệ” trên màn xem trước
không chứng minh câu đã được đọc đúng. Câu chứa Equation chưa hỗ trợ vẫn nằm
trong tổng số câu, không tự loại khỏi mẫu đo.

Tỉ lệ = tổng số câu nhận đúng không cần sửa / tổng số câu gốc. Yêu cầu ít nhất
90%, đồng thời phải đủ 10 nguồn giáo viên. Ghi kết quả thật vào ghi chú US-38
trong backlog và bằng chứng của task; hiện chưa có số đo.

Luồng nhập chạy hoàn toàn trên máy: chọn file → đọc OOXML trong isolate → xem
trước → sửa các đáp án chưa rõ → thêm câu. Ảnh raster nhúng đi qua kho ảnh
US-12; nhiều ảnh trong cùng một trường được ghép theo thứ tự thành một ảnh.
Ảnh thiếu/định dạng không đọc được và Equation/OLE được đánh dấu chưa hỗ trợ,
không được nhập như câu hợp lệ. File tối đa 32 MB, tổng dữ liệu giải nén tối đa
128 MB; không tải ảnh được liên kết tới địa chỉ ngoài.

Bảng dữ liệu trong câu/đáp án được giữ theo thứ tự ô, không suy ra đáp án từ
các cặp số và chữ A–D. Bảng đáp án cần đứng sau câu đã đủ bốn lựa chọn và có
tiêu đề mục “Bảng đáp án”/“Đáp án”, hoặc là bảng cuối đề có nhãn cột/hàng
“Câu” và “Đáp án”. Bảng thiếu ngữ cảnh được giữ làm nội dung; đáp án chưa rõ
vẫn cần giáo viên chọn lại. Nội dung trong content control (`w:sdtContent`)
được đọc theo thứ tự tài liệu, kể cả ảnh và cảnh báo Equation.

Vị trí cuối đề được xác định trên cùng luồng nội dung dùng để tách câu,
bao gồm cả câu trong ô bảng/bảng lồng nhau và content control ở hàng/ô.
Bảng dữ liệu đứng trước những câu này không được coi là bảng đáp án cuối đề.
