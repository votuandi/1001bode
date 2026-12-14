---
trigger: glob
globs: "**/*.dart"
description: "Dart/Flutter conventions that are easy to forget in 1001 bộ đề."
---

# Mã Dart của 1001 bộ đề

- Chuỗi hiển thị lấy từ `AppLocalizations` (`lib/l10n/app_vi.arb`), tiếng Việt có dấu đầy đủ; không viết cứng trong widget.
- Màu, chữ, bo góc, khoảng cách lấy từ `Theme.of(context)` và các `ThemeExtension` sinh từ `design/tokens.json`; không `Color(0x…)` hay `fontSize:` trong `lib/features/`.
- Toạ độ phiếu chỉ đến từ `SheetLayout` (`lib/core/sheet_layout/`).
- `packages/shuffler` và `packages/omr` không import `package:flutter`.
- OpenCV và dựng PDF lớn chạy ngoài isolate UI (`Isolate.run`/`compute`).
- Bộ chấm không chắc thì trả "cần xem lại", không đoán.
- Riverpod là lớp trạng thái duy nhất; Drift là nơi lưu dữ liệu nghiệp vụ duy nhất.
- Đổi bảng Drift, model sinh mã hay `.arb` thì chạy lại sinh mã và commit kết quả. Chạy `dart format` trước khi commit.
