# 1001 bộ đề

App di động cho iOS và Android giúp giáo viên soạn đề trắc nghiệm, trộn thành nhiều mã đề, in đề kèm phiếu trả lời có mã QR, rồi chấm cả lớp bằng camera điện thoại. Kho câu hỏi và tag giúp dùng lại câu hỏi cho nhiều đề.

Repo hiện chứa kế hoạch, backlog, user story, thiết kế và bộ công cụ agent cho Codex, Claude Code và Google Antigravity. Mã app Flutter được dựng từ US-01.

## Cấu trúc

| Đường dẫn | Nội dung |
| --- | --- |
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
