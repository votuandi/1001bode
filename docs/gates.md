# Kết quả gate

Ghi số đo thật của từng lần đo gate, không làm tròn lên. Gate chỉ tính trên ảnh chụp thật trong `test/fixtures/omr/` (xem `test/fixtures/omr/README.md`); không bao giờ tính trên ảnh tổng hợp.

## Gate 1 (US-06): ≥ 98% ô đọc đúng trên 30 phiếu thật và 0 lỗi im lặng

Trạng thái: **chưa đo, hoãn đến trước phát hành**. Chưa có ảnh chụp thật; chủ dự án chụp theo kịch bản trong `test/fixtures/omr/README.md`.

Quyết định của chủ dự án ngày 2026-12-16: hoãn đo Gate 1 đến trước phát hành vì sẽ chụp 30 ảnh thật sau, trên điện thoại mới. US-06 (script hồi quy) được merge và M2 được mở. Gate 1 vẫn bắt buộc trước phát hành, ngưỡng và điều kiện không đổi (≥ 98% ô đọc đúng và 0 lỗi im lặng trên 30 ảnh chụp thật, không tính ảnh tổng hợp; 0 lỗi im lặng theo quy tắc "không có lỗi im lặng", `GateSpec.gate1` kiểm cả hai). Trong bằng chứng của US-06, kiểm tra `omr-fixtures` ghi `deferred` với `defer_reason: owner_decision`, `decision_ref: docs/gates.md`, hạn `before_release`; đây là nợ phát hành, `release-status` vẫn chặn cho đến khi Gate 1 đạt.

Mỗi lần đo ghi một dòng:

| Ngày | Commit | Số ảnh thật | Ô đọc đúng | Phiếu đúng hoàn toàn | Câu cần xem lại | Lỗi im lặng | Kết luận |
| --- | --- | --- | --- | --- | --- | --- | --- |

Lệnh: `fvm dart run tool/omr_eval.dart --require-gate gate1` (số liệu lấy từ bảng tóm tắt hoặc `build/omr_eval/report.json`).

Cùng script, gọi trực tiếp trong package (bước `omr-fixtures` của bằng chứng khi đo gate): `fvm dart run packages/omr/tool/regress.dart --fixtures test/fixtures/omr --report .agents/evidence/omr-report.json --require-gate gate1`. CI (`.github/workflows/app-checks.yml`) chạy `regress.dart` **không** có `--require-gate`: chỉ đỏ khi bộ ảnh sai định dạng, có lỗi im lặng hoặc tỉ lệ dưới ngưỡng; CI không kết luận Gate 1. Kịch bản chụp 30 ảnh và kế hoạch tô 10 phiếu: `test/fixtures/omr/README.md`, `test/fixtures/omr/sheets/PLAN.md`.

## Gate 2 (US-31): ≥ 99,5% ô đọc đúng và 0 lỗi im lặng

Trạng thái: chưa đến lượt (US-31).
