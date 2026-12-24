# Bộ khung làm việc cho agent

Dùng chung cho **Codex**, **Claude Code** và **Google Antigravity**. Chuyển từ `votuandi/ven-kheo`, bỏ phần Expo/React Native và thay bằng công cụ cho Flutter: skill chính thức của nhóm Flutter/Dart, Dart and Flutter MCP server, kiểm tra bằng `flutter analyze`, `dart format`, `flutter test` và `integration_test`. Cần Python 3.11 trở lên cho các script quản lý.

## Bắt đầu

Từ gốc repo:

```bash
python3 scripts/agents/setup.py
python3 scripts/agents/verify.py
python3 scripts/agents/test_setup.py
python3 scripts/agents/test_workflow.py
python3 scripts/agents/test_evidence_tools.py
python3 scripts/agents/test_android.py
python3 scripts/agents/test_device_lock.py
```

`setup.py` chỉ đồng bộ adapter và cấu hình từ tệp trong repo; không tải gì từ internet. Trên Windows dùng `py -3` nếu cần.

Máy dev cần thêm: [fvm](https://fvm.app) (`fvm install` theo `.fvmrc` sau US-01), Android SDK và `adb`, và `dart` trên PATH cho Dart MCP server (Dart 3.9 trở lên; fvm đặt sẵn khi chạy `fvm global` hoặc `fvm use`).

- **Claude Code** đọc `CLAUDE.md` (trỏ tới `AGENTS.md`), `.claude/skills/` (adapter mỏng), `.claude/agents/`, `.mcp.json` và `.claude/settings.json`.
- **Codex** đọc `AGENTS.md`, `.agents/skills/` (kèm `agents/openai.yaml` của skill dự án), `.codex/config.toml` và `.codex/agents/`.
- **Antigravity** đọc `AGENTS.md`, `.agents/skills/`, `.agents/rules/`, `.agents/agents/` và `.agents/mcp_config.json`.
- Chạy Claude Code hoặc Codex qua launcher để áp dụng lựa chọn MCP cá nhân: `python3 scripts/agents/run.py claude` hoặc `... codex`.
- Codex chỉ nạp `.codex/config.toml` và `.codex/agents/` khi repo được đánh dấu tin cậy. Lần đầu mở Codex ở gốc repo, chọn tin cậy thư mục này; nếu lỡ từ chối, thêm `[projects."<đường dẫn repo>"]` với `trust_level = "trusted"` vào `~/.codex/config.toml`.
- Antigravity: mở thư mục gốc repo làm workspace. Lần đầu dùng MCP, vào **MCP Servers** để kiểm `context7` và `dart` đã kết nối.

### Ba client dùng như nhau

| Việc | Claude Code | Codex | Antigravity |
| --- | --- | --- | --- |
| Hợp đồng dự án | `CLAUDE.md` → `AGENTS.md` | `AGENTS.md` | `AGENTS.md`, cộng rule trong `.agents/rules/` |
| Gọi skill | `/bode-ui-review`, hoặc để agent tự chọn | `$bode-ui-review`, hoặc để agent tự chọn | Nhắc tên skill trong yêu cầu ("dùng skill bode-ui-review"), hoặc để agent tự chọn |
| Runner (chỉ chạy khi gọi rõ) | `/run-story-next` | `$run-story-next` | "Chạy skill run-story-next" |
| Chặn tự gọi runner | `disable-model-invocation: true` trong adapter | `allow_implicit_invocation: false` trong `agents/openai.yaml` | Mô tả skill ghi "invoke explicitly"; rule `bode-project-rules` cấm tự chạy runner |
| Giao một task cho worker | Runner tự làm; tay: "Dùng subagent story-worker với brief …" | Runner tự làm; tay: "Spawn agent story-worker với brief …" | Runner tự làm; tay: "Giao cho subagent story-worker với brief …" |
| Review độc lập | "Dùng subagent story-reviewer review US-16, base `<sha>`, head `<sha>`" | "Spawn agent story-reviewer review US-16 …" | "Giao cho subagent story-reviewer review US-16 …" |
| Giới hạn của reviewer | Chỉ Read, Grep, Glob, Bash; model `sonnet` | `sandbox_mode = "read-only"` | Chỉ `read_file`, `run_command`, `send_message`; lệnh chạy trong sandbox |
| Đăng nhập MCP | `/mcp` trong phiên | `python3 scripts/agents/run.py codex mcp login <server>` | Bảng MCP Servers của client |

Mỗi subagent có một nguồn duy nhất trong `config/agents/subagents/` (`story-worker.md`, `story-reviewer.md`); `setup.py` sinh bản Claude (`.claude/agents/`), Codex (`.codex/agents/`) và Antigravity (`.agents/agents/`), `verify.py` báo lỗi nếu một bản bị sửa tay. Muốn reviewer Codex chạy model rẻ hơn, đặt `model` trong `~/.codex/agents/story-reviewer.toml` của máy mình thay vì sửa repo.

Tên công cụ của subagent Antigravity theo tài liệu custom subagents (12/2026). Nếu client báo không nhận một tên công cụ, sửa dòng `antigravity_tools` trong nguồn rồi chạy lại `setup.py`.

## Các lớp của bộ khung

| Lớp | Ở đâu | Tác dụng |
| --- | --- | --- |
| Hợp đồng | `AGENTS.md` | Nạp mọi phiên: stack, quy tắc không được phá, bảng chọn skill |
| Quy tắc | `docs/agents/rules.md`, `.agents/rules/` | Cấu trúc mã Flutter, chất lượng, tiết kiệm ngữ cảnh, kiểm chứng; rule Antigravity trỏ về đây |
| Playbook | `docs/agents/playbooks/` | Cách làm từng loại việc |
| Skill dự án | `.agents/skills/bode-*` | Vỏ mỏng trỏ tới playbook |
| Skill bên ngoài | `.agents/skills/` (đã ghim) | Flutter, Dart, RevenueCat, thiết kế |
| Điều phối | `run-story-next`, `run-story-auto`, `scripts/agents/workflow.py` | Nhận task, lưu tiến độ, cổng merge |
| Dữ liệu chuẩn | `docs/stories/`, `design/`, `test/fixtures/omr/` (từ US-06) | Mỗi story một tệp, mockup và token, ảnh phiếu thật cho hồi quy OMR |
| CI | `.github/workflows/` | `verify` kiểm bộ agent; `app-checks` kiểm app khi đã có `pubspec.yaml` |

## Rule (Antigravity)

| Rule | Kích hoạt | Nội dung |
| --- | --- | --- |
| `bode-project-rules.md` | `always_on` | Thứ tự thẩm quyền, đọc `docs/agents/rules.md` trước khi viết mã, runner chỉ chạy khi gọi rõ |
| `bode-dart-code.md` | `glob` `**/*.dart` | Những quy tắc Dart hay bị quên: chuỗi l10n, theme, `SheetLayout`, isolate cho OpenCV |
| `flutter-hot-reload.md` | `glob` `**/lib/**/*.dart` | Rule chính thức của Flutter: hot reload/restart qua Dart MCP khi app đang chạy (đã ghim) |

Claude Code và Codex không đọc `.agents/rules/`; với hai client này các quy tắc đó đã nằm trong `AGENTS.md` và `docs/agents/rules.md`.

## Skill

Skill của dự án (7):

| Skill | Playbook | Dùng khi |
| --- | --- | --- |
| `bode-story-delivery` | `story-delivery.md` | Làm một task trong backlog |
| `bode-shuffle-correctness` | `shuffle-correctness.md` | Trộn đề, sinh mã đề, đáp án, khoá bộ đề |
| `bode-omr-correctness` | `omr-correctness.md` | SheetLayout, QR, chấm ảnh, bộ ảnh hồi quy, Gate 1 và Gate 2 |
| `bode-pdf-and-print` | `pdf-and-print.md` | Dựng PDF đề và phiếu, font tiếng Việt, in thử |
| `bode-ui-review` | `ui-and-design.md` | Dựng hoặc soát một màn hình |
| `bode-purchase-validation` | `purchases.md` | Gói Pro, giới hạn bản miễn phí (US-43) |
| `bode-review-and-debug` | `review-and-debug.md` | Review diff, tìm nguyên nhân lỗi |

Skill điều phối (4), chỉ chạy khi gọi rõ: `setup-repo`, `run-story-next`, `run-story-auto`, `regression-ios`.

Skill bên ngoài (21), giữ nguyên văn và ghim theo commit trong `.agents/skills.lock.json`:

| Nguồn | Skill |
| --- | --- |
| Flutter (`flutter/agent-plugins`) | `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`, `flutter-setup-localization`, `flutter-add-widget-test`, `flutter-add-integration-test`, `flutter-add-widget-preview`, `flutter-fix-layout-issues`, `flutter-build-responsive-layout`, `flutter-implement-json-serialization` |
| Dart (cùng repo, bản trùng với `dart-lang/skills`) | `dart-add-unit-test`, `dart-run-static-analysis`, `dart-fix-runtime-errors`, `dart-generate-test-mocks`, `dart-use-pattern-matching`, `dart-collect-coverage`, `dart-resolve-package-conflicts` |
| Appllama | `appllama-app-design-skill` |
| RevenueCat | `integrate-revenuecat`, `revenuecat-entitlements-gate`, `revenuecat-purchase-flow`, `revenuecat-testing-setup` (có hướng dẫn Flutter; chỉ dùng nếu US-43 chọn RevenueCat) |

Đã bỏ so với Vén Khéo: mọi skill `expo-*`, `eas-app-stores`, `react-native-best-practices`, `react-native-testing`. Không đưa vào: `flutter-use-http-package` (app không gọi mạng ở MVP), `dart-build-cli-app`, `dart-use-ffigen`, `dart-setup-ffi-assets`, `dart-migrate-to-checks-package`, `dart-use-primary-constructors`, `dart-use-doc-examples`, `dart-use-path-package`, `dart-write-documentation`. Mô tả của mỗi skill được nạp vào mọi phiên, nên chỉ giữ skill MVP thật sự dùng.

Skill nên cân nhắc thêm khi tới lúc cần (chưa đưa vào repo):

| Skill | Nguồn | Khi nào |
| --- | --- | --- |
| `dart-use-ffigen`, `dart-setup-ffi-assets` | `flutter/agent-plugins` | Nếu US-02 phải tự gói OpenCV qua FFI thay vì dùng `opencv_dart` |
| `flutter-use-http-package` | `flutter/agent-plugins` | Phase 3 nếu có đồng bộ đám mây |
| `rc-one-time-products`, `revenuecat-troubleshoot` | `RevenueCat/ai-toolkit` | Nếu US-43 chọn RevenueCat cho gói Pro trọn đời |

Cách thêm: chép đúng thư mục skill ở một commit cố định vào `.agents/skills/`, ghi nguồn, commit và SHA-256 từng tệp vào `skills.lock.json`, rồi chạy `setup.py` và `verify.py`.

## MCP

Nguồn cấu hình là `config/agents/mcp.json`; `setup.py` sinh `.mcp.json` và `.claude/settings.json` (Claude Code), `.codex/config.toml` (Codex), `.agents/mcp_config.json` (Antigravity). Không có token trong repo.

| Server | Mặc định | Bật khi | Điều kiện |
| --- | --- | --- | --- |
| Context7 | Bật | Tra tài liệu Flutter và package đúng phiên bản trong `pubspec.lock` | Không |
| Dart (`dart mcp-server`) | Bật | Phân tích, format, `pub`, chạy test, xem widget tree, hot reload app đang chạy | `dart` 3.9+ trên PATH |
| Maestro | Tắt | Chỉ khi cần thao tác thử hộp đen trên máy ảo. Kiểm runtime hằng ngày dùng `integration_test` qua `android.py` | Maestro CLI, Java, máy ảo đang chạy |
| RevenueCat | Tắt | US-43, nếu chọn RevenueCat | OAuth vào đúng dự án |
| Appllama | Tắt | Nghiên cứu một khoảng trống UX cụ thể | Tài khoản Pro, tốn credit; tối đa 10 lời gọi trả phí mỗi task |
| GitHub | Tắt | Khi `gh` hoặc connector sẵn có không đủ | Biến môi trường `BODE1001_GITHUB_MCP_TOKEN`. Không sinh cho Antigravity vì cấu hình workspace của nó không đọc biến môi trường; dùng `gh` |

```bash
python3 scripts/agents/setup.py --enable maestro
python3 scripts/agents/setup.py --disable maestro
```

Với Claude Code và Codex, lựa chọn cá nhân lưu trong tệp `.local` đã bị git bỏ qua. Với Antigravity, `.agents/mcp_config.json` chỉ chứa mặc định chung (`"disabled": true` cho server tắt); bật tắt cá nhân trong bảng MCP Servers của client, không sửa tệp đã commit. Bật server nào thì mọi phiên đều tốn thêm ngữ cảnh cho mô tả công cụ của nó, nên xong việc thì tắt.

## Giao việc

Gọi rõ một trong hai runner:

```text
/run-story-next          # Claude Code
$run-story-next          # Codex
Chạy skill run-story-next flatform=android   # Antigravity
```

Tham số nền tảng: `flatform=android|ios|both`, mặc định `android`.

- `run-story-next`: tiếp tục task dở hoặc làm task kế tiếp, mở PR, review, sửa, rồi báo sẵn sàng. Chủ dự án merge.
- `run-story-auto`: như trên, tự merge khi đủ điều kiện rồi làm task kế trong `release_scope` (hiện là `Phase 3`). Không tự đổi phạm vi, không tự gửi store.

### Phiên điều phối và subagent

Khi gọi runner, phiên hiện tại thành phiên điều phối: nhận task, giao cho một `story-worker` mới, gọi `story-reviewer` cho từng vòng review, chờ CI, rồi merge (`auto`) hoặc báo sẵn sàng (`next`). Story, mockup, diff và log chỉ vào ngữ cảnh của subagent. Điều phối chỉ đọc kết quả ngắn (worker tối đa 25 dòng, reviewer tối đa 20 dòng khi đạt) và đầu ra `--brief` của `workflow.py`. Chi tiết: `playbooks/orchestrator.md`.

Các task chạy lần lượt, không song song: state có một lease, backlog xếp theo phụ thuộc, và chỉ có một máy ảo cho integration test. Review chạy song song với CI.

Runner lưu tiến độ trên nhánh `automation/bode-state` với khóa 30 phút, nên phiên mới tiếp tục được task dở và hai phiên không làm trùng, kể cả khi hai phiên thuộc hai client khác nhau. Chi tiết: `playbooks/story-runner.md` và `playbooks/evidence-contract.md`.

Cũng có thể giao việc trực tiếp: "Làm US-16 theo backlog. Ánh xạ từng AC với kiểm thử, ghi rõ phần chưa kiểm trên thiết bị."

Kiểm chéo giữa client: một client viết, client khác review, mỗi bên một nhánh hoặc worktree.

## Bảo trì

- `verify.py`: frontmatter, độ dài mô tả skill (Codex giới hạn 1.024 ký tự), liên kết, adapter Claude, chính sách gọi rõ của runner, subagent ba client khớp nguồn, rule Antigravity có `trigger` hợp lệ, cấu hình MCP ba client, commit ghim và checksum của skill và rule bên ngoài.
- Sửa subagent ở `config/agents/subagents/`, rồi chạy `setup.py`. Không sửa `.claude/agents/`, `.codex/agents/` hay `.agents/agents/` bằng tay.
- `test_setup.py`, `test_workflow.py`: kiểm script cài đặt và runner với GitHub giả lập. `test_evidence_tools.py`: kiểm `plan`, `run-check`, `evidence-patch`, `--brief` và cách đọc AC từ story. `test_android.py`: chọn integration test theo diff.
- Khi thêm thư mục mã mới, cập nhật `evidence_policy.paths` trong `config/agents/workflow.json`; đường dẫn chưa phân loại sẽ chặn merge.
- Sửa hướng dẫn riêng của dự án trong `rules.md`, playbook và `.agents/rules/bode-*.md`. Không sửa nội dung skill hay rule bên ngoài.

## Khác với Vén Khéo

| Vén Khéo (Expo) | 1001 bộ đề (Flutter) |
| --- | --- |
| `typecheck`, `lint`, `component`, `fixtures` | `analyze`, `format`, `widget`, `invariants` (trộn đề), `omr-fixtures` (ảnh phiếu thật), `pdf-golden` (bố cục PDF) |
| `android-maestro` (Maestro, cổng phát hành) | `android-integration` (`integration_test` trên máy ảo, cổng phát hành) |
| `android.py` dùng Metro, `@expo/fingerprint`, `expo run:android` | `android.py` dùng `flutter build apk --debug`, dấu vân tay từ `pubspec.lock`, `.fvmrc`, `android/` |
| Expo MCP | Dart and Flutter MCP server |
| Hai client | Ba client, thêm Antigravity (rule, subagent, MCP workspace) |
| Release scope theo bản (`Bản 2.0`) | Theo mục cấp 2 của backlog (`MVP`, `Phase 2 · sau MVP`) |
