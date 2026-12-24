# Hướng dẫn cho agent

**1001 bộ đề** là app di động (iOS và Android) viết bằng Flutter cho giáo viên THCS/THPT: soạn đề trắc nghiệm 4 đáp án, trộn thành nhiều mã đề, xuất PDF đề kèm phiếu trả lời có QR, chấm phiếu bằng camera (OMR), quản lý kho câu hỏi và tag. Kế hoạch, story và mockup đã chốt. Việc của bạn là triển khai đúng thứ tự trong `docs/backlog.md`. Phạm vi hiện tại là **Phase 3** (`release_scope` trong `config/agents/workflow.json`; chủ dự án mở ngày 2026-12-24). Story MVP còn mở (US-37), Gate 1, Gate 2 và nợ kiểm chứng của Phase 2 vẫn chặn phát hành.

Tệp này được nạp vào mọi phiên của Codex, Claude Code (qua `CLAUDE.md`) và Antigravity, nên chỉ chứa những gì luôn cần. Chi tiết nằm ở các tệp được trỏ tới; chỉ mở khi việc đang làm cần đến.

## Đọc gì, khi nào

| Khi | Đọc |
| --- | --- |
| Bắt đầu một việc | `docs/backlog.md`, rồi đúng một tệp `docs/stories/US-XX.md` |
| Trước khi viết mã | `docs/agents/rules.md` |
| Quy ước story, Definition of Done | `docs/stories/README.md` |
| Làm giao diện | Tệp `design/mockups/*.html` mà story trỏ tới, `design/tokens.json`, `design/README.md` |
| Mô hình dữ liệu, trộn đề, phiếu trả lời, OMR | Mục tương ứng trong `docs/01-ke-hoach-san-pham.md` |
| Chạy kiểm tra, integration test | `docs/agents/verification.md` |
| Gate, phạm vi mốc | `docs/02-ke-hoach-phat-hanh.md` |
| Bộ công cụ agent, MCP, ba client | `docs/agents/README.md` |

Không đọc cả thư mục `docs/stories/`, `design/mockups/` hay `.agents/skills/`. Không đọc `design/canvas-source/` khi code app.

## Công nghệ đã chốt

- Flutter (chốt phiên bản bằng fvm, `.fvmrc`), Dart, Riverpod, go_router. Material 3, giao diện theo `design/tokens.json`, font Be Vietnam Pro đóng gói trong app.
- Lưu trữ: Drift (SQLite) trên máy. Không backend, không đăng nhập ở MVP. Mọi tính năng chạy được khi mất mạng.
- PDF: `pdf` + `printing`, nhúng font có dấu tiếng Việt. QR: vẽ bằng `pdf`, đọc bằng OpenCV.
- Xử lý ảnh: `opencv_dart` 2.x (hoặc `opencv_core`), chạy trong isolate. Camera: `camera`.
- Logic thuần tách thành package Dart riêng để test không cần máy: `packages/omr`, `packages/shuffler`.
- Kiểm tra: `flutter analyze`, `dart format`, `flutter test`, `dart test` cho package, `integration_test` trên máy ảo. CI GitHub Actions build APK mỗi PR. Build iOS trên Mac.

US-02 có thể đổi lựa chọn thư viện OpenCV; khi đó cập nhật mục này theo `docs/spikes/opencv.md`. Thêm package bằng `fvm flutter pub add`; không đổi stack, không thêm thư viện trạng thái hay bộ UI kit khi chưa có lý do ghi trong PR.

## Môi trường

- Mặc định phát triển và kiểm trên máy ảo Android (`flatform=android`). Camera và độ chính xác OMR chỉ kiểm được trên máy thật.
- iOS build trên Mac; phần kiểm iOS chưa chạy được ghi thành nợ, không ghi là đã đạt (`docs/agents/ios-regression.md`).

## Quy tắc không được phá

1. **`SheetLayout` (US-03) là nguồn toạ độ duy nhất** cho cả bộ vẽ PDF lẫn bộ chấm; không viết cứng số đo ở nơi khác.
2. **Không có lỗi im lặng.** Khi không chắc chắn, bộ chấm đánh dấu "cần xem lại", không đoán.
3. **Test trước.** Trộn đề qua property test (đủ câu, đáp án đúng trỏ về nội dung gốc); chấm qua bộ ảnh hồi quy `test/fixtures/omr/`. Gate 1 và Gate 2 dùng số đo thật.
4. **Mỗi mã đề lưu sẵn** thứ tự câu, hoán vị đáp án và bảng đáp án; không tính lại từ seed khi chấm hay in.
5. **Bộ đề đã trộn thì khoá:** không sửa câu hỏi, đáp án; chỉ US-28 được đổi đáp án đúng và chấm lại.
6. **Thêm câu từ kho vào đề là sao chép** (`source_bank_id`), không tham chiếu.
7. **Không gửi nội dung câu hỏi, SBD, điểm hay ảnh phiếu ra ngoài máy**, kể cả trong log báo lỗi. Ngoại lệ duy nhất: bản sao lưu đã mã hoá gửi lên Google Drive của chính giáo viên, khi họ tự bật (US-66, US-67). Tệp do giáo viên tự chia sẻ qua bảng chia sẻ của máy không thuộc quy tắc này.
8. **Mọi màu, chữ, khoảng cách đi qua theme; mọi chuỗi hiển thị là tiếng Việt có dấu trong tệp l10n**, không viết cứng.
9. **Một lớp quyền duy nhất** quyết định tính năng của gói Pro (US-43); màn hình không tự kiểm gói.

