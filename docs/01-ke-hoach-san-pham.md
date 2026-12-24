# Kế hoạch sản phẩm

Phân tích ý tưởng và kế hoạch kỹ thuật ban đầu. Phạm vi và thứ tự làm mới nhất nằm ở `docs/backlog.md` và `docs/02-ke-hoach-phat-hanh.md`; khi khác nhau, backlog là nguồn đúng (ví dụ nhóm Kho câu hỏi & tag được thêm sau bản kế hoạch này).

## Tóm tắt và đánh giá

Ý tưởng khả thi với 1 dev, nhưng phần khó nhất là chấm bằng camera (OMR), không phải phần soạn đề hay trộn đề. Kế hoạch dưới đây vì vậy dồn rủi ro kỹ thuật lên làm trước: dựng phiếu trả lời và bộ nhận dạng ảnh ngay tuần đầu, rồi mới làm giao diện soạn đề.

Luồng sản phẩm gồm 4 khối: (1) soạn bộ đề gốc, (2) trộn ra N mã đề, (3) xuất PDF đề + phiếu trả lời, (4) chụp phiếu và chấm điểm theo đáp án của đúng mã đề.

**Điểm mạnh**

- Bài toán rõ, người dùng rõ (giáo viên THCS/THPT), nhu cầu lặp lại mỗi tuần.
- Toàn bộ có thể chạy offline trên máy: không cần server, chi phí vận hành gần 0, hợp với mô hình bán app một lần.
- Khối trộn đề và xuất PDF đơn giản, làm nhanh được.

**Điểm cần chỉnh so với ý tưởng ban đầu**

- **Barcode → QR code.** QR nhỏ hơn, có sửa lỗi khi in mờ, đọc được cả khi nghiêng, và chứa được nhiều dữ liệu (mã bộ đề + mã đề + số câu). Barcode 1D dễ lỗi với ảnh chụp điện thoại.
- **Phiếu trả lời nên tách khỏi đề.** In đề (nhiều trang) và phiếu (1 trang riêng, cố định bố cục) giúp chụp dễ, chấm chính xác, và thí sinh không cần nộp lại đề. Mỗi mã đề vẫn có phiếu riêng mang QR của mã đề đó.
- **Thêm vùng SBD / mã học sinh tô bằng ô.** Không có thì chấm xong không biết bài của ai. Đây là thông tin bắt buộc trên mọi phiếu trắc nghiệm hiện có.
- **Nên cho mã đề tô tay làm dự phòng.** Nếu QR bị bẩn hoặc gạch xóa, app vẫn đọc được mã đề từ các ô tô.
- **Câu "không trộn đáp án".** Đáp án kiểu "Cả A và B đều đúng" hay "Tất cả các đáp án trên" sẽ sai nghĩa khi bị đảo vị trí; cần cờ khóa vị trí đáp án cho từng câu.

## Thị trường và đối thủ

Thị trường đã có nhiều app chấm trắc nghiệm bằng camera, nên "chấm bằng điện thoại" không còn là điểm khác biệt. Cơ hội nằm ở việc gom trọn quy trình soạn → trộn → in → chấm trong một app offline, rẻ, dễ dùng.

