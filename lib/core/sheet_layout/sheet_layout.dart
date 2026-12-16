/// SheetLayout: nguồn toạ độ duy nhất của phiếu trả lời (US-03).
///
/// Mã nguồn nằm trong `packages/omr` (thuần Dart) để bộ chấm dùng chung mà
/// không phụ thuộc Flutter; app import qua tệp này.
library;

export 'package:omr/omr.dart'
    show
        AnswerBlock,
        AnswerBubble,
        ArucoDict4x4,
        Bubble,
        DigitBubble,
        DigitGrid,
        LayoutComponent,
        MarkerCorner,
        MarkerSpec,
        MmPoint,
        MmRect,
        SheetLayout,
        SheetLayoutErrorKind,
        SheetLayoutException,
        SheetQrErrorKind,
        SheetQrPayload,
        SheetQrPayloadException,
        SheetV1,
        layoutFor,
        sheetQrChecksum,
        verifySheetQrChecksum;
