# 1001 bộ đề

App di động cho iOS và Android giúp giáo viên soạn đề trắc nghiệm, trộn thành nhiều mã đề, in đề kèm phiếu trả lời có mã QR, rồi chấm cả lớp bằng camera điện thoại. Kho câu hỏi và tag giúp dùng lại câu hỏi cho nhiều đề.

Repo chứa mã nguồn ứng dụng Flutter, hai package Dart thuần (`packages/shuffler`, `packages/omr`), kế hoạch, backlog, user story, thiết kế và bộ công cụ agent cho Codex, Claude Code và Google Antigravity.

## Cài đặt, chạy, test và build

### Yêu cầu

- [FVM](https://fvm.app/) (khuyên dùng; phiên bản Flutter được ghim trong `.fvmrc`). Nếu không dùng FVM, cài đúng phiên bản Flutter trong `.fvmrc`.
- Android SDK (hỗ trợ từ Android 7.0 / API 24 trở lên) cho Android.
- macOS, Xcode và CocoaPods cho iOS (tối thiểu iOS 15.0).

### Cài đặt

```bash
fvm install
fvm flutter pub get
(cd packages/shuffler && fvm dart pub get)
(cd packages/omr && fvm dart pub get)
```

### Chạy ứng dụng

```bash
# Sinh mã l10n nếu có thay đổi trong lib/l10n/*.arb
fvm flutter gen-l10n

# Chạy trên máy ảo hoặc thiết bị Android/iOS đã kết nối
fvm flutter run
```

### Kiểm thử (Test) và kiểm tra tĩnh

```bash
# Kiểm tra format
fvm dart format --output=none --set-exit-if-changed lib test integration_test packages

# Phân tích tĩnh (lint)
fvm flutter analyze --no-pub
(cd packages/shuffler && fvm dart analyze)
(cd packages/omr && fvm dart analyze)

# Unit và widget test của app
fvm flutter test --reporter=failures-only

# Unit test của hai package Dart thuần (không cần máy ảo)
(cd packages/shuffler && fvm dart test --reporter=failures-only)
(cd packages/omr && fvm dart test --reporter=failures-only)

# Integration test trên máy ảo/thiết bị Android
python3 scripts/agents/android.py doctor
python3 scripts/agents/android.py integration
```

### Build

```bash
# Build Android APK (debug / release)
fvm flutter build apk --debug
fvm flutter build apk --release

# Build iOS (chạy trên macOS có Xcode)
fvm flutter build ios --debug --no-codesign
```

## Cấu trúc

| Đường dẫn | Nội dung |
| --- | --- |
| `lib/` | Mã ứng dụng Flutter (`app/`, `core/`, `data/`, `domain/`, `features/`, `l10n/`, `ui/`) |
| `packages/shuffler/`, `packages/omr/` | Hai package Dart thuần cho trộn đề và OMR, test không cần thiết bị |
| `test/`, `integration_test/` | Unit/widget test, bộ ảnh hồi quy OMR (`test/fixtures/omr/`) và integration test |
| `.fvmrc`, `l10n.yaml`, `analysis_options.yaml` | Ghim Flutter SDK, cấu hình l10n tiếng Việt và lint chặt |
| `.github/workflows/app-checks.yml` | CI chạy format, analyze, test và build APK (đính kèm artifact) mỗi PR |
| `AGENTS.md`, `CLAUDE.md` | Hợp đồng cho agent: stack, quy tắc, đọc gì khi nào |
| `docs/backlog.md` | Danh sách story theo thứ tự làm, chia theo mốc |
| `docs/stories/US-XX.md` | 52 story, mỗi story một tệp, có mô tả, user journey, AC và mockup |
| `docs/01-ke-hoach-san-pham.md` | Phân tích ý tưởng, đối thủ, kiến trúc, mô hình dữ liệu, thuật toán trộn đề, OMR |
| `docs/02-ke-hoach-phat-hanh.md` | Lộ trình MVP, gate, các mốc, bảng tổng hợp story, phase 3 |
| `design/` | 40 mockup HTML, ảnh chụp, token, nguồn canvas Claude Design |
| `docs/agents/` | Quy tắc kỹ thuật, kiểm chứng, playbook cho từng loại việc, hướng dẫn dùng ba client |
| `.agents/` | Skill (dự án, điều phối, Flutter/Dart chính thức đã ghim), rule và subagent Antigravity, MCP của Antigravity |
| `.claude/`, `.codex/`, `.mcp.json` | Adapter skill, subagent và MCP của Claude Code và Codex (sinh bằng `scripts/agents/setup.py`) |
| `config/agents/` | Nguồn duy nhất của MCP, subagent và chính sách bằng chứng |
| `scripts/agents/` | Runner, cổng bằng chứng, helper Android, kiểm tra bộ công cụ |

## Bắt đầu với agent

```bash
python3 scripts/agents/setup.py
python3 scripts/agents/verify.py
```

Rồi gọi `/setup-repo` (Claude Code), `$setup-repo` (Codex) hoặc "chạy skill setup-repo" (Antigravity). Làm story kế tiếp bằng `run-story-next`. Chi tiết: [`docs/agents/README.md`](docs/agents/README.md).

## Nguồn gốc

- Backlog: tài liệu [1001 bộ đề – Product backlog](https://claude.ai/artifact/QPu965hqEcgSCGumsyxBXx)
- Kế hoạch: tài liệu [1001 bộ đề – Phân tích và kế hoạch phát triển](https://claude.ai/artifact/1BfEkYrdEdhvMS1zMaZgLQ)
- Mockup: canvas [1001 bộ đề – UI mockup](https://claude.ai/artifact/RiBSLpKcg13fM2Z2uNouff)

Từ nay, `docs/` và `design/` trong repo là bản dùng để làm. Khi sửa trên tài liệu hoặc canvas gốc, cập nhật lại repo.
