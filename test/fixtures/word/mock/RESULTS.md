# Kết quả mô phỏng US-38

Đây là dữ liệu **tổng hợp**, không phải file nhận từ giáo viên. Có **0 nguồn
giáo viên thật**; AC1 chưa được kiểm chứng và vẫn chặn phát hành. Chủ dự án
hoãn đo đề thật đến trước phát hành ngày 2026-12-21, theo `../README.md`.
Không dùng kết quả dưới đây để suy ra độ chính xác trên đề thật hoặc đánh
dấu story hoàn tất.

## Corpus và cách đối chiếu

21 file đầu vào: 20 file mang đuôi `.docx` (gồm file cố ý lỗi) và một file
`.doc` cố ý sai loại. Trong đó 15 file hợp lệ có 52 câu gốc; 2 file an toàn có
11 câu; 4 file lỗi kiểm mã lỗi rõ ràng. Mọi nội dung đều do agent viết.

`expected.json` được khai báo độc lập với trình sinh DOCX: ghi số câu gốc,
nội dung, nội dung/thứ tự A–D, chỉ số đáp án đúng, ảnh theo từng trường và
cảnh báo mong đợi. Trình sinh không đọc expected và không gọi parser. 12 mẫu
đầu cố ý dùng lại 4 câu để so tác động của bố cục/dấu đáp án; chúng không đại
diện cho 12 giáo viên hay 12 nội dung đề độc lập. Các mẫu ảnh, xuống dòng và
bảng lựa chọn dùng thêm 4 câu khác, tổng cộng 8 nội dung hợp lệ khác nhau.

`tool/word_mock_eval.dart` chạy `parseDocx` thật trên byte của file đã lưu,
không sửa draft trước khi đo. Mỗi câu phải khớp toàn bộ các trường trên,
không có cảnh báo và hợp lệ. Ảnh được so từng byte và thứ tự trong từng
trường, không chỉ kiểm có đường dẫn. Sai số lượng câu làm cả file mất tử số,
để câu thừa/thiếu không bị che khuất. Tỉ lệ mô phỏng = số câu đúng hoàn toàn
trước sửa / 52 câu gốc thuộc các file hợp lệ.

Các file an toàn/lỗi được đối chiếu riêng, **không vào tử hoặc mẫu số** của
tỉ lệ trên. Cách loại này chỉ áp dụng phép đo mô phỏng; phép đo AC1 trên đề
thật vẫn phải tính mọi câu gốc, kể cả Equation, theo `../README.md`.

## Kết quả thực trên Linux, Dart/Flutter theo FVM 3.50.3

| File | Nội dung kiểm | Đúng trước sửa / câu gốc |
| --- | --- | --- |
| 01-underline.docx | Gạch chân | 4/4 |
| 02-red.docx | Chữ đỏ | 4/4 |
| 03-bold.docx | In đậm | 4/4 |
| 04-star.docx | Dấu `*` trước nhãn | 4/4 |
| 05-answer-line.docx | Dòng Đáp án; bỏ lời giải | 4/4 |
| 06-split-label.docx | Nhãn in đậm bị tách thành nhiều run | 4/4 |
| 07-content-mark.docx | Chỉ nội dung lựa chọn gạch chân | 4/4 |
| 08-inherited-style.docx | Style kế thừa; tắt in đậm ở đáp án sai | 4/4 |
| 09-inline.docx | A–D trên cùng dòng, phân cách tab | 4/4 |
| 10-key-vertical.docx | Bảng đáp án dọc | 4/4 |
| 11-key-horizontal.docx | Bảng đáp án ngang | 4/4 |
| 12-key-text.docx | Mục bảng đáp án dạng văn bản cuối đề | 4/4 |
| 13-images.docx | Số câu 7/9; ảnh câu/đáp án; chỉ có ảnh; nhiều ảnh khác thứ tự | 2/2 |
| 14-multiline.docx | Xuống dòng trong câu và A; nhãn thường; XML có `<`, `&` | 1/1 |
| 15-table-options.docx | Lựa chọn trong bảng 2×2; số câu 21 | 1/1 |
| **Tổng hợp lệ** | **15 file, 52 câu** | **52/52 = 100%** |

722 đối chiếu trường của CLI đều đạt (gồm cả các kiểm an toàn/lỗi):

- `16-safety.docx`: 10/10 câu trả đúng cảnh báo: nhiều đáp án đúng, mâu thuẫn,
  thiếu đáp án đúng, thiếu D, ảnh thiếu, ảnh ngoài, Equation, OLE, nhãn trùng,
  thừa E. Không câu nào hợp lệ. Ảnh/Equation/OLE vẫn bị chặn sau khi chọn lại
  đáp án. Ảnh ngoài dùng miền `.invalid`, không được tải.
- `18-bad-xml.docx`, `19-missing-body.docx`, `20-corrupt-zip.docx`: đúng
  `DocxFailure.damaged`; `21-wrong-type.doc`: đúng `DocxFailure.wrongType`.
- `17-unreadable-raster.docx` được kiểm ở test import service, vì giải mã ảnh
  xảy ra sau parser: đúng `unsupportedImage`, không nhập hợp lệ, vẫn bị chặn
  sau sửa đáp án. Không đưa câu này vào 722 đối chiếu parser hoặc tỉ lệ trên.

Test service chạy isolate parser, kho ảnh và bộ giải mã thật: 2 câu ở mẫu 13
giữ đúng 6 trường có ảnh, kích thước ghép 20×20/20×40, màu đỏ/xanh và thứ tự
trên/dưới (43 assertions). Mẫu 17 có 6 assertions an toàn. Sáu phép đổi oracle
có chủ ý (nội dung, A–D, đáp án đúng, số câu, thứ tự ảnh, số lượng câu) đều
làm phép đo thất bại; đây là kiểm độ nhạy của phép đo, không thay parser.

Không phát hiện lỗi parser thực cần sửa trong corpus này. Phạm vi mới chỉ
thêm fixtures, helper, test, script đo và tài liệu; không thêm thư viện.

## Chạy lại từ gốc repository

Áp dụng biến môi trường trong brief, đặc biệt PATH tới CMake của Android SDK.
Trình sinh dùng helper `test/support/docx_fixture.dart`, timestamp ZIP cố định
1980-01-01; expected và tài liệu không bị trình sinh ghi đè.

```bash
fvm dart run tool/generate_word_mock_corpus.dart
git diff --exit-code -- test/fixtures/word/mock
python3 scripts/agents/workflow.py run-check --id invariants --cmd 'fvm dart run tool/word_mock_eval.dart .agents/workflow-cache/us-38-4c66650e3a/mock-report.json && (cd packages/shuffler && fvm dart test --tags property --reporter=failures-only)' --dir .agents/workflow-cache/us-38-4c66650e3a
python3 scripts/agents/workflow.py run-check --id unit --cmd 'fvm flutter test test/domain/word_mock_corpus_test.dart --reporter=failures-only' --dir .agents/workflow-cache/us-38-4c66650e3a
```

JSON kết quả nằm trong workflow cache như lệnh trên; log check nằm trong
`.agents/evidence/logs/`. Test corpus cũng chạy trong suite `flutter test`.
Chưa kiểm các file bằng Word desktop hay trình chọn file hệ thống. Không có
bằng chứng mới trên Android/iPhone thật hoặc iOS. Cần ít nhất 10 đề thật từ
các giáo viên khác nhau và đo theo quy trình AC1 trước khi gỡ blocker.
