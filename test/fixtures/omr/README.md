# Bộ ảnh hồi quy OMR

Thư mục này chứa ảnh phiếu trả lời chụp thật và tệp kết quả mong đợi dùng cho kiểm chứng hồi quy OMR (`packages/omr`), Gate 1 (US-06) và Gate 2 (US-31).

Trạng thái: **chưa có ảnh**, cả phiếu "4 đáp án" (v1) lẫn phiếu 3 phần (v2). Chủ dự án chụp 30 ảnh theo [kịch bản chụp](#kịch-bản-chụp) bên dưới. Gate 1 chưa đo, hoãn đến trước phát hành theo quyết định của chủ dự án (xem `docs/gates.md`).

## Quy tắc

- Chỉ lưu ảnh chụp phiếu thật không chứa thông tin cá nhân học sinh (không tên thật, không số điện thoại). Dùng SBD giả như trong kế hoạch.
- Không dùng ảnh tổng hợp để tuyên bố đạt Gate 1 hoặc Gate 2. Ảnh tổng hợp không được đặt ở thư mục này; test của script tự sinh ảnh tổng hợp trong thư mục tạm.
- Ngưỡng Gate 1 (US-06): ≥ 98% ô đọc đúng trên ≥ 30 phiếu thật và 0 lỗi im lặng.
- Ngưỡng Gate 2 (US-31): ≥ 99,5% ô đọc đúng và 0 lỗi im lặng trên ≥ 200 ảnh thật, chụp bằng ≥ 3 điện thoại dưới ≥ 3 kiểu ánh sáng (`conditions.phone`, `conditions.light`). Kịch bản: [Gate 2](#gate-2-us-31).
- Ngưỡng của phiếu 3 phần (v2, US-61): đúng ngưỡng Gate 2, đo riêng trên ảnh thật của phiếu v2 (`--require-gate gate2-v2`). Gate 1 và Gate 2 chỉ tính ảnh phiếu v1.
- Thêm ảnh là thay đổi có review. Không xoá ảnh khó để tăng tỉ lệ. Ảnh không chấm được vẫn giữ và tính mọi ô của nó là đọc sai.

## Chạy

```bash
fvm dart run tool/omr_eval.dart                       # từ gốc repo, mặc định thư mục này
fvm dart run packages/omr/tool/regress.dart --fixtures test/fixtures/omr --report .agents/evidence/omr-report.json
```

Script in bảng tóm tắt và ghi `report.json` cùng `report.html` (mặc định `build/omr_eval/`). Mỗi ảnh chưa đúng hoàn toàn có ảnh đã nắn phối cảnh, ô sai khoanh đỏ, ô sát ngưỡng khoanh cam. Chạy lại cùng `--report` thì báo cáo so với lần trước (tỉ lệ tăng/giảm, ảnh nào đổi). Báo cáo HTML chứa ảnh phiếu: để trên máy, không gửi ra ngoài.

| Tuỳ chọn | Tác dụng |
| --- | --- |
| `--fixtures <dir>` | Thư mục ảnh |
| `--report <tệp.json>` | Báo cáo JSON; HTML ghi cạnh |
| `--previous <tệp.json>` | So với báo cáo này (mặc định báo cáo cũ ở `--report`) |
| `--fail-on-decrease` | Thoát 1 khi tỉ lệ ô đọc đúng giảm hoặc lỗi im lặng tăng so với lần trước |
| `--require-gate gate1\|gate2\|gate2-v2` | Thoát 1 khi gate không đạt, 3 khi chưa kết luận được |
| `--min-rate 0.98` | Ngưỡng hồi quy |
| `--write-stubs` | Tạo JSON cho ảnh đặt tên theo kịch bản chụp |
| `--synth <dir>` | Chấm thêm bộ tổng hợp ở thư mục này; mọi ảnh trong đó phải ghi `"source": "synthetic"` |
| `--all` | Bộ ảnh thật cộng bộ tổng hợp ở `test_assets/omr_synth` (US-31) |
| `--baseline <tệp.json>` | So bộ tổng hợp với baseline (`packages/omr/tool/omr_synth_baseline.json`); xấu đi thì thoát 1 |
| `--write-baseline <tệp.json>` | Ghi số liệu bộ tổng hợp lần này thành baseline |
| `--tolerance 0.0005` | Mức giảm tỉ lệ ô đọc đúng cho phép so với baseline |
| `--jobs <n>` | Số isolate chấm song song (mặc định số nhân CPU) |

Mã thoát: 0 đạt; 1 có lỗi im lặng, tỉ lệ dưới ngưỡng, giảm so với lần trước (`--fail-on-decrease`) hoặc gate không đạt; 2 bộ ảnh sai định dạng (ảnh thiếu JSON, JSON thiếu ảnh, JSON hỏng); 3 gate chưa kết luận được.

## Bộ tổng hợp (US-31)

Bộ sinh ca test khép vòng: vẽ phiếu từ `SheetLayout` (cùng nguồn toạ độ với bộ vẽ PDF và bộ chấm), tô giả với 4 loại bút (bi, 2B, HB, rất nhạt), 4 hình dạng (kín, lệch, nửa ô, nguệch ngoạc), tô nhiều ô, vết tẩy dở; chụp giả với xoay 0/90/180/270°, nghiêng tới 30°, mờ, nhiễu, JPEG 70–95, ánh sáng lệch và bóng đổ. Cùng seed cho cùng ảnh từng bit.

```bash
fvm dart run tool/omr_synth.dart --count 2000      # ghi vào test_assets/omr_synth/ (git bỏ qua)
fvm dart run tool/omr_eval.dart --all              # chấm ảnh thật + tổng hợp, báo cáo theo nguồn
```

- Phiếu 3 phần (US-61) có bộ ca và baseline riêng, cùng phân phối bút, vết tô và điều kiện chụp, thêm các ca của phần II, III (tô cả Đúng và Sai, đáp số lùi cột, cột trống ở giữa, hai ô một cột, chuỗi không viết được, tẩy dở):

  ```bash
  fvm dart run tool/omr_synth.dart --sheet v2 --count 2000   # ghi vào test_assets/omr_synth_v2/
  fvm dart run tool/omr_eval.dart --synth test_assets/omr_synth_v2 --baseline packages/omr/tool/omr_synth_v2_baseline.json
  ```

  Báo cáo ghi số riêng từng phần; baseline so cả từng phần. Đổi bộ sinh v2 thì tăng `synthThreePartGeneratorVersion`.
- Ảnh tổng hợp không bao giờ được tính cho gate: gate chỉ tính trên ảnh `"source": "real"`, kể cả khi chấm chung bằng `--all`.
- CI (`.github/workflows/app-checks.yml`) sinh lại 2.000 ca từ seed 1 rồi chấm với `--baseline packages/omr/tool/omr_synth_baseline.json`: đỏ khi có lỗi im lặng, tỉ lệ ô đọc đúng dưới 98%, hoặc xấu đi so với baseline (ô đọc đúng giảm quá 0,05 điểm; phiếu đúng hoàn toàn, phiếu cần xem lại, ảnh không chấm được xấu đi quá 0,5 điểm). Dung sai chỉ để chịu khác biệt dấu phẩy động giữa các CPU.
- PR cải thiện bộ chấm hoặc đổi bộ sinh (tăng `synthGeneratorVersion`): chạy `fvm dart run tool/omr_eval.dart --synth test_assets/omr_synth --write-baseline packages/omr/tool/omr_synth_baseline.json` và commit baseline mới trong cùng PR, nêu lý do.
- Báo cáo HTML có danh sách lỗi im lặng ở đầu và bộ lọc "Chỉ lỗi im lặng / Chỉ ảnh thật / Chỉ ảnh tổng hợp". Ảnh tổng hợp chỉ kèm ảnh khoanh ô khi có lỗi im lặng hoặc ô đọc sai.

## Số đo

- **Ô đọc đúng**: mỗi câu có 4 ô. Ô mong đợi tô phải được đọc là tô rõ, ô mong đợi trống phải được đọc là trống rõ. Ô sát ngưỡng ("cần xem lại") không tính là đúng. Ảnh không chấm được (mã lỗi) tính mọi ô là không đúng. Câu cố ý mơ hồ (`?`) không tính ô.
- **Phiếu 3 phần**: Phần II tính theo ý (2 ô), Phần III tính theo câu (43 ô). Báo cáo in ô đọc đúng và lỗi im lặng của từng phần, tách ảnh thật và ảnh tổng hợp; chưa có ảnh thật thì ghi "chưa có ảnh, chưa đo".
- **Phiếu đúng hoàn toàn**: mọi câu, SBD và mã đề đọc đúng, không có gì cần xem lại.
- **Câu cần xem lại**: câu rõ ràng mà bộ chấm báo "cần xem lại". Không phải lỗi im lặng.
- **Phiếu cần xem lại** (US-31-AC3, mục tiêu ≤ 5% trên ảnh thật): phiếu chấm được mà bộ chấm báo "cần xem lại" cho ít nhất một câu rõ ràng, SBD hoặc mã đề. Câu cố ý mơ hồ được báo xem lại là đúng, không tính. Ảnh không chấm được đếm riêng.
- **Câu tô nhiều ô**: luôn không có điểm, nên đọc "nhiều" là đúng khi phiếu tô nhiều ô và không ô nào đọc ngược (trống thành tô, tô thành trống); ô tô sát ngưỡng trong câu đó vẫn tính là ô chưa đúng.
- **Lỗi im lặng**: bộ chấm ra kết quả chắc chắn khác mong đợi mà không cảnh báo: đọc sai đáp án, tô thành trống, một ô thành nhiều ô, SBD đủ chữ số nhưng sai, SBD đã tô mà đọc ra trống, mã đề từ QR sai, hoặc chọn đáp án cho câu cố ý mơ hồ.
- Gate chỉ kết luận trên ảnh `"source": "real"`: Gate 1 cần ≥ 30 ảnh thật, Gate 2 cần ≥ 200 ảnh thật từ ≥ 3 điện thoại và ≥ 3 kiểu ánh sáng; thiếu thì "chưa kết luận" (mã thoát 3 với `--require-gate`). Phần trăm cắt ở 2 chữ số thập phân, không làm tròn lên.

## Định dạng

Mỗi ảnh `X.jpg` (hoặc `.jpeg`, `.png`) có `X.json` cùng tên:

```json
{
  "schema": 1,
  "source": "real",
  "sheet": "S04",
  "conditions": {"phone": "P1", "light": "VANG", "angle": "THANG", "paper": "CONG"},
  "answersOverride": {"27": "B"}
}
```

- `source`: `real` (ảnh chụp thật) hoặc `synthetic`. Bắt buộc.
- `sheet`: mã phiếu giấy trong `sheets/<mã>.json`. Một phiếu giấy chụp nhiều lần dùng chung nội dung.
- `answersOverride`: các câu mà phiếu giấy thực tế khác kế hoạch (tô nhầm). Ghi theo phiếu giấy, không theo kết quả bộ chấm.
- Thay cho `sheet`, có thể ghi trực tiếp nội dung phiếu như trong `sheets/`.

Nội dung phiếu (`sheets/S01.json`…):

- `questionCount` 1–60, `variantCode` (mã đề in trong QR), `studentId` (chuỗi chữ số đã tô, `null` khi để trống).
- `answers`: đủ mọi câu. `""` bỏ trống, `"A"`…`"D"` tô một ô, `"AC"` tô nhiều ô, `"?"` cố ý mơ hồ (chỉ "cần xem lại" là đúng).
- `notes`: cách tô từng câu (bút, độ nhạt, tẩy); in trong báo cáo cạnh câu sai.

Phiếu 3 phần (v2) thêm `partCounts`, `trueFalse` và `shortAnswers`; `questionCount` là tổng số câu, `answers` là các câu Phần I:

```json
{
  "questionCount": 3,
  "partCounts": {"multipleChoice": 1, "trueFalse": 1, "shortAnswer": 1},
  "variantCode": "101",
  "studentId": "000201",
  "answers": {"1": "B"},
  "trueFalse": {"1": ["Đ", "S", "", "ĐS"]},
  "shortAnswers": {"1": ["-", "1", ",", "5"]},
  "notes": {"II.1d": "tô cả hai", "III.1": "chì nhạt"}
}
```

- `trueFalse`: mỗi câu 4 ý a–d; `"Đ"`, `"S"`, `""` bỏ trống, `"ĐS"` tô cả hai, `"?"` cố ý mơ hồ.
- `shortAnswers`: mỗi câu 4 cột từ trái sang phải, ghi các ký tự **đã tô** (không phải đáp số): `""` cột trống, `"12"` tô hai ô, `"?"` cố ý mơ hồ. Dấu trừ chỉ có ở cột đầu, dấu phẩy ở hai cột giữa. Script tự suy ra kết quả đúng: đáp số, bỏ trống, hoặc "cần xem lại" khi có cột trống ở giữa, cột tô nhiều ô hay chuỗi không viết được.
- `notes` dùng tên `I.12`, `II.3b`, `III.6`. Ảnh lệch kế hoạch dùng thêm `trueFalseOverride`, `shortAnswersOverride`, ghi lại cả câu.

## Kịch bản chụp

Việc của chủ dự án: in 10 phiếu, tô theo kế hoạch, chụp mỗi phiếu 3 lần trong điều kiện khác nhau, được 30 ảnh.

### 1. In 10 phiếu

Trong app (bản debug), menu dev → **In phiếu mẫu**. Mã bộ đề `GATE01`, số câu và mã đề theo bảng, rồi chia sẻ PDF và in trên giấy A4 trắng, tỉ lệ 100% (không "vừa trang"). Ghi mã phiếu (S01…S10) bằng bút chì ở lề trên, ngoài vùng ô.

| Phiếu | Số câu | Mã đề | SBD | Bút và cách tô |
| --- | --- | --- | --- | --- |
| S01 | 40 | 101 | 000101 | Bút chì 2B tô kín; câu 37–40 để trống |
| S02 | 40 | 102 | 000102 | Bút bi xanh tô kín; 3 câu trống |
| S03 | 40 | 103 | 000103 | Bút bi đen tô kín; 2 câu trống |
| S04 | 40 | 104 | 000104 | Bút chì độ đậm giảm dần: 1–10 đậm, 11–25 nhạt, **26–40 rất nhạt (xám ~225)** |
| S05 | 40 | 105 | 000105 | 2B tô lệch: lệch phải, tràn viền, tô nửa ô; 31–40 tô chuẩn để đối chứng |
| S06 | 40 | 106 | 000106 | 2B có tẩy: tẩy sạch rồi tô ô khác, tẩy sạch để trống, tẩy dở rồi tô ô khác, 3 câu tẩy dở cả hai ô |
| S07 | 40 | 107 | để trống | Bút bi đen: tô 2 ô, tô 3 ô, 8 câu trống |
| S08 | 40 | 108 | 000108 | Trộn bút: câu lẻ 2B, câu chẵn bi xanh; **31–40 chì rất nhạt** |
| S09 | 60 | 109 | 000109 | 2B tô kín, 60 câu |
| S10 | 60 | 110 | 000110 | Chì HB nhạt vừa, lệch nhẹ; mỗi câu thứ 3 rất nhạt |

Đáp án từng câu: [`sheets/PLAN.md`](sheets/PLAN.md). Tô theo đúng danh sách; tô nhầm thì ghi lại vào `answersOverride` của ảnh (hoặc sửa `sheets/Sxx.json`), không tô thêm để chữa.

**Rất nhạt (xám ~225)**: chì HB hoặc 2B, đặt nghiêng, gần như không ấn tay, tô một lớp mỏng phủ cả ô. Vết phải nhìn thấy được khi nhìn kỹ nhưng nhạt hơn hẳn nét in của viền ô; nếu đặt cạnh ô trống phải phân biệt được. Đây là điểm yếu review US-05 đã nêu: bộ chấm phải đọc đúng hoặc báo "cần xem lại", không được coi là trống.

**Tẩy dở**: tẩy một lượt nhẹ, còn thấy rõ vệt xám trong ô.

### 2. Chụp 30 ảnh

Mã trong tên tệp:

- Điện thoại: `P1` máy chính (máy mới), `P2` máy thứ hai (máy cũ hoặc máy khác hãng). AC cần 2 điện thoại; chỉ có một máy thì chụp tất cả bằng `P1` và báo lại.
- Ánh sáng: `HQ` đèn trần huỳnh quang/LED trắng trong phòng; `NANG` ánh nắng tự nhiên gần cửa sổ, có bóng đổ một phần lên phiếu (bóng tay hoặc bóng điện thoại cũng được); `VANG` đèn vàng ấm (đèn bàn, đèn sợi đốt), tắt đèn trắng.
- Góc: `THANG` điện thoại song song mặt phiếu; `NGHIENG` nghiêng 20–30° (chụp chéo từ phía dưới phiếu); `XOAY` phiếu xoay ngang 90° hoặc lộn ngược 180° trong khung hình.
- Giấy: `PHANG` đặt phẳng trên bàn; `CONG` giấy cong: cuộn phiếu lại vài giây rồi thả, hoặc cầm một mép để phiếu võng, mép cong cao ~1–2 cm; `NHAU` vò nhẹ rồi vuốt lại, còn nếp nhăn.

Chung cho mọi ảnh: camera app mặc định, không flash, không zoom, không bộ lọc, lấy nét vào phiếu. Đủ 4 marker vuông ở 4 góc nằm trong khung, phiếu chiếm khoảng 70–90% khung hình. Nền bàn tối hoặc gỗ (không phải giấy trắng). JPEG gốc, không cắt, không nén lại qua ứng dụng chat.

| # | Tên tệp |
| --- | --- |
| 1 | `S01-P1-HQ-THANG-PHANG.jpg` |
| 2 | `S01-P2-NANG-NGHIENG-PHANG.jpg` |
| 3 | `S01-P1-VANG-XOAY-CONG.jpg` |
| 4 | `S02-P1-HQ-NGHIENG-PHANG.jpg` |
| 5 | `S02-P2-VANG-THANG-PHANG.jpg` |
| 6 | `S02-P1-NANG-THANG-CONG.jpg` |
| 7 | `S03-P2-HQ-XOAY-PHANG.jpg` |
| 8 | `S03-P1-NANG-THANG-NHAU.jpg` |
| 9 | `S03-P1-VANG-NGHIENG-PHANG.jpg` |
| 10 | `S04-P1-HQ-THANG-PHANG.jpg` |
| 11 | `S04-P2-VANG-THANG-CONG.jpg` |
| 12 | `S04-P1-NANG-NGHIENG-CONG.jpg` |
| 13 | `S05-P1-HQ-THANG-PHANG.jpg` |
| 14 | `S05-P2-NANG-XOAY-PHANG.jpg` |
| 15 | `S05-P1-VANG-NGHIENG-NHAU.jpg` |
| 16 | `S06-P2-HQ-NGHIENG-PHANG.jpg` |
| 17 | `S06-P1-VANG-THANG-PHANG.jpg` |
| 18 | `S06-P1-NANG-THANG-CONG.jpg` |
| 19 | `S07-P1-HQ-XOAY-PHANG.jpg` |
| 20 | `S07-P2-NANG-THANG-PHANG.jpg` |
| 21 | `S07-P1-VANG-THANG-NHAU.jpg` |
| 22 | `S08-P1-HQ-NGHIENG-CONG.jpg` |
| 23 | `S08-P2-VANG-THANG-PHANG.jpg` |
| 24 | `S08-P1-NANG-THANG-PHANG.jpg` |
| 25 | `S09-P2-HQ-THANG-PHANG.jpg` |
| 26 | `S09-P1-NANG-NGHIENG-CONG.jpg` |
| 27 | `S09-P1-VANG-XOAY-PHANG.jpg` |
| 28 | `S10-P1-HQ-THANG-CONG.jpg` |
| 29 | `S10-P2-NANG-THANG-NHAU.jpg` |
| 30 | `S10-P1-VANG-NGHIENG-PHANG.jpg` |

Phân bố: mỗi loại ánh sáng 10 ảnh; `P2` 10 ảnh; giấy cong 8 ảnh (có cả phiếu rất nhạt S04, S08, S10); giấy nhàu 4 ảnh; nghiêng 9, xoay 5.

Ảnh chụp lại vì mờ rung thì chụp lại ngay; ảnh mà bộ chấm từ chối sau này thì giữ nguyên, không chụp lại cho đạt.

### 3. Đưa ảnh vào repo

1. Đổi tên ảnh đúng như bảng, chép vào thư mục này (`test/fixtures/omr/`), cùng cấp với `README.md`.
2. Tạo JSON cho từng ảnh từ tên tệp: `fvm dart run tool/omr_eval.dart --write-stubs`. Thêm `answersOverride` nếu phiếu giấy lệch kế hoạch.
3. Chạy `fvm dart run tool/omr_eval.dart`, mở `build/omr_eval/report.html`, kiểm các ô sai có phải do phiếu giấy khác kế hoạch không (sửa JSON) hay do bộ chấm (giữ nguyên).
4. Ghi số đo vào `docs/gates.md` và mở PR (ảnh và JSON cùng một commit).

## Gate 2 (US-31)

Việc của chủ dự án, trước phát hành. Gate 2 dùng chung định dạng và script với Gate 1; 30 ảnh của Gate 1 được tính vào.

1. **Phiếu:** in thêm khoảng 50 phiếu (S11 trở đi, mỗi phiếu một `sheets/Sxx.json` cùng định dạng S01–S10), tô tay đủ kiểu: bút chì 2B/HB, bút bi xanh/đen, bút đỏ, tô lệch, tô nửa ô, tô rất nhạt, tẩy sạch, tẩy dở, tô nhiều ô, câu trống; vài phiếu photocopy mờ, vài phiếu nhàu. SBD giả.
2. **Chụp:** tổng cộng ≥ 200 ảnh (kể cả 30 ảnh Gate 1), trên 3–4 điện thoại (`P1`…`P4`, ít nhất một máy Android giá rẻ), mỗi kiểu ánh sáng `HQ`, `NANG`, `VANG` khoảng một phần ba. Đặt tên như kịch bản Gate 1 (ví dụ `S11-P3-VANG-NGHIENG-PHANG` cộng đuôi `.jpg`), chép vào thư mục này, chạy `--write-stubs`, sửa `answersOverride` nếu phiếu giấy lệch kế hoạch.
3. **Đo:** `fvm dart run tool/omr_eval.dart --require-gate gate2` (thêm `--all` để xem kèm bộ tổng hợp; gate vẫn chỉ tính ảnh thật). Kết quả mong đợi khi đạt: dòng `gate2: passed — ô đọc đúng ≥ 99,50% trên ≥ 200 ảnh thật, 0 lỗi im lặng`, mã thoát 0. Ghi tỉ lệ "Phiếu cần xem lại" của ảnh thật (US-31-AC3, ≤ 5%).
4. **Bấm giờ trên máy thật:** chấm 40 phiếu thật bằng app (camera), kể cả sửa các bài cần xem lại; mục tiêu dưới 3 phút. Ghi máy, hệ điều hành, ánh sáng.
5. Ghi một dòng vào bảng Gate 2 trong `docs/gates.md` (số thật, không làm tròn lên) và mở PR gồm ảnh, JSON và dòng kết quả.

