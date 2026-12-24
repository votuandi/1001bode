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

Từ US-61, bộ chấm có thêm một luật cho cả hai loại phiếu (`mayBeShadow`): ô tối mà vùng sát quanh ô cũng tối thì chỉ được đọc là đã tô khi vùng tối nằm gọn quanh ô như một vết tô tràn viền; vùng tối kéo dài ra ngoài như bóng đổ thì cần xem lại. Trên 2.000 ca v1 số phiếu cần xem lại không đổi, số ô đọc đúng 279088 so với 279090 khi không có luật; luật sửa lỗi im lặng do bóng đậm trên phiếu tô rất nhạt, thấy ở seed v1 13289 (ngoài bộ CI) và seed v2 742, 749. 6.000 ca từ seed 20001 (3.000 mỗi loại phiếu, ngoài bộ CI) cũng 0 lỗi im lặng. Baseline v1 giữ nguyên. Tất cả là ảnh tổng hợp.

Giới hạn đã biết: vết tràn quá khoảng 1,8 lần bán kính ô, hoặc tràn dính sang ô được tô kế bên mà không thắt lại ở giữa, vẫn ra cần xem lại; bóng mép sắc hẹp hơn khoảng 4,3 mm trên phiếu tô rất nhạt có thể bị đọc là vết tô.

## Phiếu 3 phần, v2 (US-61): điều kiện phát hành

Phiếu 3 phần chỉ được phát hành khi đạt **đúng ngưỡng Gate 2, đo riêng trên ảnh chụp thật của phiếu v2**: ≥ 200 ảnh chụp thật từ ≥ 3 điện thoại (có ít nhất một máy Android giá rẻ) dưới ≥ 3 kiểu ánh sáng, ≥ 99,5% ô đọc đúng, 0 lỗi im lặng trên cả ảnh thật lẫn bộ tổng hợp; mục tiêu ≤ 5% phiếu cần xem lại. Ảnh của phiếu "4 đáp án" không tính cho phiếu v2 và ngược lại. `GateSpec.gate2V2` (`gate2-v2`) lấy ngưỡng thẳng từ `GateSpec.gate2`.

Trạng thái: **chưa đo**. Chưa có ảnh chụp thật nào của phiếu v2; chủ dự án sẽ cung cấp. Phần của US-61-AC5 đo trên ảnh thật vì vậy chưa có số liệu.

Mỗi lần đo ghi một dòng; cột từng phần ghi `ô đọc đúng / lỗi im lặng`:

| Ngày | Commit | Số ảnh thật v2 | Số máy / kiểu sáng | Ô đọc đúng | Phần I | Phần II | Phần III | Phiếu cần xem lại | Lỗi im lặng (thật / tổng hợp) | Kết luận |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |

Lệnh: `fvm dart run tool/omr_eval.dart --require-gate gate2-v2` (số liệu ở `bySheet.v2.real` trong `build/omr_eval/report.json`, từng phần ở `parts`).

### Bộ tổng hợp v2 (không phải số đo gate)

2.000 ca phiếu 3 phần từ seed 1 (`tool/omr_synth.dart --sheet v2`) chỉ dùng để chặn hồi quy trong CI; baseline ở `packages/omr/tool/omr_synth_v2_baseline.json`. Số đo lần đầu (2026-12-24, máy dev Linux x86_64), cũng là số của baseline, toàn bộ là ảnh tổng hợp:

| | Ô đọc đúng | Ô sát ngưỡng | Ô đọc sai | Câu hoặc ý cần xem lại | Lỗi im lặng |
| --- | --- | --- | --- | --- | --- |
| Cả phiếu | 98,55% (613700/622700) | 4184 | 0 | 3578 | 0 |
| Phần I | 98,18% (149630/152400) | 1898 | 0 | 1606/38100 câu | 0 |
| Phần II | 97,53% (67991/69712) | 1217 | 0 | 1207/34856 ý | 0 |
| Phần III | 98,87% (396079/400588) | 1069 | 0 | 765/9316 câu | 0 |

Phiếu đúng hoàn toàn 23,45%, cần xem lại 75,80%, không chấm được 15 ảnh (14 QR không đọc được, 1 thiếu marker; mọi ô của chúng tính là không đọc đúng). Như bộ v1, bộ này dồn ca khó nên không đại diện cho lớp thật.

Sau review vòng 1, cột phần III trông trống nhưng có đúng một ô nổi hẳn so với các ô khác của cột thì cần xem lại, để cột cuối tô gần vô hình không biến "125" thành "12". Trên cùng bộ ca: thêm 18 câu phần III và 8 phiếu cần xem lại (76,20% phiếu); các cột bị luật này bắt đều có vết tẩy dở thật, không có cột sạch nào trong khoảng 15.000 cột. Baseline giữ nguyên. Giới hạn: vết nhạt hơn xám khoảng 240 trên giấy trắng vẫn đọc là trống; phần I, phần II và phiếu v1 giữ luật cũ, vết rất nhạt (review đo từ xám khoảng 215) có thể đọc là trống không cảnh báo.
