import 'dart:typed_data';

import '../sheet_layout/sheet_layout.dart';
import '../sheet_qr_payload.dart';
import 'fill_classifier.dart';
import 'part_reading.dart';

/// Mã lỗi khi không chấm được ảnh. Khi có lỗi, không trả kết quả câu nào.
enum ScanErrorCode {
  /// Không thấy đủ 4 marker góc (bị che, ra ngoài khung, quá xa).
  markerNotFound('MARKER_NOT_FOUND'),

  /// QR đọc được nhưng sai định dạng hoặc sai checksum; hoặc không đọc được
  /// QR mà lưới mã đề dự phòng cũng không đọc được.
  qrInvalid('QR_INVALID'),

  /// Phiếu dùng bố cục không hỗ trợ (phiên bản lạ, số câu ngoài giới hạn,
  /// marker không thuộc bộ ID của phiếu, QR và marker khác phiên bản), hoặc
  /// khác loại với bộ đề đang chấm.
  layoutUnknown('LAYOUT_UNKNOWN'),

  /// Ảnh mờ, không đủ nét để đo ô tô.
  imageTooBlurry('IMAGE_TOO_BLURRY'),

  /// Không giải mã được tệp ảnh.
  imageUnreadable('IMAGE_UNREADABLE'),

  /// QR hợp lệ nhưng thuộc bộ đề khác bộ đề đang chấm (US-24).
  wrongExamSet('WRONG_EXAM_SET'),

  /// Mã đề đọc được (từ QR hoặc lưới tô) không có trong bộ đề đang chấm.
  variantNotFound('VARIANT_NOT_FOUND'),

  /// Số câu trên phiếu khác số câu của mã đề trong CSDL: QR ghi số câu khác,
  /// hoặc (khi không có QR) có câu tô ngoài số câu của mã đề.
  questionCountMismatch('QUESTION_COUNT_MISMATCH');

  const ScanErrorCode(this.code);

  /// Mã dạng chuỗi ổn định, dùng trong log và giao diện.
  final String code;
}

/// Lý do một phiếu đọc được vẫn cần giáo viên xem lại.
enum ScanReviewReason {
  variantUnresolved,

  /// QR không đọc được, mã đề lấy từ lưới tô tay ("Đọc mã đề từ ô tô").
  variantFromGrid,

  /// Có câu hoặc ý sát ngưỡng (tẩy chưa sạch, tô mờ), hoặc đáp số phần III
  /// không đọc chắc được.
  answersNeedReview,

  /// SBD thiếu chữ số, mơ hồ hoặc bỏ trống ("SBD chưa đọc được").
  studentIdUnreadable,
}

/// Nguồn của mã đề trong kết quả.
enum VariantCodeSource { qr, grid }

/// Kết quả đọc một câu.
class QuestionReading {
  const QuestionReading({
    required this.question,
    required this.status,
    required this.choice,
    required this.fills,
  });

  /// Số câu, bắt đầu từ 1.
  final int question;
  final MarkStatus status;

  /// 0 = A … 3 = D khi [status] là [MarkStatus.marked].
  final int? choice;

  /// Độ tô từng ô A–D.
  final List<double> fills;

  String? get choiceLetter =>
      choice == null ? null : AnswerBubble.choiceLetters[choice!];

  Map<String, Object?> toJson() => {
    'question': question,
    'status': status.name,
    'choice': choiceLetter,
    'fills': fills,
  };
}

/// Độ tô đo được của một ô, kèm toạ độ trên ảnh đã nắn (để vẽ lên ảnh).
class BubbleReading {
  const BubbleReading({
    required this.bubble,
    required this.fill,
    required this.fillClass,
  });

  final Bubble bubble;
  final double fill;
  final FillClass fillClass;
}

/// Kết quả chấm một ảnh.
sealed class ScanResult {
  const ScanResult({required this.elapsedMs});

  /// Thời gian xử lý từ lúc nhận bytes tới lúc có kết quả.
  final int elapsedMs;
}

final class ScanFailure extends ScanResult {
  const ScanFailure({
    required this.error,
    required this.detail,
    required super.elapsedMs,
    this.missingMarkerIds = const [],
    this.foreignShortId,
  });

  final ScanErrorCode error;

  /// Mô tả kỹ thuật cho log dev; giao diện hiển thị theo [error].
  final String detail;

  /// ID marker không thấy khi [error] là [ScanErrorCode.markerNotFound].
  final List<int> missingMarkerIds;

  /// `short_id` trong QR khi [error] là [ScanErrorCode.wrongExamSet], để giao
  /// diện tra tên bộ đề của phiếu.
  final String? foreignShortId;

  @override
  String toString() => 'ScanFailure(${error.code}: $detail)';
}

final class ScanSuccess extends ScanResult {
  const ScanSuccess({
    required this.payload,
    required this.variantCode,
    required this.variantCodeSource,
    required this.layout,
    required this.questions,
    this.trueFalse = const [],
    this.shortAnswers = const [],
    required this.studentId,
    required this.variantCodeGrid,
    required this.bubbles,
    required this.threshold,
    required this.pxPerMm,
    required this.warpedWidth,
    required this.warpedHeight,
    required this.warpedImage,
    required super.elapsedMs,
  });

