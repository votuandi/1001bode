import 'dart:typed_data';

import 'fill_classifier.dart';
import 'scan_image.dart';
import 'scan_result.dart';

/// Bộ đề đang chấm, đủ để kiểm một phiếu có thuộc bộ đề này không.
class ExamSetTarget {
  const ExamSetTarget({
    required this.shortId,
    required this.variantQuestionCounts,
  });

  /// `short_id` 6 ký tự của bộ đề, ghi trong QR.
  final String shortId;

  /// Mã đề (101, 102…) → số câu của mã đề đó, lấy từ CSDL.
  final Map<int, int> variantQuestionCounts;
}

/// Pipeline chấm dùng thật (US-24), tầng 2: nhận ảnh độ phân giải cao đã
/// chụp khi tầng 1 ([analyzeLumaFrame] + [LiveScanTracker]) thấy phiếu giữ
/// yên, chạy trọn [scanImage] (nắn phối cảnh → QR/mã đề → SBD → độ tô →
/// phân loại), rồi đối chiếu với bộ đề đang chấm:
///
/// - QR của bộ đề khác → [ScanErrorCode.wrongExamSet].
/// - Mã đề (QR hoặc lưới tô) không có trong bộ đề →
///   [ScanErrorCode.variantNotFound].
/// - QR ghi số câu khác CSDL, hoặc không có QR mà có câu tô ngoài số câu của
///   mã đề → [ScanErrorCode.questionCountMismatch].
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
    final code = int.tryParse(r.variantCode);
    final count = code == null ? null : target.variantQuestionCounts[code];
    if (payload != null && payload.isShared && count == null) {
      if (!target.variantQuestionCounts.containsValue(payload.questionCount)) {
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
      if (payload.questionCount != count) {
        return fail(
          ScanErrorCode.questionCountMismatch,
          'qr ${payload.questionCount} questions, variant has $count',
        );
      }
      return r;
    }
    // Không QR: bố cục đọc là bố cục đủ câu. Câu ngoài số câu của mã đề phải
    // trống rõ; có vết tô hay sát ngưỡng thì phiếu không khớp mã đề, không
    // chấm theo mã đề đoán.
    final extra = [
      for (final q in r.questions)
        if (q.question > count && q.status != MarkStatus.blank) q.question,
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
