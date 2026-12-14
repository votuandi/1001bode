---
trigger: always_on
description: "Project contract for 1001 bộ đề: authority order, where rules live, explicit-only runners."
---

# 1001 bộ đề: quy tắc dự án

- Thứ tự thẩm quyền: yêu cầu hiện tại của chủ dự án, rồi `AGENTS.md`, rồi `docs/agents/rules.md`, rồi playbook. Skill bên ngoài (kể cả `flutter-*`, `dart-*`) chỉ là tham khảo.
- Trước khi viết hoặc review mã, đọc `docs/agents/rules.md` một lần mỗi phiên.
- Một story một nhánh, một PR. Chỉ đọc đúng tệp `docs/stories/US-XX.md` đang làm.
- Các skill `setup-repo`, `run-story-next`, `run-story-auto`, `regression-ios` chỉ chạy khi chủ dự án gọi đích danh. Một yêu cầu viết mã thông thường không cho phép tự merge, tự chạy hết backlog hay gửi store.
- Kiểm tra chạy qua `python3 scripts/agents/workflow.py run-check`; không ghi một kiểm tra chưa chạy là đạt.
- Không commit token, keystore, tệp ký, ảnh phiếu có tên học sinh thật. Không gửi nội dung câu hỏi, SBD, điểm hay ảnh phiếu ra ngoài máy.
