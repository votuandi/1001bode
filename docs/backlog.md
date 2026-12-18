# Backlog

Thứ tự trong tệp này là thứ tự làm. Đánh dấu `[x]` khi task đạt Definition of Done (xem `docs/stories/README.md`). Ghi chú ngắn ngay dưới task nếu có phần dang dở, quyết định mới, hoặc AC cần chủ dự án xem.

Không sửa tiêu đề dòng checkbox khi thêm ghi chú. Ước lượng tính bằng giờ làm khi có AI agent hỗ trợ. Lộ trình, gate và phạm vi từng phase: `docs/02-ke-hoach-phat-hanh.md`.

## MVP (177 giờ, khoảng 10 tuần)

### M1 · Spike rủi ro (tuần 1–2, 38 giờ)

- [ ] [US-01](stories/US-01.md) Khởi tạo project Flutter và CI build (4 giờ, Must)
  - Đã dựng khung Flutter (FVM 3.50.3, `vn.bode1001.bode1001`, Android API 24+, iOS 15.0+, l10n tiếng Việt, `packages/shuffler`, `packages/omr`, CI kèm artifact APK); còn chờ kiểm trên máy Android/iPhone thật và xác nhận bundle/application id.
- [ ] [US-02](stories/US-02.md) Spike: chạy opencv_dart trên Android và iPhone (8 giờ, Must)
  - Đã chốt dùng `opencv_dart` 2.3.3 (`dartcv4` 2.3.3) với 5 module tối giản (`imgcodecs`, `imgproc`, `calib3d`, `objdetect`, `aruco`), dựng màn hình dev "OpenCV check" chạy trong isolate (`Isolate.run`), đo APK tăng +8.6 MB (`armeabi-v7a`) / +13.5 MB (`arm64-v8a`), ảnh 12 MP mất 79–87 ms trên Linux x64, ghi chi tiết tại `docs/spikes/opencv.md`; còn chờ đo và kiểm trên máy Android giá rẻ thật và iPhone thật.
- [ ] [US-03](stories/US-03.md) SheetLayout v1: đặc tả toạ độ phiếu (6 giờ, Must)
  - Ghi chú (agent/us-03): mã nằm ở `packages/omr/lib/src/sheet_layout/` (hằng số trong `sheet_constants.dart`), app re-export qua `lib/core/sheet_layout/`. Toạ độ v1 chốt bằng snapshot `packages/omr/test/goldens/`. Màn hình dev "Xem layout phiếu" trong menu dev. Chờ review, chưa kiểm trên máy thật.
- [ ] [US-04](stories/US-04.md) Sinh PDF phiếu trả lời mẫu (6 giờ, Must)
  - Ghi chú (agent/us-04): PDF dựng trong `lib/core/pdf/` từ `SheetLayout` (thao tác vẽ thuần ở `answer_sheet_ops.dart`, golden `test/golden/answer_sheet_v1_q40.json`); font Be Vietnam Pro (OFL) ở `assets/fonts/`. Nội dung QR và checksum CRC-16/CCITT-FALSE dùng chung ở `packages/omr` (`SheetQrPayload`). Màn hình dev "In phiếu mẫu". Raster trên máy ảo: marker lệch ≤ 0,3 mm, OpenCV đọc lại đúng QR. Chưa in thử và đo trên giấy thật (AC4), chưa quét QR bằng camera.
- [ ] [US-05](stories/US-05.md) Prototype OMR trên ảnh tĩnh (10 giờ, Must)
  - Ghi chú (agent/us-05): `scanImage(bytes) → ScanResult` ở `packages/omr/lib/src/scan/` (16 góc marker theo ID → homography → 8 px/mm; độ nét đo trên marker; QR, dự phòng lưới mã đề; cân bằng sáng bằng chia ảnh nền; ngưỡng Otsu theo phiếu; vùng sát ngưỡng ra "cần xem lại"). Mã lỗi `MARKER_NOT_FOUND`, `QR_INVALID`, `LAYOUT_UNKNOWN`, `IMAGE_TOO_BLURRY`, thêm `IMAGE_UNREADABLE`. Màn hình dev "Chấm ảnh tĩnh". Đã kiểm trên ảnh tổng hợp (nghiêng ≤ 30°, xoay 90/180/270°, 12 MP ~120 ms trên máy dev) và PDF US-04 raster trên máy ảo. Chưa kiểm AC1 trên 10 ảnh chụp thật và AC5 trên máy Android tầm trung; ngưỡng độ nét hiệu chỉnh lại trên ảnh thật ở US-06.
