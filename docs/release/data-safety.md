# Khai báo dữ liệu cho store

Câu trả lời đề xuất cho Google Play **Data safety** và Apple **App Privacy** (nutrition
label), khớp với [chính sách quyền riêng tư](privacy-policy.md) và mã hiện tại
(US-35 báo lỗi Sentry, quy tắc 7 trong `AGENTS.md`). Chủ dự án nhập vào console; mỗi khi
thêm thư viện gửi dữ liệu ra ngoài máy thì sửa tệp này, chính sách và câu trả lời trên
store cùng lúc.

## Google Play – Data safety

| Câu hỏi | Trả lời |
| --- | --- |
| App có thu thập hoặc chia sẻ dữ liệu người dùng thuộc các loại bắt buộc khai báo không? | Có (chỉ báo lỗi) |
| Mọi dữ liệu thu thập đều được mã hoá khi truyền? | Có (HTTPS tới Sentry) |
| Người dùng có thể yêu cầu xoá dữ liệu? | Có: báo cáo lỗi không gắn danh tính và tự xoá sau thời hạn lưu; tắt được trong Cài đặt. Dữ liệu trên máy xoá khi gỡ app |
| App dành cho trẻ em (Families)? | Không, đối tượng là giáo viên (18+) |

Loại dữ liệu khai báo:

| Loại | Thu thập | Chia sẻ | Bắt buộc hay tuỳ chọn | Mục đích |
| --- | --- | --- | --- | --- |
| App info and performance › Crash logs | Có | Không (Sentry là bên xử lý thay mặt nhà phát triển) | Tuỳ chọn (công tắc "Gửi báo lỗi tự động", bật mặc định) | **Analytics** (Google xếp "theo dõi sức khoẻ app, chẩn đoán và sửa lỗi, crash" vào mục này); chủ dự án đối chiếu định nghĩa trong console khi nhập |
| App info and performance › Diagnostics | Có (kiểu máy, hệ điều hành, phiên bản app đi kèm báo lỗi) | Không | Tuỳ chọn | Như trên |
| Device or other IDs | Không | Không | – | Sentry không gửi mã quảng cáo; `sendDefaultPii = false` |

Không khai báo: vị trí, thông tin cá nhân, tài chính, sức khoẻ, tin nhắn, ảnh và video,
tệp và tài liệu, danh bạ, lịch, hoạt động trong app, lịch sử duyệt web. Ảnh phiếu, câu
hỏi, SBD, điểm chỉ xử lý trên máy (Google không tính dữ liệu chỉ xử lý trên thiết bị là
"thu thập"). Email góp ý do người dùng tự gửi qua ứng dụng email của họ, không qua app.

## Apple – App Privacy

- Data Used to Track You: **không có**.
- Data Linked to You: **không có**.
- Data Not Linked to You: **Diagnostics › Crash Data** và **Diagnostics › Other
  Diagnostic Data** (kiểu máy, hệ điều hành, phiên bản app), mục đích **App
  Functionality**.
- Không khai báo Contact Info, User Content (ảnh phiếu, câu hỏi chỉ ở trên máy),
  Identifiers, Usage Data.

Trong Sentry, chủ dự án bật **Prevent Storing of IP Addresses** (Project Settings ›
Security & Privacy) để báo cáo không mang địa chỉ IP; nếu không bật, câu trả lời
"Not Linked to You" và chính sách cần xem lại.

## Chuỗi giải thích quyền

| Nền tảng | Khoá | Chuỗi |
| --- | --- | --- |
| iOS | `NSCameraUsageDescription` | Chụp phiếu trả lời để chấm điểm và chụp ảnh minh hoạ cho câu hỏi, đáp án. Ảnh chỉ lưu trên máy. |
| iOS | `NSPhotoLibraryUsageDescription` | Chọn ảnh minh hoạ cho câu hỏi, đáp án hoặc ảnh phiếu trả lời từ thư viện. |
| Android | `CAMERA` | Hỏi lúc chạy, khi bấm chụp (hộp thoại của hệ thống). Không cần quyền đọc bộ nhớ: chọn ảnh qua Photo Picker. |
| Android | `INTERNET` | Chỉ để gửi báo lỗi (Sentry); không cần khai báo với người dùng. |
| Android | `RECORD_AUDIO` | Gỡ khỏi bản build (`tools:node="remove"`): plugin camera khai báo để quay video, app chỉ chụp ảnh. |
| Android | `WRITE_EXTERNAL_STORAGE` (≤ Android 9) | Do plugin camera khai báo; app không dùng, không hỏi lúc chạy. |
