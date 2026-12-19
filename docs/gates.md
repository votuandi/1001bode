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

Điều kiện: ≥ 200 ảnh chụp thật (tính cả 30 ảnh Gate 1), từ ≥ 3 điện thoại (có ít nhất một máy Android giá rẻ) dưới ≥ 3 kiểu ánh sáng; 0 lỗi im lặng trên cả ảnh thật lẫn bộ tổng hợp; mục tiêu ≤ 5% phiếu thật bị đánh dấu "cần xem lại". `GateSpec.gate2` kiểm số ảnh, số máy, số kiểu ánh sáng, tỉ lệ ô và lỗi im lặng; thiếu ảnh thì "chưa kết luận".

Trạng thái: **chưa đo, hoãn đến trước phát hành**. Chưa có ảnh chụp thật; chủ dự án chụp theo mục Gate 2 trong `test/fixtures/omr/README.md`. Gate 2 chặn phát hành.

Quyết định của chủ dự án ngày 2026-12-19: hoãn đo Gate 2 trên ảnh thật đến trước phát hành, cùng cách làm với Gate 1 (2026-12-16). US-31 (bộ sinh tổng hợp, báo cáo theo nguồn, CI so baseline) được merge; tiếp tục US-53 và US-32. Gate 2 vẫn bắt buộc trước phát hành, ngưỡng và điều kiện không đổi: ≥ 200 ảnh chụp thật từ ≥ 3 điện thoại (có một máy Android giá rẻ) dưới 3 kiểu ánh sáng, ≥ 99,5% ô đọc đúng, 0 lỗi im lặng, ≤ 5% phiếu cần xem lại, và đo thời gian chấm 40 phiếu trên máy thật. Kết quả trên bộ tổng hợp không bao giờ được ghi là đạt Gate 2. Trong bằng chứng của US-31, kiểm tra `omr-fixtures` ghi `deferred` với `defer_reason: owner_decision`, `decision_ref: docs/gates.md`, hạn `before_release` (phần ảnh thật của AC1, AC2, AC3 và AC5); đây là nợ phát hành, `release-status` vẫn chặn cho đến khi Gate 2 đạt.

Mỗi lần đo ghi một dòng:

| Ngày | Commit | Số ảnh thật | Số máy / kiểu sáng | Ô đọc đúng | Phiếu đúng hoàn toàn | Phiếu cần xem lại | Lỗi im lặng (thật / tổng hợp) | Kết luận |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |

Lệnh: `fvm dart run tool/omr_eval.dart --all --require-gate gate2` (số liệu ảnh thật lấy từ `bySource.real` trong `build/omr_eval/report.json`).

### Bộ tổng hợp (không phải số đo gate)

Bộ sinh ca test khép vòng của US-31 (`tool/omr_synth.dart`, 2.000 ca từ seed 1, bộ sinh v1) chỉ dùng để chặn hồi quy trong CI; baseline ở `packages/omr/tool/omr_synth_baseline.json`. Số đo lần đầu (2026-12-19, máy dev Linux x86_64, trước khi có ảnh thật):

| Ô đọc đúng | Ô sát ngưỡng | Ô đọc sai | Phiếu đúng hoàn toàn | Phiếu cần xem lại | Không chấm được | Lỗi im lặng |
| --- | --- | --- | --- | --- | --- | --- |
| 98,63% (278505/282348) | 2923 | 0 | 37,00% | 62,60% | 8 (QR không đọc được khi mờ ~1 px trên ảnh 1200×1600) | 0 |

Đọc số này: bộ sinh cố ý dồn ca khó (tô nửa ô 2% vết, vết tẩy dở 2,5% câu, bóng đổ 35% ảnh, bút rất nhạt 10% phiếu), nên tỉ lệ phiếu cần xem lại không đại diện cho lớp thật và không dùng để kết luận US-31-AC3. Phân tích lần đầu: phần lớn câu cần xem lại là tô nửa ô (≈1.250 câu) và vết tẩy dở (≈700 câu), bộ chấm báo xem lại đúng thiết kế vì độ tô đo được không phân biệt được tô nửa ô với vết tẩy; câu tô kín bị báo xem lại (≈540) tập trung ở ảnh có bóng đổ mép sắc (18% phiếu có bóng so với 4% phiếu không bóng) và bút rất nhạt. Hiệu chỉnh ngưỡng, vùng đo và điều kiện "cần xem lại" cần ảnh thật để không khớp quá mức với mô hình tổng hợp; làm cùng lần đo Gate 2.
