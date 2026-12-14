---
name: bode-omr-correctness
description: Implement, test or review 1001 bộ đề answer-sheet layout (SheetLayout), QR payload, camera grading (packages/omr, OpenCV) or the OMR regression set and Gate 1/Gate 2; use for any misread or silent grading error.
---

# bode-omr-correctness

`AGENTS.md` and [project rules](../../../docs/agents/rules.md) apply.

Follow [the task playbook](../../../docs/agents/playbooks/omr-correctness.md). Read the one story file and the actual implementation before choosing tools or editing.

Load third-party skills (official `flutter-*` and `dart-*` included) only where the playbook or the skill table in `AGENTS.md` calls for them, and only the references the current step needs. Story AC and project rules override generic defaults. Report evidence and unavailable checks precisely; never claim an unrun device or store test passed.