- [ ] [US-06](stories/US-06.md) Bộ ảnh test OMR, script hồi quy, Gate 1 (4 giờ, Must)
  - Quyết định chủ dự án (2026-12-16): Gate 1 chưa đo, hoãn đến trước phát hành vì 30 ảnh thật sẽ chụp sau trên điện thoại mới. US-06 được merge khi kiểm tra `omr-fixtures` ghi `deferred` (`defer_reason: owner_decision`, xem `docs/gates.md`); M2 được mở. Gate 1 vẫn bắt buộc trước phát hành, ngưỡng không đổi; không tick US-06 khi Gate 1 chưa đạt.
  - Gate 1: ≥ 98% ô đọc đúng trên 30 phiếu thật. Chưa đạt thì không mở M2.
  - Ghi chú (agent/us-06): script hồi quy xong, **chờ 30 ảnh chụp thật của chủ dự án**. `packages/omr/lib/regression.dart` (so từng ô và từng câu, lỗi im lặng gồm cả SBD và mã đề từ QR, gate không bao giờ đạt khi có ảnh tổng hợp hoặc dưới 30 ảnh thật), CLI `packages/omr/tool/regress.dart` và lối tắt `tool/omr_eval.dart`; báo cáo JSON + HTML (ô sai khoanh đỏ trên ảnh đã nắn), so với lần chạy trước; CI chạy trên `test/fixtures/omr/`. Thư mục ảnh là `test/fixtures/omr/` theo `rules.md` thay cho `test_assets/omr/` trong mô tả story. Kịch bản chụp, 10 phiếu giấy (`sheets/`, `sheets/PLAN.md`) và 30 tên ảnh ở `test/fixtures/omr/README.md`; Chủ dự án quyết định ngày 2026-12-16 hoãn Gate 1 đến trước phát hành (`docs/gates.md`), M2 mở; `omr-fixtures` ghi hoãn, là nợ phát hành. AC1, AC3, AC4 chưa đạt, chờ 30 ảnh thật.

### M2 · Khung app và soạn đề (tuần 3, 22 giờ)

- [ ] [US-07](stories/US-07.md) Khung điều hướng và design system (3 giờ, Must)
  - Ghi chú (agent/us-07): go_router `StatefulShellRoute.indexedStack` 3 tab (Bộ đề, Chấm bài, Cài đặt; DS-05 vẽ 4 tab, Kho câu hỏi thêm ở US-48). Theme sáng/tối theo hệ thống từ `tokens.json` (`BodeColorTokens`, `BodeSpacing`), bảng màu tối là đề xuất của agent, chủ dự án cần duyệt bằng mắt. Component chung ở `lib/ui/`, trang "Component gallery" trong menu dev (bản debug). Widget test kiểm chữ không bị cắt ở 2.0× (Android) và 3.1× (iOS) trên màn 320 dp, vùng chạm theo guideline 48 dp/44 pt. Font Be Vietnam Pro đủ 400/500/600/700. Khoá dọc cả iPad (`UIRequiresFullScreen`), chưa build iOS: nợ iOS. Chưa kiểm trên máy thật.
- [ ] [US-08](stories/US-08.md) CSDL Drift: schema và repository (3 giờ, Must)
  - Ghi chú (agent/us-08): Drift 2.36 (`drift_flutter`), 5 bảng `exam_set`, `question`, `option`, `variant`, `submission` theo mô hình dữ liệu, `schemaVersion = 1`, `PRAGMA foreign_keys = ON` trong `beforeOpen`, xoá dây chuyền bằng `ON DELETE CASCADE`. Khoá chính UUID cho mọi bảng; `short_id` 6 ký tự không có I, O, 0, 1. Dòng CSDL ánh xạ thẳng vào lớp trong `lib/domain/` (`@UseRowClass`), cột JSON qua `TypeConverter`. Repository (`lib/data/repositories/`) trả Stream, mọi thao tác ghi trong `transaction` (test dùng `QueryInterceptor` bắt mọi câu ghi ngoài transaction). Ảnh chụp schema v1 ở `test/data/drift_schemas/`, test `SchemaVerifier` từ DB rỗng lên v1; cách thêm v2 ghi trong `database.dart`. Test kiến trúc chặn mọi tệp ngoài `lib/data/` import Drift. Menu dev có "Tạo dữ liệu mẫu" (2 bộ đề) và "Xoá toàn bộ dữ liệu" (có xác nhận); tab Bộ đề tạm hiện danh sách tiêu đề, giao diện S02 làm ở US-09. Repository chưa chặn sửa bộ đề đã khoá (quy tắc 5), để US-16/US-28. Integration test `exam_set_data_test.dart` (mở lại app thấy dữ liệu) chạy đạt trên máy ảo; chưa kiểm trên máy thật.
- [ ] [US-45](stories/US-45.md) Schema kho câu hỏi, nhóm tag và tag (3 giờ, Must)
  - Ghi chú (agent/us-45): `schemaVersion = 2`: bảng `bank_question` (có `content_hash` SHA-256 của nội dung và đáp án đã chuẩn hoá: bỏ khoảng trắng thừa, chữ thường, không tính thứ tự đáp án; chưa chuẩn hoá Unicode NFC), `bank_option`, `tag_group` (tên, màu theo `tagColor` của tokens, `single_select`, `for_questions`, `for_exam_sets`, thứ tự), `tag`, `bank_question_tag`, `exam_set_tag`; `question.source_bank_id` không có khoá ngoại (bản sao). Migration v1 → v2 có test `SchemaVerifier` trên CSDL v1 có dữ liệu. 3 nhóm gợi ý (theo mockup K07: Môn học gồm Toán, Vật lý, Hoá học, Ngữ văn, Địa lý, Tiếng Anh; Mức độ chỉ dùng cho câu hỏi) tạo khi cài mới và khi nâng từ v1. `TagRepository` kiểm luật chỉ 1 tag, nhóm dùng cho câu hỏi/bộ đề, và chặn đổi nhóm sang "chỉ 1 tag" khi đã có mục gắn nhiều tag; `QuestionBankRepository` lọc tag (cùng nhóm: một trong; khác nhóm: tất cả; 2.000 câu < 100 ms trên máy dev), `copyToExamSet` sao chép và từ chối bộ đề đã khoá. Menu dev: "Tạo dữ liệu mẫu" thêm 30 câu kho gắn tag; "Xoá toàn bộ dữ liệu" xoá kho, nhóm tag rồi tạo lại 3 nhóm gợi ý. AC5: kho và tag nằm trong cùng tệp CSDL mà US-32 nén; test sao chép tệp CSDL thay cho sao lưu, kiểm lại đầy đủ khi làm US-32. Ảnh của câu kho khi sao chép vào đề đang dùng chung đường dẫn, xử lý tệp ảnh khi làm US-12 và luồng thêm câu từ kho.
