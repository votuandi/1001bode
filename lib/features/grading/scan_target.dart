import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omr/omr.dart';

import '../../data/providers.dart';
import '../../domain/exam_set.dart';

/// Nạp bộ đề đang chấm thành [ExamSetTarget] cho pipeline chấm: `short_id`
/// trong QR và số câu của từng mã đề (độ dài bảng đáp án đã lưu, quy tắc 4),
/// với bộ đề 3 phần là số câu từng phần (US-61).
typedef ScanTargetLoader = Future<ExamSetTarget> Function(String examSetId);

/// Ném [StateError] khi bộ đề không còn: phiên camera báo chụp lỗi.
final scanTargetLoaderProvider = Provider<ScanTargetLoader>((ref) {
  final examSets = ref.watch(examSetRepositoryProvider);
  final variants = ref.watch(variantRepositoryProvider);
  return (examSetId) async {
    final examSet = await examSets.getExamSet(examSetId);
    if (examSet == null) throw StateError('exam set not found');
    final list = await variants.watchVariants(examSetId).first;
    if (examSet.kind == ExamSetKind.threeParts) {
      return ExamSetTarget.threeParts(
        shortId: examSet.shortId,
        variantPartCounts: {for (final v in list) v.code: v.partCounts!},
      );
    }
    return ExamSetTarget(
      shortId: examSet.shortId,
      variantQuestionCounts: {for (final v in list) v.code: v.answerKey.length},
    );
  };
});

/// Tên bộ đề có [shortId] (phiếu của bộ đề khác); `null` khi không có trên
/// máy.
final examSetTitleByShortIdProvider = FutureProvider.autoDispose
    .family<String?, String>(
      (ref, shortId) async =>
          (await ref
                  .watch(examSetRepositoryProvider)
                  .getExamSetByShortId(shortId))
              ?.title,
    );