  /// Nội dung QR; `null` khi QR không đọc được và mã đề lấy từ lưới tô tay.
  final SheetQrPayload? payload;
  final String variantCode;
  final VariantCodeSource variantCodeSource;

  /// Bố cục dùng để đọc. Khi không có QR, đây là bố cục đủ câu nhất của
  /// phiên bản phiếu: phiên gọi phải cắt theo số câu của mã đề trong CSDL.
  final SheetLayout layout;

  /// Câu A–D: cả phiếu v1, phần I của phiếu 3 phần.
  final List<QuestionReading> questions;

  /// Phần II và III của phiếu 3 phần; rỗng ở phiếu v1.
  final List<TrueFalseReading> trueFalse;
  final List<ShortAnswerReading> shortAnswers;
  final DigitFieldReading studentId;
  final DigitFieldReading variantCodeGrid;

  /// Mọi ô đã đo (câu trả lời, SBD, mã đề).
  final List<BubbleReading> bubbles;
  final FillThreshold threshold;

  /// Tỉ lệ của ảnh đã nắn: 1 mm trên phiếu = [pxPerMm] px.
  final double pxPerMm;
  final int warpedWidth;
  final int warpedHeight;

  /// Ảnh xám đã nắn thẳng (JPEG), `null` khi không yêu cầu.
  final Uint8List? warpedImage;

  bool get questionCountFromQr => payload != null;

  /// Mọi lý do cần giáo viên xem lại; rỗng khi phiếu rõ ràng.
  Set<ScanReviewReason> get reviewReasons => {
    if (variantCode.isEmpty)
      ScanReviewReason.variantUnresolved
    else if (variantCodeSource == VariantCodeSource.grid &&
        payload?.isShared != true)
      ScanReviewReason.variantFromGrid,
    if (questions.any((q) => q.status == MarkStatus.needsReview) ||
        trueFalse.any(
          (q) => q.statements.any((s) => s.status == MarkStatus.needsReview),
        ) ||
        shortAnswers.any((q) => q.status == ShortAnswerStatus.needsReview))
      ScanReviewReason.answersNeedReview,
    if (studentId.status != DigitFieldStatus.complete)
      ScanReviewReason.studentIdUnreadable,
  };

  /// Có câu, SBD hoặc mã đề cần giáo viên xem lại.
  bool get needsReview => reviewReasons.isNotEmpty;

  /// Độ tô 4 ô A–D của từng câu A–D theo thứ tự câu, lưu vào `raw_marks`.
  List<List<double>> get rawMarks => [
    for (final q in questions) List<double>.unmodifiable(q.fills),
  ];

  /// Bản sao chỉ giữ số câu đầu của từng phần theo [counts] (bố cục, câu và
  /// ô đo). Toạ độ câu 1…n giống nhau ở mọi số câu của cùng phiên bản phiếu.
  ScanSuccess truncatedTo(SheetPartCounts counts) => _copy(
    layout.partCounts == null
        ? layoutFor(
            questionCount: counts.multipleChoice,
            version: layout.version,
          )
        : layoutForParts(counts),
    variantCode,
  );

  /// Keep the original marks for manual review, with no gradable code.
  ScanSuccess withoutVariant() => _copy(layout, '');

  ScanSuccess _copy(SheetLayout trimmed, String code) {
    final counts = trimmed.counts;
    final kept = {for (final b in trimmed.allBubbles) b.name};
    return ScanSuccess(
      payload: payload,
      variantCode: code,
      variantCodeSource: variantCodeSource,
      layout: trimmed,
      questions: questions.take(counts.multipleChoice).toList(growable: false),
      trueFalse: trueFalse.take(counts.trueFalse).toList(growable: false),
      shortAnswers: shortAnswers
          .take(counts.shortAnswer)
          .toList(growable: false),
      studentId: studentId,
      variantCodeGrid: variantCodeGrid,
      bubbles: bubbles
          .where((b) => kept.contains(b.bubble.name))
          .toList(growable: false),
      threshold: threshold,
      pxPerMm: pxPerMm,
      warpedWidth: warpedWidth,
      warpedHeight: warpedHeight,
      warpedImage: warpedImage,
      elapsedMs: elapsedMs,
    );
  }

  Map<String, Object?> toJson() => {
    'qr': payload?.encode(),
    'variantCode': variantCode,
    'variantCodeSource': variantCodeSource.name,
    'questionCount': layout.questionCount,
    'studentId': studentId.toJson(),
    'threshold': threshold.toJson(),
    'questions': [for (final q in questions) q.toJson()],
    if (layout.partCounts case final counts?) ...{
      'partCounts': counts.toJson(),
      'trueFalse': [for (final q in trueFalse) q.toJson()],
      'shortAnswers': [for (final q in shortAnswers) q.toJson()],
    },
    'elapsedMs': elapsedMs,
  };
}
