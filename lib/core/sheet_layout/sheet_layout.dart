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
        PartTitle,
        SheetLayout,
        SheetLayoutErrorKind,
        SheetLayoutException,
        SheetPart,
        SheetPartCounts,
        SheetQrErrorKind,
        SheetQrPayload,
        SheetQrPayloadException,
        SheetV1,
        SheetV2,
        ShortAnswerBlock,
        ShortAnswerBubble,
        SymbolLabel,
        TrueFalseBlock,
        TrueFalseBubble,
        layoutFor,
        layoutForParts,
        sheetQrChecksum,
        verifySheetQrChecksum;