- [ ] [US-09](stories/US-09.md) Danh sách bộ đề (2 giờ, Must)
  - Ghi chú (agent/us-09): schema v3 thêm `exam_set.updated_at` (dựng lại bảng bằng `alterTable`, dữ liệu cũ lấy `created_at`) và `question_count` (Số câu dự kiến, US-10 điền; thẻ hiện "x câu" khi chưa có). Danh sách đọc `watchExamSetSummaries` (một truy vấn đếm câu, mã đề, bài chấm; phát lại khi bất kỳ bảng nào đổi), sắp mới sửa lên đầu; sửa câu hỏi cũng cập nhật `updated_at`. Xoá giữ ảnh chụp mọi dòng trong bộ nhớ, Hoàn tác (5 giây) chèn lại đúng id; app bị tắt trong 5 giây thì xoá là vĩnh viễn. Nhân bản sao chép thông tin, tag, câu và đáp án, không có mã đề và bài làm. Có thêm chip lọc Tất cả/Nháp/Đã trộn theo mockup S02; tìm theo tên, môn, lớp, bỏ qua dấu. Nút "Tạo bộ đề đầu tiên", "Bộ đề mới" và chạm thẻ mở màn tạm (US-10, US-13 thay); "Dùng thử bộ đề mẫu" của S01 để US-33. AC3 kiểm bằng widget test (chỉ dựng thẻ đang thấy) và integration test `exam_set_list_test.dart` (đo khung hình khi cuộn 200 bộ đề) chưa chạy được trên máy ảo; độ mượt thật cần máy thật, bản profile.
- [ ] [US-10](stories/US-10.md) Tạo và sửa thông tin bộ đề (2 giờ, Must)
  - Ghi chú (agent/us-10): form S03 dùng chung cho "Bộ đề mới" và "Sửa thông tin" (mục mới trong bảng ⋮). Lớp là ô chọn 6–12 vì `exam_set.grade` là số nguyên (ví dụ "10A1" trong user journey không lưu được, chưa đổi schema); Môn chọn từ danh sách môn THCS/THPT, giữ môn cũ nếu không có trong danh sách. "Kỳ kiểm tra" (US-19) và Tag (US-52) chưa có. Làm tròn "Không" lưu `rounding_step = 0`; điểm = đúng × tối đa ÷ số câu, làm tròn gần nhất (nửa lên) trong `lib/domain/scoring.dart`. Tính lại điểm dùng số câu theo bảng đáp án của từng mã đề, bỏ qua bài chưa có số câu đúng. Lưu bộ đề mới chuyển sang màn tạm câu hỏi (US-11 thay). Integration test chạy trên máy ảo emulator-5554 (debug): form, danh sách, dữ liệu bộ đề đều đạt. Cuộn 200 bộ đề (US-09-AC3) kiểm bằng hành vi (dựng lười, không lỗi khung); độ mượt thật còn nợ trên máy thật với bản profile.
- [ ] [US-11](stories/US-11.md) Soạn câu hỏi và 4 đáp án (4 giờ, Must)
  - Ghi chú (agent/us-11): màn S04 (`lib/features/question_editor/`), mở ngay sau khi lưu bộ đề mới; đường dẫn `/exam-sets/<id>/compose?q=<n>`. Mỗi câu lưu đủ 4 dòng đáp án A–D (ô trống lưu chuỗi rỗng); đáp án đúng là một chỉ số nên chọn đáp án khác tự bỏ đáp án cũ. Tự lưu 500 ms sau lần gõ cuối, lưu ngay khi app vào nền (`AppLifecycleListener`), khi rời màn hoặc chuyển câu; lưu lỗi thì chip "Chưa lưu được" (chạm để lưu lại) và không chuyển câu. "Câu hoàn chỉnh" tính trong `lib/domain/question_draft.dart` (`isQuestionComplete`). "Câu tiếp" trên câu mới để trống vẫn lưu một câu trống (chưa hoàn chỉnh) để giữ vị trí; rời màn từ câu mới chưa gõ gì thì không tạo câu. Thanh tiến độ: xanh hoàn chỉnh, cam chưa hoàn chỉnh (màu `review` đậm thay cho nền cam nhạt của mockup để dễ thấy), viền xanh dương câu đang mở; chạm được các câu đã lưu. Câu trùng so sánh sau khi bỏ khoảng trắng thừa, phân biệt hoa thường. Số câu N = max(số câu dự kiến, số câu đã có, câu đang mở); "Hoàn tất" ở câu cuối theo số câu dự kiến, về màn tạm danh sách câu hỏi (US-13). Bộ đề đã khoá mở chỉ đọc. "Thêm ảnh minh hoạ" (US-12) và "Tuỳ chọn trộn" (US-14) của mockup chưa làm. AC4: ô nhập nhiều dòng và xuống dòng được lưu nguyên; giữ xuống dòng khi in kiểm ở US-20 (chưa có PDF đề). Phím Enter của bàn phím ảo là "Tiếp" (chuyển ô) hay xuống dòng tuỳ bàn phím Android; dán văn bản nhiều dòng luôn giữ xuống dòng; cần chủ dự án thử trên máy thật.