| App | Làm được gì | Ghi chú |
| --- | --- | --- |
| [Azota](https://apps.apple.com/ai/app/azota-teacher/id1658231068) | Nền tảng giao bài, tạo đề online, rút đề từ ma trận, chấm tự động | Rất phổ biến, cần tài khoản và mạng |
| [TNMaker](https://fptshop.com.vn/tin-tuc/danh-gia/tnmaker-188572) | Quét và chấm phiếu trắc nghiệm bằng điện thoại, Android + iOS | Có bản Pro |
| [789.vn](https://apps.apple.com/us/app/id1434014162) | Chấm 1–3 giây/bài, phiếu 10–50 câu, sổ điểm, xuất Excel, ngân hàng đề | Gần ý tưởng của bạn nhất |
| [Chấm thi Tốt nghiệp 2025](https://apps.apple.com/us/app/id6478249972) | Chấm phiếu theo mẫu của Bộ, đủ 3 phần (ABCD, Đúng/Sai, trả lời số) | Bám định dạng thi mới |
| [Quizgrade](https://apps.apple.com/us/app/id1645071823) | Chấm trắc nghiệm, Premium trả một lần | Mô hình giá giống hướng bạn muốn |
| [OLM Marker](https://apps.apple.com/vn/app/id1636633231) | Chấm trắc nghiệm, phiếu hỗn hợp trắc nghiệm + tự luận | Đánh giá 2.6/5 |
| [ZipGrade](https://apps.apple.com/vn/app/zipgrade/id635077270?l=vi) | App quốc tế lâu năm | Giao diện tiếng Anh |

**Điểm khác biệt nên theo đuổi**

- Trộn đề + in phiếu + chấm trong một app, không cần máy tính hay Word.
- Offline hoàn toàn, không bắt tạo tài khoản: giáo viên vùng sóng yếu vẫn dùng được.
- Phiếu tự sinh đúng số câu của đề (không ép mẫu 10/20/40 câu).
- Chấm cả lớp liên tục bằng camera (đưa phiếu qua là chấm, không phải bấm chụp từng tờ).
- Lộ trình hỗ trợ định dạng thi mới của Bộ GD&ĐT (xem phần quyết định sản phẩm).

## Quyết định sản phẩm cần chốt trước khi code

Năm quyết định dưới đây ảnh hưởng đến mô hình dữ liệu và bố cục phiếu, nên chốt trước để không phải làm lại.

| # | Câu hỏi | Đề xuất |
| --- | --- | --- |
| 1 | Chỉ hỗ trợ câu 4 đáp án, hay cả định dạng thi mới? | MVP chỉ ABCD; thiết kế dữ liệu theo "loại câu hỏi" để phase 3 thêm Đúng/Sai và trả lời ngắn |
| 2 | Câu hỏi có công thức, hình ảnh không? | MVP: chữ + 1 ảnh/câu; công thức Toán/Lý (LaTeX) để phase 2 |
| 3 | Giáo viên nhập câu hỏi bằng gì? | MVP gõ trên app; phase 2 nhập từ file Word/văn bản theo cú pháp quy ước |
| 4 | Cách tính điểm? | Điểm/câu = điểm tối đa ÷ số câu; cho chọn làm tròn 0,25 / 0,1 / không làm tròn |
| 5 | Đánh số mã đề thế nào? | Theo thói quen trường VN: 3 chữ số (101, 102…); tối đa 24 mã/bộ đề ở MVP |

Về quyết định 1: từ năm 2025, đề thi tốt nghiệp THPT các môn trắc nghiệm có tới ba dạng câu hỏi là nhiều lựa chọn, Đúng/Sai và trả lời ngắn ([Tuyển Sinh Số](https://tuyensinhso.vn/?p=339748)). Ví dụ môn Toán gồm 12 câu chọn đáp án, 4 câu Đúng/Sai, 6 câu trả lời ngắn ([Hocmai](https://huongnghiep.hocmai.vn/?p=23161)). Trường THPT sẽ dần ra đề kiểm tra theo khung này, nên đây là tính năng quyết định bán được cho giáo viên cấp 3 hay không. Giáo viên THCS và các bài kiểm tra 15 phút vẫn dùng ABCD thuần, đủ để ra mắt MVP.

Về quyết định 3: giáo viên thường đã có sẵn câu hỏi trong Word. Gõ 40 câu × 5 ô nhập trên điện thoại rất mệt, nên tính năng nhập file là ưu tiên số 1 của phase 2.

## Phạm vi MVP và các phase

MVP chỉ cần làm trọn một vòng: soạn đề ABCD → trộn N mã → in PDF → chấm bằng camera → xem và xuất điểm. Mọi thứ khác để phase sau.

| Phase | Tính năng | Mục tiêu |
| --- | --- | --- |
| MVP | Tạo bộ đề (tên, môn, lớp, thời gian, số câu, điểm tối đa); nhập câu hỏi + 4 đáp án + chọn đáp án đúng; ảnh minh họa; cờ "khóa vị trí đáp án"; trộn N mã đề; xuất PDF đề + phiếu trả lời có QR; chấm bằng camera; xem lại và sửa tay từng bài; danh sách điểm theo mã đề; xuất Excel/CSV | Giáo viên dùng thật cho 1 bài kiểm tra |
| Phase 2 | Nhập câu hỏi từ Word/văn bản; công thức LaTeX; nhóm câu (đoạn văn đọc hiểu dùng chung, chỉ trộn trong nhóm); lớp học + danh sách học sinh theo SBD; thống kê câu sai nhiều; in phiếu trống hàng loạt | Đủ tốt để thu tiền |
| Phase 3 | Câu Đúng/Sai (4 ý) và trả lời ngắn theo định dạng Bộ GD&ĐT; ngân hàng câu hỏi + rút đề theo ma trận mức độ; sao lưu/đồng bộ đám mây; chia sẻ bộ đề giữa giáo viên | Cạnh tranh với app lớn |

Ngoài phạm vi: thi online cho học sinh, chấm tự luận, quản lý trường học.

## Kiến trúc tổng thể

App có hai luồng chạy hoàn toàn trên máy: soạn và in đề ở trên, chấm bằng camera ở dưới. Hai luồng gặp nhau ở CSDL (đáp án từng mã đề) và ở SheetLayout, đặc tả toạ độ phiếu mà cả bộ vẽ PDF lẫn bộ chấm cùng đọc.

![Kiến trúc: luồng soạn/in và luồng chấm dùng chung SheetLayout](images/kien-truc.png)

Nếu SheetLayout chỉ có một nguồn duy nhất, mọi thay đổi bố cục phiếu tự động đúng ở cả hai đầu; đây là quyết định kiến trúc quan trọng nhất của app.

## Tech stack đề xuất

Flutter là lựa chọn hợp nhất: một codebase cho Android + iOS, có thư viện vẽ PDF thuần Dart, và có binding OpenCV đang được duy trì. Toàn bộ xử lý chạy trên máy, không cần backend ở MVP.

| Lớp | Thư viện | Ghi chú |
| --- | --- | --- |
| UI + state | Flutter, Riverpod, go\_router |  |
| Lưu trữ | Drift (SQLite) | Quan hệ rõ: bộ đề → câu hỏi → mã đề → bài làm; có migration |
| Ảnh câu hỏi | image\_picker, lưu file trong thư mục app | Chỉ lưu đường dẫn trong DB |
| Xuất PDF | pdf + printing | Bắt buộc nhúng font TTF có dấu tiếng Việt (Be Vietnam Pro, Noto Sans), font mặc định sẽ lỗi dấu |
| QR | pdf (vẽ QR có sẵn) khi in; QRCodeDetector của OpenCV khi chấm | Dùng chung OpenCV, không cần thêm ML Kit |
| Camera | camera (stream khung hình) | Chế độ chấm liên tục cần stream, không chỉ chụp |
| Xử lý ảnh | [opencv\_dart](https://pub.dev/packages/opencv_dart) 2.x (hoặc opencv\_core nếu không cần videoio) | Chạy trong isolate riêng để không giật UI |
| Xuất điểm | excel hoặc CSV + share\_plus |  |
| Mua trong app | in\_app\_purchase | Phase 2 |

[opencv\_dart](https://pub.dev/documentation/opencv_dart/2.2.2/) ghi chú rằng từ Flutter 3.38 trở lên phải dùng dòng v2.x; hãy chốt phiên bản Flutter và thử build thư viện này trên cả Android lẫn iPhone ngay tuần đầu, vì đây là phụ thuộc native dễ vướng nhất.

Nếu bạn muốn dùng lại stack của app khác (ví dụ React Native), phần tương đương là react-native-vision-camera + frame processor gọi OpenCV native; làm được nhưng phải viết cầu nối native nhiều hơn.

## Mô hình dữ liệu

Mỗi mã đề lưu sẵn thứ tự câu, hoán vị đáp án và đáp án đúng đã tính xong, nên khi chấm chỉ cần tra mã đề rồi so mảng. Không tính lại từ seed lúc chấm.

| Bảng | Trường chính | Ghi chú |
| --- | --- | --- |
| exam\_set (bộ đề) | id (UUID), short\_id (6 ký tự), title, subject, grade, duration\_min, max\_score, rounding\_step, status (draft / locked), created\_at, kind (mcq4 / threeParts), part\_points (JSON), part\_counts (JSON) | short\_id dùng trong QR; part\_points là điểm mỗi câu và part\_counts là số câu của phần I, II, III; với threeParts, max\_score và question\_count luôn được tính từ hai cột này |
| question | id, exam\_set\_id, position, type (mcq4, true\_false, short\_answer), content, image\_path, lock\_option\_order, group\_id, short\_answers, unfinished\_answers (JSON) | short\_answers: các cách viết đáp số được chấp nhận của câu trả lời ngắn; unfinished\_answers: đáp số gõ dở hoặc sai cách viết, không bao giờ dùng để chấm |
| option | id, question\_id, original\_index (0–3), content, image\_path, is\_correct, undecided | mcq4: đúng 1 đáp án đúng/câu; true\_false: đúng 4 ý, is\_correct nghĩa là Đúng, undecided là chưa chọn Đúng/Sai |
| variant (mã đề) | id, exam\_set\_id, code (101…), seed, question\_order (JSON), option\_orders (JSON), answer\_key (JSON, ví dụ \[2,1,1,0,3\]), content\_hash, true\_false (JSON), short\_answer (JSON) | answer\_key là đáp án của đề đã trộn; đề 3 phần: các cột cũ là phần I, hai cột cuối là thứ tự và đáp án phần II, III |
| submission (bài làm) | id, variant\_id, student\_code, raw\_marks (JSON), score, correct\_count, status (auto / needs\_review / edited), image\_path, scanned\_at, part\_marks, machine\_part\_answers, manual\_part\_answers (JSON) | raw\_marks lưu mức đậm từng ô để xem lại; các cột part là phần II và III |
| class, student | id, name; student\_code, full\_name, class\_id | Phase 2 |

**Quy tắc quan trọng: khóa bộ đề sau khi trộn.** Khi đã sinh mã đề và in, mọi sửa đổi câu hỏi/đáp án sẽ làm sai đáp án của phiếu đã phát. App chuyển bộ đề sang `locked`, so content\_hash khi mở lại, và chỉ cho sửa bằng cách "nhân bản thành bộ đề mới". Ngoại lệ duy nhất: sửa đáp án đúng khi giáo viên phát hiện nhập nhầm, kèm tính năng chấm lại toàn bộ bài đã quét.

**Nội dung QR** (ngắn để QR nhỏ, dễ đọc):

```
1001|v1|<short_id>|<mã đề>|<số câu>|<checksum>
1001|v2|<short_id>|<mã đề>|<phần I>|<phần II>|<phần III>|<checksum>
```

`v1` là phiếu "4 đáp án", `v2` là phiếu 3 phần (tối đa 40/8/6 câu). Hai phiên bản đặt marker và QR cùng chỗ nhưng dùng ID marker khác nhau (v1: 0–3, v2: 4–7), nên bộ chấm biết phiên bản phiếu cả khi QR hỏng.

Phiên bản `v1` giúp đổi bố cục phiếu sau này mà phiếu cũ vẫn chấm được. Checksum chặn QR của bộ đề khác hoặc đọc sai.

## Thuật toán trộn đề

Trộn ngẫu nhiên thuần túy là chưa đủ: hai mã đề vẫn có thể trùng nhiều đáp án ở cùng vị trí, và một đề có thể có quá nhiều đáp án A. Thuật toán dưới đây điều khiển trực tiếp chuỗi đáp án đúng, rồi kiểm tra độ khác nhau giữa các mã.

1. Sinh seed cho mã đề và tạo PRNG từ seed (lưu seed để tái tạo và debug).
2. Trộn thứ tự câu bằng Fisher–Yates. Câu có cờ "giữ vị trí" đứng yên; nhóm câu (phase 2) được trộn như một khối.
3. Tạo chuỗi chữ cái đích cân bằng: mỗi chữ A/B/C/D xuất hiện khoảng n/4 lần, trộn ngẫu nhiên, không để quá 3 chữ giống nhau liên tiếp. Câu khóa vị trí đáp án giữ chữ của nó và được trừ ra trước.
4. Với mỗi câu: đặt đáp án đúng vào vị trí đích, 3 đáp án sai trộn ngẫu nhiên vào 3 chỗ còn lại. Ghi option\_orders và answer\_key.
5. So với các mã đã sinh: tính tỷ lệ vị trí có cùng câu hỏi hoặc cùng chữ đáp án. Nếu vượt ngưỡng (đề xuất: trùng chữ đáp án > 35%, tiệm cận mức ngẫu nhiên 25%) thì sinh lại, tối đa 50 lần rồi chấp nhận bản tốt nhất.
6. Báo cho giáo viên khi đề quá ngắn (ví dụ 5 câu, 20 mã) khiến các mã buộc phải giống nhau nhiều.

```dart
Variant buildVariant(ExamSet s, int code, int seed) {
  final rng = Random(seed);
  final order = shuffleKeepingLocked(s.questions, rng);
  final targets = balancedLetters(order, rng); // 0..3 cho từng câu
  final optionOrders = <String, List<int>>{};
  final key = <int>[];
  for (var i = 0; i < order.length; i++) {
    final q = order[i];
    final perm = q.lockOptionOrder
        ? [0, 1, 2, 3]
        : placeCorrectAt(q.correctIndex, targets[i], rng);
    optionOrders[q.id] = perm;              // perm[vị trí mới] = index gốc
    key.add(perm.indexOf(q.correctIndex));  // 0=A, 1=B, 2=C, 3=D
  }
  return Variant(code, seed, order.map((q) => q.id).toList(), optionOrders, key);
}
```

Viết unit test cho phần này ngay từ đầu: mỗi mã đề phải chứa đủ mọi câu đúng một lần, answer\_key phải trỏ về đúng nội dung đáp án đúng gốc, và cùng seed phải ra cùng kết quả.

## Phiếu trả lời và xuất PDF

Phiếu trả lời là một trang A4 riêng, vẽ từ **một đặc tả bố cục duy nhất** (toạ độ tính bằng mm). Cả bộ vẽ PDF lẫn bộ chấm đều đọc cùng đặc tả đó, nên không bao giờ lệch nhau.

```dart
SheetLayout layoutFor({required int questionCount, int version = 1});
// trả về: vị trí 4 marker góc, khung QR, lưới SBD, lưới mã đề,
// và tâm + bán kính từng ô tròn (câu i, đáp án j)
```

**Các vùng trên phiếu**

- **4 marker định vị ở 4 góc vùng chấm.** Nên dùng marker ArUco (mỗi góc một ID): OpenCV nhận ra chúng rất ổn định và biết luôn góc nào, nên phiếu bị xoay ngược vẫn chấm đúng. Cạnh khoảng 10 mm.
- **QR** góc trên phải, khoảng 22 mm, có mức sửa lỗi M hoặc Q. Ghi mã đề bằng chữ lớn ngay cạnh để giám thị nhìn.
- **Lưới SBD:** 6 cột × 10 hàng (chữ số 0–9), ô ghi số tay phía trên.
- **Lưới mã đề dự phòng:** 3 cột × 10 hàng, dùng khi QR hỏng.
- **Lưới trả lời:** 4 cột A B C D × số câu, chia thành các khối 10 câu xếp cạnh nhau (giống phiếu thi của Bộ) để đề 40–60 câu vẫn vừa một trang. Ô tròn đường kính \~5 mm, cách nhau \~7 mm, viền mảnh, chữ cái bên trong màu xám nhạt để không bị tính là đã tô.
- **Dòng hướng dẫn:** tô kín bằng bút chì 2B hoặc bút bi đen, không gạch chéo, không làm bẩn vùng marker.

MVP giới hạn 60 câu/phiếu; về sau có thể lên 120 bằng cách thu nhỏ ô và thêm khối.

**File PDF xuất ra**

1. Mỗi mã đề một file: các trang đề (tiêu đề trường, môn, thời gian, mã đề; câu hỏi; chân trang "Mã đề 101 – Trang 1/3"; chữ HẾT) + 1 trang phiếu trả lời của mã đó.
2. Đáp án 4 lựa chọn tự xếp 1, 2 hoặc 4 cột theo độ dài, như cách giáo viên vẫn trình bày trong Word.
3. Một file "đáp án tổng hợp" cho giáo viên: bảng câu × mã đề.
4. Tùy chọn "gộp để in": một file duy nhất, mỗi mã đề lặp theo số bản in, và có thể in riêng phiếu với số lượng lớn.

Kiểm tra in thật sớm: máy in trường hay bật "fit to page" làm co trang 3–5%. Nhờ marker nên bộ chấm vẫn đúng, nhưng cần thử với máy in và máy photocopy thật.

## Chấm bài bằng camera (OMR)

Mục tiêu: đọc đúng ≥ 99,5% số ô và dưới 1,5 giây mỗi phiếu. Nguyên tắc: khi không chắc thì đánh dấu "cần xem lại", không bao giờ đoán. Một điểm sai mà giáo viên không biết sẽ giết uy tín app nhanh hơn mọi lỗi khác.

1. **Nhận khung hình:** stream camera, lấy 5–10 khung/giây, thu nhỏ và gửi sang isolate xử lý.
2. **Tìm 4 marker ArUco.** Thiếu marker thì hiện khung hướng dẫn "đưa phiếu vào khung". Kiểm tra chất lượng: độ nét (phương sai Laplacian), chói sáng, phiếu quá xa.
3. **Chờ ổn định:** 2–3 khung liên tiếp có marker gần như đứng yên thì lấy ảnh độ phân giải cao.
4. **Nắn phối cảnh:** warpPerspective về ảnh chuẩn (ví dụ 8 px/mm). Từ đây mọi ô nằm đúng toạ độ trong SheetLayout.
5. **Đọc mã đề:** giải mã QR trong vùng đã biết; lỗi thì đọc lưới mã đề tô tay. Kiểm checksum, tra variant trong DB. Không thấy thì báo "phiếu không thuộc bộ đề này".
6. **Chuẩn hóa ánh sáng:** chuyển xám, cân bằng sáng cục bộ (CLAHE) để xử lý bóng tay và đèn lớp học.
7. **Đo độ tô từng ô:** tỷ lệ điểm tối trong hình tròn co còn \~70% bán kính (bỏ viền in). Ngưỡng tính theo từng phiếu bằng Otsu trên phân bố độ tô của mọi ô, vì bút chì nhạt và bút bi đậm khác nhau rất nhiều.
8. **Quyết định từng câu:** 1 ô vượt ngưỡng và hơn ô thứ hai một khoảng rõ → đáp án; không ô nào → bỏ trống; ≥ 2 ô đậm → tô nhiều (sai); nằm sát ngưỡng (tẩy chưa sạch) → cần xem lại.
9. **Đọc SBD** theo cùng cách, từng cột một chữ số.
10. **Tính điểm:** so với answer\_key của mã đề; điểm = số câu đúng × điểm tối đa ÷ số câu, làm tròn theo cài đặt.
11. **Phản hồi:** vẽ vòng xanh/đỏ lên ảnh, rung + âm báo, hiện điểm lớn, tự lưu. Trùng SBD trong cùng bài kiểm tra thì hỏi ghi đè. Khóa phiếu vừa chấm 2 giây để không chấm lặp.
12. **Xem lại:** danh sách bài "cần xem lại", chạm vào ô để sửa; lưu ảnh đã nắn phối cảnh (nén JPEG) làm bằng chứng khi học sinh khiếu nại.

**Bộ dữ liệu kiểm thử:** tự in và tô khoảng 200 phiếu với bút chì, bút bi, bút đỏ, tô lệch, tô nhạt, tẩy xoá, phiếu nhăn, photocopy mờ; chụp trên 3–4 điện thoại (có 1 máy Android rẻ) dưới đèn huỳnh quang, nắng và đèn vàng. Ghi sẵn kết quả đúng vào file JSON và chạy tự động mỗi lần sửa thuật toán.

## Lộ trình triển khai

Với khoảng 15–20 giờ/tuần ngoài giờ làm và có AI hỗ trợ code, MVP mất khoảng 10 tuần tới lúc lên store. Hai mốc kiểm tra (gate) quyết định có đi tiếp hay không.

1. **Tuần 1–2 – Spike rủi ro.** Tạo project Flutter, build opencv\_dart trên Android và iPhone; viết SheetLayout v1; xuất PDF phiếu trả lời; chấm thử trên ảnh chụp tĩnh (chưa cần camera live).
   - Gate 1: đọc đúng ≥ 98% ô trên 30 phiếu tự tô. Không đạt thì sửa bố cục phiếu trước khi làm gì khác.
2. **Tuần 3 – Dữ liệu và soạn đề.** Drift schema, màn hình danh sách bộ đề, tạo/sửa câu hỏi, chọn đáp án đúng, thêm ảnh, kéo thả đổi thứ tự.
3. **Tuần 4 – Trộn đề.** Thuật toán + unit test; màn hình nhập số mã đề, xem trước từng mã, bảng đáp án; khóa bộ đề.
4. **Tuần 5 – PDF đề thi.** Trang đề hoàn chỉnh, font tiếng Việt, xếp đáp án 1/2/4 cột, file đáp án tổng hợp, chia sẻ/in. In thử trên máy in thật.
5. **Tuần 6–7 – Chấm live.** Camera stream, khung hướng dẫn, kiểm tra chất lượng ảnh, đọc QR + SBD, màn hình kết quả, danh sách bài, xem lại/sửa tay, chấm lại khi sửa đáp án, xuất Excel.
6. **Tuần 8 – Hiệu chỉnh.** Chạy bộ 200 phiếu, tinh chỉnh ngưỡng; mời 3–5 giáo viên dùng cho một bài kiểm tra thật.
   - Gate 2: ≥ 99,5% ô đọc đúng, và 0 trường hợp chấm sai mà không bị đánh dấu "cần xem lại".
7. **Tuần 9–10 – Phát hành.** Sửa lỗi, onboarding 3 màn hình, chính sách quyền riêng tư, ảnh store. Google Play: tài khoản cá nhân mới phải chạy closed test với ít nhất 12 tester liên tục 14 ngày trước khi lên production ([Google Play Console Help](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)), nên hãy tuyển 12 giáo viên dùng thử từ tuần 8. iOS: TestFlight rồi App Store.
8. **Sau MVP – Phase 2 (khoảng 6–8 tuần).** Nhập từ Word, LaTeX, nhóm câu, lớp + danh sách học sinh, thống kê, mua trong app.

Thời điểm ra mắt nên nhắm trước đợt kiểm tra giữa kỳ hoặc cuối kỳ, lúc giáo viên cần trộn đề và chấm nhiều nhất.

## Rủi ro, kiểm thử và kiếm tiền

**Rủi ro chính**

| Rủi ro | Mức | Cách giảm |
| --- | --- | --- |
| Chấm sai mà giáo viên không biết | Cao | Trạng thái "cần xem lại", lưu ảnh bằng chứng, bộ test 200 phiếu, Gate 2 |
| opencv\_dart lỗi build hoặc app quá nặng | Trung bình | Spike tuần 1; dùng opencv\_core nếu đủ; dự phòng viết OMR bằng Dart thuần với package image (chậm hơn nhưng không phụ thuộc native) |
| Giáo viên ngại gõ câu hỏi trên điện thoại | Cao | Nhập từ Word là ưu tiên 1 của phase 2; MVP vẫn cho dán cả khối văn bản và tự tách câu |
| Máy in co trang, photocopy mờ, phiếu nhăn | Trung bình | Marker ArUco + nắn phối cảnh; ngưỡng theo từng phiếu; in thử sớm |
| Mất dữ liệu khi đổi máy | Trung bình | MVP: xuất/nhập file sao lưu (.zip); phase 3: đồng bộ đám mây |
| Đối thủ miễn phí (Azota, OLM) | Trung bình | Khác biệt bằng offline, trọn quy trình, không cần tài khoản |

**Kiểm thử**

- Unit test: thuật toán trộn, tính điểm và làm tròn, mã hóa/giải mã QR, SheetLayout.
- Test hồi quy OMR: chạy bộ ảnh mẫu + JSON kết quả đúng mỗi lần đổi thuật toán, báo tỷ lệ đúng.
- Test khép vòng: tự sinh PDF → render thành ảnh → tô giả bằng code → làm mờ, xoay, thêm nhiễu → chấm. Sinh hàng nghìn ca test mà không cần in.
- Test thật: 3–4 điện thoại, ít nhất 1 máy Android giá rẻ vì giáo viên dùng nhiều.

**Kiếm tiền**

Mô hình freemium khớp với app này vì giáo viên cần dùng thử trên một bài kiểm tra thật trước khi trả tiền. App tương tự là Quizgrade bán gói Premium mua một lần khoảng $5.99 ([App Store](https://apps.apple.com/ma/app/quizgrade/id1645071823)).

| Gói | Giới hạn | Giá đề xuất |
| --- | --- | --- |
| Miễn phí | 2 bộ đề, tối đa 4 mã đề/bộ, chấm 50 phiếu/tháng, PDF có dòng chữ nhỏ "Tạo bằng 1001 bộ đề" | 0 đ |
| Pro trọn đời | Không giới hạn, không watermark, xuất Excel | 99.000–149.000 đ (mua một lần) |
| Gói năm (phase 3) | Thêm đồng bộ đám mây, ngân hàng câu hỏi | 49.000–79.000 đ/năm |

Kênh bán hiệu quả nhất thường là nhóm Facebook/Zalo của giáo viên theo môn: một video ngắn "trộn 4 mã đề và chấm 40 bài trong 2 phút" thuyết phục hơn mọi mô tả.

## Bước tiếp theo

- [ ] Chốt 5 quyết định sản phẩm ở trên
- [ ] Hỏi 3–5 giáo viên quen: đang trộn đề và chấm bằng gì, vướng ở đâu, có trả \~100.000 đ không
- [ ] Tạo repo, project Flutter, build opencv\_dart trên Android + iPhone
- [ ] Viết SheetLayout v1 và in 30 phiếu để chạy Gate 1
- [ ] Dựng mockup các màn hình chính: danh sách bộ đề, soạn câu hỏi, trộn đề, chấm, kết quả
- [ ] Viết user story + tiêu chí nghiệm thu cho từng tính năng MVP
