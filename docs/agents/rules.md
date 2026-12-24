# Quy tắc kỹ thuật

Áp dụng cho Codex, Claude Code và Antigravity. `AGENTS.md` là hợp đồng sản phẩm; tệp này quy định cách triển khai và kiểm chứng. Skill bên ngoài (kể cả skill chính thức của Flutter và Dart) là tài liệu tham khảo, không phải quyền đổi yêu cầu.

## Thẩm quyền

- Theo yêu cầu hiện tại của chủ dự án, rồi `AGENTS.md`, rồi tệp này.
- AC quyết định hành vi. Mockup và `design/tokens.json` quyết định bố cục, màu, chữ, khoảng cách.
- Làm theo thứ tự backlog. Không thêm backend hay tính năng ngoài `release_scope`. Đăng nhập Google và sao lưu Drive chỉ làm trong US-66 và US-67.
- Tự quyết các lựa chọn triển khai thông thường. Chỉ hỏi khi thiếu một quyết định sản phẩm hoặc vượt phạm vi được giao.

## Cấu trúc mã

US-01 dựng khung này; story sau giữ đúng chỗ.

```
lib/main.dart                   khởi tạo ProviderScope, chạy App
lib/app/                        App, go_router, theme từ design/tokens.json
lib/features/<tính-năng>/       một tính năng: màn hình, widget riêng, controller Riverpod
lib/ui/                         widget dùng chung: nút, ô nhập, thẻ, trạng thái rỗng/lỗi, bộ chọn tag
lib/data/                       Drift: bảng, DAO, migration, repository
lib/domain/                     model bất biến, quy tắc nghiệp vụ không phụ thuộc Flutter
lib/core/sheet_layout/          SheetLayout: nguồn toạ độ duy nhất của phiếu (US-03)
lib/core/pdf/                   dựng PDF đề và phiếu từ SheetLayout
lib/core/camera/, core/vision/  camera, gọi packages/omr trong isolate
lib/core/purchases/             lớp quyền duy nhất cho gói Pro (US-43)
lib/l10n/                       app_vi.arb, mọi chuỗi hiển thị
packages/shuffler/              trộn đề, thuần Dart, không import Flutter
packages/omr/                   chấm ảnh, đọc QR, thuần Dart + opencv_dart, không import Flutter UI
test/                           unit và widget test của app
test/fixtures/omr/              ảnh phiếu thật và kết quả mong đợi (US-06)
test/golden/                    golden của PDF và màn hình quan trọng
integration_test/               test chạy trên máy ảo; tests.json ánh xạ test với đường dẫn
```

- Màn hình chỉ ghép widget và đọc controller. Không đặt logic trộn, chấm hay tính điểm trong widget.
- `packages/shuffler` và `packages/omr` không import `package:flutter`. Test của chúng chạy bằng `dart test` không cần máy.
- Toạ độ ô, marker, vùng QR chỉ đến từ `SheetLayout`. Không viết số đo ở bộ vẽ PDF hay bộ chấm.
- Drift là nguồn dữ liệu duy nhất, có `schemaVersion` và bước migration có test. Không thêm Hive, Isar, shared_preferences cho dữ liệu nghiệp vụ (shared_preferences chỉ cho cờ giao diện).
- Riverpod là lớp trạng thái duy nhất. Không thêm Bloc, GetX, Provider kiểu cũ hay bộ UI kit chỉ vì một skill mặc định dùng.
- Xử lý ảnh chạy trong isolate (`Isolate.run` hoặc `compute`). Không gọi OpenCV trên isolate UI.

## Chất lượng mã

- `analysis_options.yaml` bật `flutter_lints` (hoặc `very_good_analysis` nếu US-01 chọn) và `strict-casts`, `strict-raw-types`. Không `// ignore:` nếu không kèm lý do.
- `dart format` là chuẩn duy nhất; CI chặn khi chưa format.
- Trộn đề: mỗi AC có test, cộng property test (ít nhất 1.000 bộ đề ngẫu nhiên có seed) cho bất biến: đủ câu, đúng một lần, đáp án đúng trỏ về nội dung gốc, câu giữ vị trí không đổi chỗ.
- OMR: mỗi thay đổi chạy lại toàn bộ `test/fixtures/omr/`; tỉ lệ đọc đúng không được giảm, số "lỗi im lặng" phải bằng 0.
- Không viết test chỉ lặp lại cách cài đặt. Widget test kiểm hành vi người dùng thấy, theo skill `flutter-add-widget-test`.
- Mã sinh (`*.g.dart`, `*.freezed.dart`, l10n) được commit và phải khớp nguồn; CI chạy lại sinh mã rồi so `git diff`.
- Kiểm API theo phiên bản trong `pubspec.lock`, không theo giả định "mới nhất" của skill. Dùng Context7 hoặc pub.dev đúng phiên bản.

