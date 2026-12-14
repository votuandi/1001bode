---
name: bode-review-and-debug
description: Review a 1001 bộ đề diff or investigate a reproducible bug; use for independent review handoffs, root-cause tracing and regression verification.
---

# bode-review-and-debug

`AGENTS.md` and [project rules](../../../docs/agents/rules.md) apply.

Follow [the task playbook](../../../docs/agents/playbooks/review-and-debug.md). Read the one story file and the actual implementation before choosing tools or editing.

Load third-party skills (official `flutter-*` and `dart-*` included) only where the playbook or the skill table in `AGENTS.md` calls for them, and only the references the current step needs. Story AC and project rules override generic defaults. Report evidence and unavailable checks precisely; never claim an unrun device or store test passed.