- [ ] [US-12](stories/US-12.md) Ảnh minh họa cho câu hỏi và đáp án (2 giờ, Should)
  - Ghi chú (agent/us-12): nút "Thêm ảnh minh hoạ" dưới ô nội dung và nút ảnh trong mỗi dòng đáp án mở bảng trượt "Ảnh minh hoạ" (DS-07: Chụp ảnh, Chọn từ thư viện, Xoá ảnh); chạm ảnh nhỏ mở màn xem toàn màn hình có "Thay ảnh", "Xoá ảnh" (bộ đề đã khoá chỉ xem). Ảnh nén bằng package `image` trong isolate (`lib/core/images/illustration_codec.dart`): xoay theo EXIF, nền trong suốt thành trắng, cạnh dài ≤ 1600 px, JPEG hạ chất lượng 85→45 rồi thu nhỏ đến khi ≤ 500 KB. File ở `<application support>/question_images/<uuid>.jpg`, DB lưu đường dẫn tương đối. `QuestionImageStore.deleteUnused` chỉ xoá file không còn dòng nào (câu, đáp án, kho) trỏ tới, nên bộ đề nhân bản và câu kho dùng chung ảnh vẫn an toàn; xoá câu, bớt số câu, thay/xoá ảnh xoá file sau khi lưu; xoá bộ đề giữ file đến khi hết 5 giây hoàn tác; lúc mở app quét file mồ côi của lần chạy trước. Quyền: `image_picker` tự xin camera khi chạm "Chụp ảnh" (Android khai báo CAMERA, iOS thêm `NSCameraUsageDescription`); thư viện dùng photo picker không cần quyền; bị từ chối thì hộp thoại hướng dẫn và nút "Mở Cài đặt" (`permission_handler.openAppSettings`). Đáp án chỉ có ảnh tính là đã điền. Chưa có màn cắt ảnh (journey bước 2, không thuộc AC; cần thêm `image_cropper`), chờ chủ dự án quyết định. Xin quyền và camera thật cần thử trên máy thật.
- [ ] Cắt ảnh minh hoạ trước khi gắn vào câu hỏi hoặc đáp án (1 giờ, Should)
  - Bổ sung bước 2 trong hành trình của [US-12](stories/US-12.md), chưa làm ở PR #18. Chủ dự án quyết định ngày 2026-12-18: làm, thêm thư viện `image_cropper` (miễn phí, chạy trên máy).
  - Yêu cầu 1: chụp hoặc chọn ảnh xong thì mở màn cắt ảnh; "Xong" lưu ảnh đã cắt qua bộ nén hiện có (cạnh dài ≤ 1600 px, ≤ 500 KB), huỷ thì không đổi ảnh cũ.
  - Yêu cầu 2: "Thay ảnh" ở màn xem ảnh cũng đi qua bước cắt; bộ đề đã khoá không mở màn cắt.
  - Yêu cầu 3: chữ trên màn cắt là tiếng Việt từ l10n, màu theo theme; chạy được khi mất mạng.
  - Ghi chú (agent/task-f9200e0825): `image_cropper` 14.0.0 (uCrop 2.2.11 qua jitpack, compileSdk 36), `UCropActivity` khai báo trong `AndroidManifest.xml`. Lớp `IllustrationCropper` (`lib/core/images/illustration_cropper.dart`) mở màn cắt sau khi chụp/chọn ảnh, trước bộ nén; huỷ thì không lưu gì và giữ ảnh cũ; tệp tạm trong thư mục cache bị xoá ngay sau khi cắt. Tiêu đề "Cắt ảnh", nút "Xong"/"Huỷ" (iOS) từ l10n, màu từ `ColorScheme`. Ẩn thanh điều khiển dưới của uCrop và nút chọn tỉ lệ của iOS vì nhãn của chúng là tiếng Anh cố định; khung cắt kéo tự do, không xoay ảnh. Nhãn trợ năng của nút ✓ trên Android vẫn là "Crop" (tài nguyên uCrop). Kiểm trên máy ảo API 36: màn uCrop mở, ✓ trả ảnh đã cắt, quay lại trả về huỷ. Chưa build iOS: nợ iOS; chưa thử trên máy thật.
- [ ] [US-13](stories/US-13.md) Quản lý danh sách câu hỏi (2 giờ, Must)
  - Ghi chú (agent/us-13): màn S05 (`lib/features/question_list/`) thay màn tạm; chạm thẻ bộ đề, "Hoàn tất" và nút danh sách của S04 đều mở màn này ("Hoàn tất" dùng `go` nên ngăn xếp luôn là danh sách bộ đề → danh sách câu). Kéo thả bằng tay nắm hoặc nhấn giữ dòng, lưu ngay bằng `moveQuestion` (một transaction). Vuốt trái xoá luôn (không có bước nút "Xoá" đỏ chờ chạm như journey 3) kèm "Đã xoá câu n · Hoàn tác" 5 giây; Hoàn tác chèn lại đúng id và vị trí; ảnh minh hoạ chỉ xoá khi hết thời gian hoàn tác (`discardDeletedQuestion`, kiểm tra còn dòng nào dùng). Repository chặn thêm câu khi đã đủ Số câu và chặn mọi thay đổi câu (thêm, xoá, kéo, hoàn tác) ở bộ đề đã khoá. "Thêm câu" mở thẳng màn soạn câu tiếp theo; bảng trượt "Thêm câu hỏi" (DS-07: chọn từ kho, dán nhiều câu) và nút "Dán nhiều câu" để story sau. "Trộn đề" chỉ bật khi đủ Số câu và mọi câu hoàn chỉnh; khi tắt, chạm vẫn báo lý do kèm "Đi tới câu n"; khi bật hiện thông báo "sắp có" đến M3. Tab "Mã đề", "Kết quả" là màn sắp có. Nhân bản từng câu (mô tả story, không thuộc AC) chưa làm. Bộ đề đã khoá: nhãn "Đã khoá", chỉ xem, nút "Nhân bản để sửa" tạo bản sao nháp và mở danh sách của bản sao. Màn có `ScaffoldMessenger` riêng để snackbar nằm trên thanh nút (snackbar của app shell che mất nút); hệ quả: rời màn khi snackbar "Hoàn tác" còn hiện thì ảnh của câu đã xoá chờ lượt quét file mồ côi lúc mở app lần sau. Integration test `question_list_test.dart` đạt trên máy ảo emulator-5554 (debug).
