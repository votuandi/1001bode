# Bộ ảnh hồi quy OMR

Thư mục này chứa ảnh phiếu trả lời chụp thật và tệp kết quả mong đợi dùng cho kiểm chứng hồi quy OMR (`packages/omr`), Gate 1 (US-06) và Gate 2 (US-31).

Trạng thái: **chưa có ảnh**. Chủ dự án chụp 30 ảnh theo [kịch bản chụp](#kịch-bản-chụp) bên dưới. Gate 1 chưa đo, hoãn đến trước phát hành theo quyết định của chủ dự án (xem `docs/gates.md`).

## Quy tắc

- Chỉ lưu ảnh chụp phiếu thật không chứa thông tin cá nhân học sinh (không tên thật, không số điện thoại). Dùng SBD giả như trong kế hoạch.
- Không dùng ảnh tổng hợp để tuyên bố đạt Gate 1 hoặc Gate 2. Ảnh tổng hợp không được đặt ở thư mục này; test của script tự sinh ảnh tổng hợp trong thư mục tạm.
- Ngưỡng Gate 1 (US-06): ≥ 98% ô đọc đúng trên ≥ 30 phiếu thật và 0 lỗi im lặng.
- Ngưỡng Gate 2 (US-31): ≥ 99,5% ô đọc đúng và 0 lỗi im lặng.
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
| `--require-gate gate1\|gate2` | Thoát 1 khi gate không đạt, 3 khi chưa kết luận được |
| `--min-rate 0.98` | Ngưỡng hồi quy |
| `--write-stubs` | Tạo JSON cho ảnh đặt tên theo kịch bản chụp |

Mã thoát: 0 đạt; 1 có lỗi im lặng, tỉ lệ dưới ngưỡng, giảm so với lần trước (`--fail-on-decrease`) hoặc gate không đạt; 2 bộ ảnh sai định dạng (ảnh thiếu JSON, JSON thiếu ảnh, JSON hỏng); 3 gate chưa kết luận được.

## Số đo

- **Ô đọc đúng**: mỗi câu có 4 ô. Ô mong đợi tô phải được đọc là tô rõ, ô mong đợi trống phải được đọc là trống rõ. Ô sát ngưỡng ("cần xem lại") không tính là đúng. Ảnh không chấm được (mã lỗi) tính mọi ô là không đúng. Câu cố ý mơ hồ (`?`) không tính ô.
- **Phiếu đúng hoàn toàn**: mọi câu, SBD và mã đề đọc đúng, không có gì cần xem lại.
- **Câu cần xem lại**: câu rõ ràng mà bộ chấm báo "cần xem lại". Không phải lỗi im lặng.
- **Lỗi im lặng**: bộ chấm ra kết quả chắc chắn khác mong đợi mà không cảnh báo: đọc sai đáp án, tô thành trống, một ô thành nhiều ô, SBD đủ chữ số nhưng sai, SBD đã tô mà đọc ra trống, mã đề từ QR sai, hoặc chọn đáp án cho câu cố ý mơ hồ.
- Gate chỉ kết luận khi bộ ảnh có ≥ 30 ảnh `"source": "real"` và không có ảnh tổng hợp. Phần trăm cắt ở 2 chữ số thập phân, không làm tròn lên.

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
