import 'dart:typed_data';

import '../sheet_layout/sheet_constants.dart';
import '../sheet_layout/sheet_constants_v2.dart';
import '../sheet_layout/sheet_layout.dart';
import 'fill_classifier.dart';
import 'part_reading.dart';
import 'scan_image.dart';
import 'scan_result.dart';

/// Bộ đề đang chấm, đủ để kiểm một phiếu có thuộc bộ đề này không.
class ExamSetTarget {
  /// Bộ đề "4 đáp án" (phiếu v1).
  const ExamSetTarget({
    required this.shortId,
    required this.variantQuestionCounts,
  }) : variantPartCounts = null;

  /// Bộ đề 3 phần (phiếu v2).
  const ExamSetTarget.threeParts({
    required this.shortId,
    required Map<int, SheetPartCounts> this.variantPartCounts,
  }) : variantQuestionCounts = const {};

  /// `short_id` 6 ký tự của bộ đề, ghi trong QR.
  final String shortId;

  /// Mã đề (101, 102…) → số câu của mã đề đó, lấy từ CSDL. Rỗng ở bộ đề 3
  /// phần.
  final Map<int, int> variantQuestionCounts;

  /// Mã đề → số câu từng phần; null ở bộ đề "4 đáp án".
  final Map<int, SheetPartCounts>? variantPartCounts;

  /// Phiên bản phiếu của bộ đề.
  int get sheetVersion =>
      variantPartCounts == null ? SheetV1.version : SheetV2.version;

  /// Mã đề → số câu từng phần ở mọi loại bộ đề.
  Map<int, SheetPartCounts> get counts =>
      variantPartCounts ??
      {
        for (final e in variantQuestionCounts.entries)
          e.key: SheetPartCounts(multipleChoice: e.value),
      };
}

/// Pipeline chấm dùng thật (US-24), tầng 2: nhận ảnh độ phân giải cao đã
/// chụp khi tầng 1 ([analyzeLumaFrame] + [LiveScanTracker]) thấy phiếu giữ
/// yên, chạy trọn [scanImage] (nắn phối cảnh → QR/mã đề → SBD → độ tô →
/// phân loại), rồi đối chiếu với bộ đề đang chấm:
///
/// - QR của bộ đề khác → [ScanErrorCode.wrongExamSet].
/// - Phiếu khác loại với bộ đề (phiếu 3 phần cho bộ đề "4 đáp án" hay ngược
///   lại), kể cả khi QR hỏng → [ScanErrorCode.layoutUnknown].
/// - Mã đề (QR hoặc lưới tô) không có trong bộ đề →
///   [ScanErrorCode.variantNotFound].
/// - QR ghi số câu (của phần nào cũng vậy) khác CSDL, hoặc không có QR mà có
///   câu tô ngoài số câu của mã đề → [ScanErrorCode.questionCountMismatch].
///
/// Không đổi số đo từng ô của [scanImage]. Khi mã đề lấy từ lưới tô, kết quả
/// được cắt về đúng số câu của mã đề. Hàm đồng bộ, nặng CPU: gọi trong
/// isolate nền.
class ScanPipeline {
  const ScanPipeline(this.target);

  final ExamSetTarget target;

  ScanResult process(Uint8List imageBytes, {bool includeWarpedImage = true}) {
    final result = scanImage(
      imageBytes,
      includeWarpedImage: includeWarpedImage,
      sheetVersion: target.sheetVersion,
    );
    return switch (result) {
      ScanFailure() => result,
      ScanSuccess() => _check(result),
    };
  }

  ScanResult _check(ScanSuccess r) {
    ScanFailure fail(ScanErrorCode code, String detail, {String? foreign}) =>
        ScanFailure(
          error: code,
          detail: detail,
          elapsedMs: r.elapsedMs,
          foreignShortId: foreign,
        );

    final payload = r.payload;
    if (payload != null && payload.shortId != target.shortId) {
      return fail(
        ScanErrorCode.wrongExamSet,
        'sheet belongs to exam set ${payload.shortId}',
        foreign: payload.shortId,
      );
    }
    if (r.layout.version != target.sheetVersion) {
      return fail(
        ScanErrorCode.layoutUnknown,
        'sheet v${r.layout.version}, exam set uses v${target.sheetVersion}',
      );
    }
    final counts = target.counts;
    final code = int.tryParse(r.variantCode);
    final count = code == null ? null : counts[code];
    if (payload != null && payload.isShared && count == null) {
      if (!counts.containsValue(payload.counts)) {
        return fail(
          ScanErrorCode.questionCountMismatch,
          'No matching sheet length',
        );
      }
      return r.withoutVariant();
    }
    if (count == null) {
      return fail(
        ScanErrorCode.variantNotFound,
        'variant ${r.variantCode} (${r.variantCodeSource.name}) not in set',
      );
    }
    if (payload != null) {
      if (payload.counts != count) {
        return fail(
          ScanErrorCode.questionCountMismatch,
          'qr ${payload.counts} questions, variant has $count',
        );
      }
      return r;
    }
    // Không QR: bố cục đọc là bố cục đủ câu. Câu ngoài số câu của mã đề phải
    // trống rõ; có vết tô hay sát ngưỡng thì phiếu không khớp mã đề, không
    // chấm theo mã đề đoán.
    final extra = [
      for (final q in r.questions)
        if (q.question > count.multipleChoice && q.status != MarkStatus.blank)
          'I.${q.question}',
      for (final q in r.trueFalse)
        if (q.question > count.trueFalse &&
            q.statements.any((s) => s.status != MarkStatus.blank))
          'II.${q.question}',
      for (final q in r.shortAnswers)
        if (q.question > count.shortAnswer &&
            q.status != ShortAnswerStatus.blank)
          'III.${q.question}',
    ];
    if (extra.isNotEmpty) {
      return fail(
        ScanErrorCode.questionCountMismatch,
        'variant has $count questions, marks found at $extra',
      );
    }
    return r.truncatedTo(count);
  }
}