- [ ] [US-14](stories/US-14.md) Giữ vị trí câu và khóa thứ tự đáp án (1 giờ, Must)
  - Ghi chú (agent/us-14): `schemaVersion = 4` thêm `question.keep_position` và `question.option_lock_hint_done` (mặc định tắt, migration v3 → v4 có test); hai cờ đi qua `updateQuestion` nên bộ đề đã khoá chặn ở repository, nhân bản và hoàn tác xoá giữ cờ. Màn S04 có thẻ "Tuỳ chọn trộn" với hai công tắc. Gợi ý vàng hiện khi một đáp án chứa cụm trong `lib/domain/option_lock_phrases.dart` (`#` là một chữ A–D, khớp nguyên từ, không phân biệt hoa thường và khoảng trắng); lúc gợi ý hiện ra đã lưu là "đã gợi ý" nên "Bỏ qua", chuyển câu hay mở lại đều không hiện lại. AC1 phần "thuật toán trộn tôn trọng": `packages/shuffler` chưa có (US-16); US-16 đọc `Question.keepPosition` và `Question.lockOptionOrder` và kiểm bằng property test. Chưa chuẩn hoá Unicode NFC khi so cụm từ. Danh sách câu hỏi giữ chip "Khoá thứ tự đáp án" từ US-13; mockup S05 không có nhãn cho "giữ vị trí".

### M3 · Trộn đề (tuần 4, 17 giờ)

- [ ] [US-15](stories/US-15.md) Dán nhanh khối văn bản để tạo nhiều câu (4 giờ, Should)
- [ ] [US-16](stories/US-16.md) Thư viện trộn đề và unit test (6 giờ, Must)
  - Ghi chú (agent/us-16): `packages/shuffler` có `generateVariants(examSet, count, startCode, {baseSeed})`, `buildVariant`, `similarity`. Đầu vào là `ShuffleExamSet` chỉ chứa chỉ số (đáp án đúng gốc, `keepPosition`, `lockOptionOrder`); US-17 chuyển từ `Question` theo thứ tự `position`. PRNG Mulberry32 viết trong package (không dùng `Random` của SDK); seed mỗi mã suy từ `baseSeed`, mã và lần thử, lưu vào kết quả; `baseSeed` mặc định 0 nên US-17 phải truyền seed ngẫu nhiên. Độ giống = tỉ lệ vị trí cùng câu hoặc cùng chữ đáp án (theo kế hoạch), ngưỡng 35%, thử tối đa 50 lần; mã nào vẫn vượt ngưỡng vào một cảnh báo `LOW_DIVERSITY` (danh sách mã, mức trùng cao nhất). Câu khoá thứ tự đáp án giữ chữ của nó và được trừ khỏi hạn mức trước khi chia chữ; khi các câu khoá tự tạo chuỗi dài thì giữ bản có chuỗi ngắn nhất. Đề 40 câu × 24 mã cảnh báo khoảng 1% seed. US-14-AC1 phần trộn đã có property test. Demo: `cd packages/shuffler && dart run tool/shuffle_demo.dart --questions 40 --variants 8 --seed 1`.
- [ ] [US-17](stories/US-17.md) Sinh mã đề và khóa bộ đề (4 giờ, Must)
  - Ghi chú (agent/us-17): `lib/domain/variant_plan.dart` chuyển câu hỏi (theo `position`) sang `packages/shuffler` và lập kế hoạch trước khi lưu; `VariantRepository.planVariants` lấy seed gốc ngẫu nhiên (`Random.secure`), `saveVariants` lưu `seed`, `question_order` (vị trí gốc), `option_orders`, `answer_key`, `content_hash` (SHA-256 nội dung câu, đáp án, ảnh và hai cờ trộn) rồi chuyển bộ đề sang `locked` trong một transaction; bộ đề đổi nội dung sau khi lập kế hoạch thì không lưu. Mã đề 100–999, không trùng (kiểm ở domain và repository). Bảng S08 (số mã 1–24, mã bắt đầu, hai công tắc: tắt thì mọi câu giữ vị trí hoặc giữ A–D); cảnh báo LOW_DIVERSITY hiện trước khi lưu, "Sửa lại" mở lại bảng với số mã gợi ý (số mã trước mã đầu tiên bị giống). Hộp thoại khoá chỉ hiện ở lần trộn đầu; chưa có ô "Không hỏi lại lần sau" (chưa có nơi lưu cờ giao diện). Tab "Mã đề" tạm liệt kê mã và phân bố A/B/C/D, nút "Thêm mã đề" tiếp sau mã lớn nhất (chỉ so độ giống trong đợt mới); S09 đầy đủ làm ở US-18. "Trộn lại toàn bộ" trong ⋮: hỏi trước, cảnh báo PDF đã xuất không dùng được, bị mờ kèm "Đã có N bài được chấm" và bị chặn ở repository khi có bài chấm. Không có thanh tiến trình riêng vì trộn chạy dưới 1 giây (đo trong US-16). Thẻ bộ đề đã trộn hiện biểu tượng khoá.
