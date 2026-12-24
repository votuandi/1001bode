import 'package:omr/omr.dart';

import '../../l10n/app_localizations.dart';

/// Lỗi thiếu marker cho giáo viên: tên các góc phiếu không thấy, đúng cho
/// phiếu "4 đáp án" lẫn phiếu 3 phần (mỗi loại có bộ ID marker riêng).
String missingCornersMessage(AppLocalizations l10n, ScanFailure failure) {
  final missing = {
    for (final id in failure.missingMarkerIds) ?markerCornerOf(id),
  };
  return l10n.staticScanMarkerNotFound(
    [
      for (final corner in MarkerCorner.values)
        if (missing.contains(corner))
          switch (corner) {
            MarkerCorner.topLeft => l10n.staticScanCornerTopLeft,
            MarkerCorner.topRight => l10n.staticScanCornerTopRight,
            MarkerCorner.bottomRight => l10n.staticScanCornerBottomRight,
            MarkerCorner.bottomLeft => l10n.staticScanCornerBottomLeft,
          },
    ].join(', '),
  );
}
