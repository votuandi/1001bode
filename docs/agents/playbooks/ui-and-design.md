# Giao diện và thiết kế

Mục tiêu: màn hình trông như app Material 3 được làm kỹ, đúng thương hiệu 1001 bộ đề (trắng, xanh dương cho thao tác, vàng cho hành động đặc trưng và điểm số), dễ dùng với giáo viên mọi lứa tuổi, không mang dấu hiệu "AI làm".

## 1. Đọc gì

Tệp `design/mockups/*.html` mà story trỏ tới, `design/tokens.json`, mục tương ứng trong `design/README.md`. Mockup quyết định bố cục, thứ bậc nội dung, chuỗi, màu và chữ. Mockup không quyết định cách dựng control native.

## 2. Token thành theme

US-07 sinh theme từ `design/tokens.json` một lần; màn hình chỉ đọc theme.

| Token | Thành |
| --- | --- |
| `color` | `ColorScheme` (primary xanh dương, secondary/tertiary vàng, surface trắng) và `ThemeExtension<AppColors>` cho màu vai trò không có trong `ColorScheme` (đúng, sai, cần xem lại, điểm) |
| `tagColor` | `ThemeExtension<TagColors>`, chọn theo chỉ số màu của nhóm tag |
| `font`, `type` | `TextTheme` với Be Vietnam Pro (font đóng gói trong `assets/fonts/`, không tải lúc chạy) |
| `radius`, `space`, `size` | `ThemeExtension<AppSpacing>`, hằng số trong một tệp; nút cao tối thiểu 48 |

Đặt tên màu theo vai trò (`primary`, `scoreHighlight`), không theo giá trị (`blue`). Không `Color(0x…)` hay `fontSize:` trong `lib/features/`.

## 3. Chuyển mockup thành widget

| Trong mockup | Dựng bằng |
| --- | --- |
| Thanh tab dưới (Bộ đề, Chấm bài, Kho câu hỏi, Cài đặt) | `NavigationBar` trong `StatefulShellRoute.indexedStack` của go_router (skill `flutter-setup-declarative-routing`) |
| Tiêu đề, nút quay lại | `AppBar` / `SliverAppBar`; giữ nút Back của Android và vuốt quay lại của iOS |
| Nút chính, phụ, viền, chữ | `FilledButton`, `FilledButton.tonal`, `OutlinedButton`, `TextButton`; nút vàng là biến thể của theme, không tự vẽ |
| Ô nhập, ô tìm | `TextField`/`TextFormField` với `InputDecorationTheme`; `SearchBar` cho tìm |
| Thanh phân đoạn, chip lọc, chip tag | `SegmentedButton`, `FilterChip`, `InputChip` |
| Bảng trượt, menu | `showModalBottomSheet` (có tay nắm), `MenuAnchor`/`PopupMenuButton` |
| Dialog xác nhận (DS-06) | `showDialog` với `AlertDialog`; hành động nguy hiểm dùng màu error của theme |
| Thông báo ngắn | `SnackBar` (có nút Hoàn tác khi xoá) |
| Biểu tượng nét | `Icons` Material Symbols bản outlined; một họ biểu tượng |
| Camera chấm bài (C01) | `CameraPreview` với lớp phủ khung phiếu vẽ bằng `CustomPainter` theo SheetLayout |

## 4. Dấu hiệu "AI làm" phải tránh

- Mỗi dòng một thẻ, thẻ lồng thẻ. Gom dòng liên quan vào một `Card`, ngăn bằng `Divider` mảnh.
- Viền xám quanh mọi khối; bóng đổ nặng. Dùng khoảng cách và màu bề mặt (`surfaceContainer*`).
- Cùng một khoảng cách ở mọi nơi. Khoảng cách dòng nhỏ hơn khoảng cách nhóm, nhỏ hơn khoảng cách mục.
- Hiệu ứng ở mọi thao tác. Chuyển động chỉ dành cho lúc hiếm (trộn xong, chấm xong).
- Emoji làm biểu tượng, gradient trang trí, dialog tự vẽ bằng `Stack`.
- Bàn phím che ô đang nhập (soạn câu hỏi US-11 có 5 ô liên tiếp): dùng `Scaffold` có `resizeToAvoidBottomInset`, cuộn tới ô đang focus.
- Vòng xoay toàn màn hình cho việc nhanh. Việc dài (trộn nhiều mã, dựng PDF) có tiến độ thật.

## 5. Trạng thái phải có

Mỗi màn có trạng thái rỗng (kèm một hành động), đang tải, lỗi (kèm cách thử lại), và trạng thái dữ liệu thật. Màn chấm có thêm: không thấy phiếu, thấy phiếu nhưng mờ, QR không thuộc bộ đề, "cần xem lại".

## 6. Kiểm tra

- Widget test cho từng trạng thái và chuỗi hiển thị (skill `flutter-add-widget-test`); test bố cục với `textScaler` 2.0 và màn hẹp 320 dp.
- Chữ dài (tên bài kiểm tra 80 ký tự, câu hỏi nhiều dòng), cỡ chữ hệ thống lớn nhất, màn hình hẹp. Lỗi tràn theo skill `flutter-fix-layout-issues`.
- Vùng chạm tối thiểu 48 dp. Đúng/sai/cần xem lại phân biệt bằng biểu tượng và chữ, không chỉ bằng màu. `Semantics` cho nút chỉ có biểu tượng.
- Bàn phím, nút Xong, chuyển ô, nút Back của Android.
- Xem nhanh widget trong IDE bằng skill `flutter-add-widget-preview` khi cần; khi app đang chạy, hot reload qua Dart MCP (rule `flutter-hot-reload`).
- Luồng chính chạy trên máy ảo bằng `scripts/agents/android.py integration` theo `docs/agents/verification.md`. Không chụp ảnh làm bằng chứng; chủ dự án so giao diện với mockup bằng mắt.
- Dùng danh sách "Definition of done, per screen" của `appllama-app-design-skill` làm lượt soát cuối. Skill đó không cho phép thiết kế lại màn đã duyệt.

## 7. Giới hạn

Sửa lỗi AC, trợ năng và chức năng trước, rồi mới đến lệch hình ảnh. Ghi phần trau chuốt chưa làm vào PR. Không lặp vô hạn để đạt hoàn hảo sau khi các kiểm tra đã đạt.