- [ ] [US-18](stories/US-18.md) Xem trước mã đề và bảng đáp án (3 giờ, Must)
  - Ghi chú (agent/us-18): `lib/domain/variant_preview.dart` dựng xem trước và bảng đáp án chỉ từ `question_order`, `option_orders`, `answer_key` đã lưu; dữ liệu lưu không khớp câu hỏi thì báo lỗi `VariantMismatch`, không đoán. Tab Mã đề (S09): phân đoạn Danh sách mã/Bảng đáp án, dải khoá kèm "Nhân bản để sửa", nút "Thêm mã đề" chuyển từ thanh dưới vào đầu danh sách như mockup, thẻ 2 cột (1 cột khi màn hẹp hoặc chữ lớn), dòng tóm tắt cặp mã giống nhất theo cùng thước đo của shuffler (ngưỡng 35% → "Mức tốt"/"Mức cao"). Chưa có nút "Xuất PDF" (US-20) và nút "Xem PDF" ở S10. Bảng đáp án (S11): cột câu ghim trái, tối đa 6 mã vừa bề ngang ở 390 dp, nhiều hơn thì cuộn ngang. Chia sẻ: ảnh PNG khổ A4 200 dpi (dọc tới 12 mã, ngang khi nhiều hơn; cột ≥ 8 mm, chữ đáp án 14 pt, chữ khác ≥ 10 pt; quá số hàng một trang thì chia đều nhiều trang), chia sẻ qua `share_plus` (thêm mới vì `printing` chỉ chia sẻ PDF). Xem trước (S10): route `/exam-sets/:id/variants/:code`, vuốt hoặc mũi tên chuyển mã, công tắc "Hiện câu gốc" hiện chip "Câu N gốc". Chưa có integration test riêng; in thử ảnh trên giấy A4 là việc của chủ dự án.

### M4 · Xuất PDF (tuần 5, 17 giờ)

- [ ] [US-19](stories/US-19.md) Thông tin đầu đề trong Cài đặt (2 giờ, Should)
- [ ] [US-20](stories/US-20.md) Dựng PDF đề thi theo mã đề (8 giờ, Must)
  - Ghi chú (agent/us-20): `lib/core/pdf/exam_paper_pdf.dart` dựng đề A4 bằng `pw.MultiPage` trong isolate (`renderExamPaperInIsolate`); nội dung lấy qua `previewVariant` từ `question_order`/`option_orders` đã lưu (`lib/features/pdf/exam_paper_data.dart`), đầu đề dùng chung cách viết với xem trước T02 (`examHeaderLineText`). Câu ngắn hơn một trang là một khối không tách (đo chiều cao trước, sang trang mới nguyên câu); chỉ câu cao hơn một trang mới được chia theo dòng. Đáp án 4/2/1 cột theo bề rộng đo bằng metric font; đáp án có ảnh tối đa 2 cột, đáp án nhiều dòng 1 cột. "(Đề có N trang)" tính bằng lần dựng thứ hai. Ảnh câu hỏi căn giữa, rộng ≤ 60% vùng chữ. Font: Be Vietnam Pro + Noto Sans Math (OFL, thêm mới) làm font dự phòng vì Be Vietnam Pro thiếu ∞, π, √, ∈…; ≤ ≥ ° ² ½ có sẵn. Màn xem PDF: nút "Xem PDF" trên app bar S10 → `/exam-sets/:id/variants/:code/pdf`, chọn cỡ chữ 11/12/13 pt (mặc định 12). Ảnh minh hoạ thiếu tệp thì báo lỗi, không in thiếu. Nút "Xuất PDF" ở S09 (bảng S12) thuộc US-21. Golden: chữ từng trang của đề mẫu 40 câu ở 3 cỡ chữ (`test/golden/exam_paper_q40_*.json`), raster 150 dpi bằng pdfium chạy trên máy ảo (`integration_test/exam_paper_pdf_test.dart`). AC3 (< 3 giây trên máy tầm trung) đo trên máy dev và máy ảo; đo trên máy thật tầm trung là việc của chủ dự án.