## Skill

Skill gốc ở `.agents/skills/`: Codex và Antigravity đọc trực tiếp, Claude Code thấy qua adapter trong `.claude/skills/`. Subagent `story-worker` và `story-reviewer` có ở cả ba client (`.claude/agents/`, `.codex/agents/`, `.agents/agents/`). Antigravity còn nạp rule trong `.agents/rules/`. Chỉ nạp skill liên quan.

| Việc | Skill của dự án | Skill bên ngoài đi kèm |
| --- | --- | --- |
| Làm một story | `bode-story-delivery` | Skill theo lĩnh vực bên dưới |
| Khung app, kiến trúc, điều hướng, đa ngôn ngữ | `bode-story-delivery` | `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`, `flutter-setup-localization` |
| Trộn đề, mã đề, bảng đáp án | `bode-shuffle-correctness` | `dart-add-unit-test`, `dart-use-pattern-matching` |
| Phiếu, QR, chấm ảnh, gate | `bode-omr-correctness` | `dart-add-unit-test`, `dart-fix-runtime-errors` |
| PDF đề và phiếu, in | `bode-pdf-and-print` | `flutter-add-widget-test` (golden) |
| Màn hình, thiết kế | `bode-ui-review` | `flutter-build-responsive-layout`, `flutter-fix-layout-issues`, `flutter-add-widget-test`, `flutter-add-widget-preview`; `appllama-app-design-skill` để soát |
| Lưu trữ, model, JSON sao lưu | `bode-story-delivery` | `flutter-implement-json-serialization`, `dart-generate-test-mocks` |
| Integration test trên máy ảo | `bode-story-delivery` | `flutter-add-integration-test` |
| Gói Pro (Phase 3) | `bode-purchase-validation` | Các skill `revenuecat-*` nếu chọn RevenueCat |
| Review hoặc gỡ lỗi | `bode-review-and-debug` | `dart-run-static-analysis`, `dart-fix-runtime-errors`, `dart-resolve-package-conflicts`, `dart-collect-coverage` |

Bốn skill điều phối chỉ chạy khi chủ dự án gọi rõ: `setup-repo`, `run-story-next`, `run-story-auto`, `regression-ios` (Claude Code `/tên`, Codex `$tên`, Antigravity "chạy skill tên"). Một yêu cầu viết mã thông thường không cấp quyền tự merge hay chạy hết backlog. Hai runner chạy phiên hiện tại như phiên điều phối và giao mỗi task cho subagent `story-worker` (`docs/agents/playbooks/orchestrator.md`). MCP mặc định: Context7 và Dart (`dart mcp-server`). Cách dùng và cách bật MCP khác: `docs/agents/README.md`.

## Cách làm một story

1. Xác định đúng checkbox trong `docs/backlog.md`; đọc story, AC, mockup và phụ thuộc.
2. Xem mã và test hiện có.
3. Lập kế hoạch ngắn: ánh xạ từng AC (`US-XX-ACn`, n là thứ tự checkbox) với một kiểm chứng.
4. Viết test từ AC trước; với trộn đề và chấm, viết ví dụ thất bại trước.
5. Triển khai. Giao diện theo `docs/agents/playbooks/ui-and-design.md`.
6. Chạy kiểm tra qua `python3 scripts/agents/workflow.py run-check` (log nằm trên đĩa, chỉ một dòng vào ngữ cảnh); ghi kết quả thật và phần chưa kiểm trên thiết bị.
7. Review diff; sửa phát hiện có căn cứ và chạy lại kiểm tra bị ảnh hưởng.
8. Cập nhật ghi chú trong backlog, commit dạng `US-16: trộn câu với seed cố định`, nhánh `agent/us-16-…` (runner) hoặc `us-16-mo-ta-ngan` (làm tay), mở PR.
9. Kiểm CI và bằng chứng ở commit cuối. Đánh dấu `[x]` trong backlog chỉ khi story đạt Definition of Done.

Thay đổi hướng dẫn agent, skill hoặc script công cụ đi PR riêng, không trộn vào PR story. Tìm kiếm bằng `rg`; `.ignore` đã loại lockfile, mã sinh và ảnh.

## Khi tài liệu mâu thuẫn

Thứ tự ưu tiên: AC trong story, rồi `docs/01-ke-hoach-san-pham.md`, rồi mockup. Mockup quyết định bố cục và chuỗi, không phải nguồn quy tắc nghiệp vụ. AC tự mâu thuẫn thì dừng và hỏi chủ dự án.

## Câu hỏi mở

Danh sách ở cuối `docs/backlog.md`. Chúng không chặn việc code; dùng phương án đề xuất trong tài liệu và ghi chú dưới task khi gặp. Chúng có thể chặn phát hành (giá gói Pro, mã sản phẩm store).

## Hỏi chủ dự án trước khi

Thêm thư viện có phí hoặc gửi dữ liệu ra ngoài; đổi stack; đổi giá hoặc ranh giới miễn phí và trả phí; bỏ qua một AC; hạ ngưỡng Gate 1 hoặc Gate 2.