## Giao diện

Chi tiết: `playbooks/ui-and-design.md`. Ba điều luôn đúng:

- Mockup là HTML vẽ tay ở khung 390×844. Giữ bố cục, thứ bậc và màu; dựng bằng widget Material 3 (`NavigationBar`, `AppBar`, `FilledButton`, `SegmentedButton`, `showModalBottomSheet`, `AlertDialog`), không vẽ lại control bằng `Container`.
- Màu, cỡ chữ, bo góc, khoảng cách lấy từ `ThemeData` và `ThemeExtension` sinh từ `design/tokens.json`. Không `Color(0x…)` hay `TextStyle(fontSize: …)` trong màn hình.
- Chữ tiếng Việt có dấu đầy đủ, từ `AppLocalizations`, không viết cứng.

## Tiết kiệm ngữ cảnh

- Một story, một phiên. Xong hoặc dừng thì lưu tiến độ (PR, ghi chú backlog) rồi mở phiên mới, không kéo dài phiên cũ.
- Đọc đúng tệp cần: một story, một mockup, một mục của kế hoạch sản phẩm. Tìm bằng `rg` trước khi mở tệp lớn; `.ignore` đã loại lockfile, mã sinh và ảnh.
- Chỉ nạp `SKILL.md` liên quan; chỉ mở tệp tham chiếu của skill khi bước đang làm cần.
- MCP tắt mặc định, trừ Context7 và Dart. Mỗi server bật thêm làm mọi phiên tốn ngữ cảnh; bật khi làm đúng việc cần, xong thì tắt.
- Chạy test theo đường dẫn (`flutter test test/features/exam_editor`, `dart test packages/shuffler`) khi đang sửa một phần; chạy toàn bộ trước khi mở PR. Dùng `--reporter=failures-only`.
- Giao review cho subagent `story-reviewer` (có ở cả ba client) hoặc một phiên riêng để diff không chiếm ngữ cảnh của phiên viết mã.
- Báo cáo ngắn: lệnh đã chạy, kết quả, phần còn thiếu. Không dán lại nội dung tệp.

## Kiểm chứng và bàn giao

- Theo `playbooks/story-delivery.md` khi làm story, `playbooks/review-and-debug.md` khi review hoặc gỡ lỗi.
- Báo đúng lệnh, kết quả, nền tảng và loại build. Ảnh chụp không chứng minh hiệu năng. Máy ảo không thay cho thiết bị thật trong Definition of Done; camera và OMR luôn cần máy thật.
- Hai cổng tách biệt theo `playbooks/evidence-contract.md`: merge phát triển và kiểm chứng phát hành. Không bao giờ hoãn một kiểm tra đã thất bại.
- Chỉ tick checkbox backlog khi đủ Definition of Done (`docs/stories/README.md`). Tiến độ dở ghi thành ghi chú dưới task.
- Một người viết trên một nhánh. Phát hiện review phải có tệp, dòng, tình huống kích hoạt và ảnh hưởng.
- Không commit token, keystore, tệp ký, ảnh phiếu có tên học sinh thật. Không chạy script tải về qua pipe vào shell.

## Nền tảng

Mặc định `flatform=android`. Kiểm tra trên máy chủ (analyze, format, unit), CI và review luôn bắt buộc. Kiểm tra của nền tảng chưa chọn được hoãn có ghi lý do, cách làm, điều kiện hoàn tất và hạn `before_release`. Thiếu Mac cho phép hoãn iOS, không cho phép ghi là đạt. Phát hành vẫn cần đủ AC trên cả hai nền tảng.

## Gate và dữ liệu chưa xác minh

- Gate 1 (US-06) và Gate 2 (US-31) là điều kiện mở mốc sau. Không mở story của M2 khi Gate 1 chưa đạt; không phát hành khi Gate 2 chưa đạt.
- Ngoại lệ đã chốt: chủ dự án quyết định ngày 2026-12-16 hoãn đo Gate 1 đến trước phát hành và mở M2 (`docs/gates.md`). Gate 1 vẫn chặn phát hành; agent không tự hoãn thêm gate hay kiểm tra nào khác.
- Ảnh phiếu trong `test/fixtures/omr/` phải là ảnh chụp thật do chủ dự án cung cấp hoặc chụp theo kịch bản trong US-06; không dùng ảnh tổng hợp để tuyên bố đạt gate.
- Giá gói Pro (`[GIÁ BÁN]`) và mã sản phẩm mua trong app là giá trị giữ chỗ. Không phát hành khi còn giữ chỗ.