- [ ] [US-21](stories/US-21.md) Xuất, chia sẻ và in gói PDF (4 giờ, Must)
  - Ghi chú (agent/us-21): nút "Xuất PDF" cạnh "Thêm mã đề" ở S09 mở bảng S12 (`lib/features/pdf/export/export_sheet.dart`): chọn mã (mặc định tất cả), 3 kiểu xuất, "Số bản mỗi mã" (1–200) và "Xếp xen kẽ" chỉ hiện dưới "Gộp để in", "Kèm file đáp án" bật sẵn. "Tạo file PDF" mở S13 (`/exam-sets/:id/export`, lựa chọn đi qua `extra`): thanh tiến trình "Đang tạo n/N mã…", rồi danh sách file, lưu ý in 100%, "In ngay" (chỉ file cho học sinh, lần lượt từng file), "Chia sẻ" (mọi file, `share_plus`), "Lưu vào máy" (Android 10+: MediaStore vào Download qua kênh `vn.bode1001/downloads` trong `MainActivity.kt`; iOS và Android cũ hơn mở bảng chia sẻ, có "Lưu vào Tệp"). Dựng gói trong isolate (`lib/core/pdf/exam_package_pdf.dart`): mỗi mã dàn trang một lần, các bản sau dùng chung nội dung trang (6 mã × 10 bản × 40 câu ≈ 240 KB, dưới 1 giây trên máy dev); phiếu vẽ từ `SheetLayout`, QR `1001|v1|short_id|mã|số câu|checksum`. "Chỉ phiếu trả lời" là một file, mỗi mã một phiếu (in nhiều bản bằng hộp thoại in). File đáp án: bảng câu × mã, 8 mã mỗi bảng. Tên file bỏ dấu, ghép chữ hoa đầu từ: `KiemTra15Phut_Toan_Lop10_ma101.pdf`, `_gop_in`, `_phieu_tra_loi`, `_dap_an` (khác ví dụ `KT15p` của story vì không có quy tắc viết tắt). File nằm trong `cache/exports`, xoá khi xuất lần mới hoặc rời S13. AC4: cột `exam_set.published_at` (schema v6) ghi lần xuất đầu; "Trộn lại toàn bộ" khi đã phát hành đổi tiêu đề "Đề đã phát hành. Trộn lại toàn bộ?" và nêu ngày xuất; trộn lại xoá cờ, "Thêm mã đề" giữ cờ. Sửa kèm: chân trang "Trang x/y" của đề khi nhiều mã chung một tài liệu đếm lại từ 1. Integration test `integration_test/export_pdf_test.dart` trên máy ảo: dựng 6 × 10 × 40 dưới 20 giây, QR các phiếu đọc lại bằng pdfium + OpenCV đúng thứ tự xen kẽ, lưu vào Download. Đo AC3 trên máy tầm trung, in thử và mở bảng in/chia sẻ thật trên máy thật là việc của chủ dự án.
- [ ] [US-22](stories/US-22.md) In thử thực tế và chỉnh bố cục (3 giờ, Must)

### M5 · Chấm bằng camera (tuần 6–7, 38 giờ)

- [ ] [US-23](stories/US-23.md) Màn hình camera chấm bài (8 giờ, Must)
- [ ] [US-24](stories/US-24.md) Pipeline OMR bản production (10 giờ, Must)
- [ ] [US-25](stories/US-25.md) Hiển thị kết quả và lưu bài làm (5 giờ, Must)
- [ ] [US-26](stories/US-26.md) Danh sách bài đã chấm (3 giờ, Must)
- [ ] [US-27](stories/US-27.md) Xem lại và sửa tay bài làm (5 giờ, Must)
- [ ] [US-28](stories/US-28.md) Sửa đáp án đúng và chấm lại (3 giờ, Should)
- [ ] [US-29](stories/US-29.md) Xuất điểm ra Excel/CSV (2 giờ, Must)
- [ ] [US-30](stories/US-30.md) Chấm từ ảnh trong thư viện (2 giờ, Could)

### M6 · Hiệu chỉnh độ chính xác (tuần 8, 17 giờ)

- [ ] [US-31](stories/US-31.md) Hiệu chỉnh OMR và Gate 2 (10 giờ, Must)
  - Gate 2: ≥ 99,5% ô đọc đúng và 0 lỗi im lặng. Chưa đạt thì không phát hành.
- [ ] [US-32](stories/US-32.md) Sao lưu và khôi phục dữ liệu (4 giờ, Should)
- [ ] [US-33](stories/US-33.md) Onboarding và bộ đề mẫu (3 giờ, Should)

### M7 · Phát hành (tuần 9–10, 28 giờ)

- [ ] [US-34](stories/US-34.md) Màn hình Cài đặt hoàn chỉnh (2 giờ, Should)
- [ ] [US-35](stories/US-35.md) Báo lỗi crash và nhật ký (2 giờ, Should)
- [ ] [US-36](stories/US-36.md) Chuẩn bị phát hành lên store (8 giờ, Must)
  - Trước phát hành: đo Gate 1 (hoãn từ US-06 theo quyết định chủ dự án 2026-12-16, `docs/gates.md`) trên 30 ảnh thật; chưa đạt thì không phát hành.
- [ ] [US-37](stories/US-37.md) Beta với giáo viên và xử lý phản hồi (16 giờ, Must)

## Phase 2 · sau MVP (93 giờ)

- [ ] [US-46](stories/US-46.md) Quản lý nhóm tag và tag (5 giờ, Must)
- [ ] [US-47](stories/US-47.md) Bộ chọn tag (component dùng chung) (3 giờ, Must)
- [ ] [US-48](stories/US-48.md) Kho câu hỏi: danh sách, tìm, lọc, sắp xếp, nhóm (6 giờ, Must)
- [ ] [US-49](stories/US-49.md) Soạn và sửa câu hỏi trong kho (4 giờ, Must)
- [ ] [US-50](stories/US-50.md) Thêm câu hỏi từ kho vào bộ đề (5 giờ, Must)
- [ ] [US-51](stories/US-51.md) Lưu câu hỏi từ bộ đề vào kho (3 giờ, Must)
- [ ] [US-52](stories/US-52.md) Gắn tag bộ đề; lọc, sắp xếp, nhóm danh sách bộ đề (5 giờ, Must)
- [ ] [US-38](stories/US-38.md) Nhập câu hỏi từ file Word (16 giờ, Must)
- [ ] [US-39](stories/US-39.md) Công thức Toán (LaTeX) (16 giờ, Must)
- [ ] [US-40](stories/US-40.md) Nhóm câu hỏi dùng chung đoạn dẫn (6 giờ, Should)
- [ ] [US-41](stories/US-41.md) Lớp học và danh sách học sinh (8 giờ, Should)
- [ ] [US-42](stories/US-42.md) Thống kê bài kiểm tra (6 giờ, Should)
- [ ] [US-43](stories/US-43.md) Gói Pro và giới hạn bản miễn phí (8 giờ, Must)
- [ ] [US-44](stories/US-44.md) In phiếu trả lời trống hàng loạt (2 giờ, Could)

## Phase 3 · epic chưa chia story

Các epic này sẽ được chia thành ticket chi tiết sau khi có số liệu bán hàng và phản hồi từ phase 2.

| Epic | Nội dung chính | Ghi chú kỹ thuật |
| --- | --- | --- |
| Câu Đúng/Sai 4 ý | Mỗi câu có 4 ý, học sinh tô Đ/S từng ý; chấm theo thang điểm số ý đúng của [Quyết định 764/QĐ-BGDĐT](https://luatvietnam.vn/tin-van-ban-moi/ban-hanh-cau-truc-de-thi-tot-nghiep-thpt-tu-2025-186-97053-article.html) (ví dụ đúng 1 ý được 0,1 điểm, 2 ý được 0,25 điểm) | Cần SheetLayout v2 có vùng phần II; trộn được thứ tự ý a–d |
| Câu trả lời ngắn | Học sinh tô đáp số gồm dấu trừ, dấu phẩy và chữ số | Lưới tô theo cột ký tự; giáo viên khai báo các cách viết đáp số được chấp nhận |
| Đề 3 phần theo khung của Bộ | Một bộ đề gồm phần I (ABCD), phần II (Đúng/Sai), phần III (trả lời ngắn); trộn riêng trong từng phần | Xây trên hai epic trên; PDF đề và phiếu theo mẫu 3 phần |
| Rút đề theo ma trận | Tự rút đề từ kho câu hỏi theo ma trận tag, ví dụ 4 câu Nhận biết Chương 1 + 2 câu Vận dụng Chương 2 | Dựa trên kho câu hỏi và tag (US-45 → US-52); không cần đổi cấu trúc dữ liệu |
| Đồng bộ đám mây | Đăng nhập, tự sao lưu, dùng trên nhiều máy | Cần backend; gắn với gói năm |
| Chia sẻ bộ đề | Gửi bộ đề cho đồng nghiệp qua file hoặc link, nhập vào máy họ | File định dạng riêng dựa trên định dạng sao lưu US-32 |

## Câu hỏi mở

Các quyết định dưới đây đã có đề xuất trong kế hoạch. Chủ dự án xác nhận hoặc đổi trước khi làm story liên quan.

Năm quyết định dưới đây ảnh hưởng đến mô hình dữ liệu và bố cục phiếu, nên chốt trước để không phải làm lại.

| # | Câu hỏi | Đề xuất |
| --- | --- | --- |
| 1 | Chỉ hỗ trợ câu 4 đáp án, hay cả định dạng thi mới? | MVP chỉ ABCD; thiết kế dữ liệu theo "loại câu hỏi" để phase 3 thêm Đúng/Sai và trả lời ngắn |
| 2 | Câu hỏi có công thức, hình ảnh không? | MVP: chữ + 1 ảnh/câu; công thức Toán/Lý (LaTeX) để phase 2 |
| 3 | Giáo viên nhập câu hỏi bằng gì? | MVP gõ trên app; phase 2 nhập từ file Word/văn bản theo cú pháp quy ước |
| 4 | Cách tính điểm? | Điểm/câu = điểm tối đa ÷ số câu; cho chọn làm tròn 0,25 / 0,1 / không làm tròn |
| 5 | Đánh số mã đề thế nào? | Theo thói quen trường VN: 3 chữ số (101, 102…); tối đa 24 mã/bộ đề ở MVP |

Về quyết định 1: từ năm 2025, đề thi tốt nghiệp THPT các môn trắc nghiệm có tới ba dạng câu hỏi là nhiều lựa chọn, Đúng/Sai và trả lời ngắn ([Tuyển Sinh Số](https://tuyensinhso.vn/?p=339748)). Ví dụ môn Toán gồm 12 câu chọn đáp án, 4 câu Đúng/Sai, 6 câu trả lời ngắn ([Hocmai](https://huongnghiep.hocmai.vn/?p=23161)). Trường THPT sẽ dần ra đề kiểm tra theo khung này, nên đây là tính năng quyết định bán được cho giáo viên cấp 3 hay không. Giáo viên THCS và các bài kiểm tra 15 phút vẫn dùng ABCD thuần, đủ để ra mắt MVP.

Về quyết định 3: giáo viên thường đã có sẵn câu hỏi trong Word. Gõ 40 câu × 5 ô nhập trên điện thoại rất mệt, nên tính năng nhập file là ưu tiên số 1 của phase 2.

- Thêm câu từ kho vào đề là sao chép, không tham chiếu (US-45).
- Lọc theo tag: cùng nhóm là "một trong", khác nhóm là "tất cả" (US-48).
- Giá gói Pro: đang để `[GIÁ BÁN]` trong mockup T04 (US-43).
