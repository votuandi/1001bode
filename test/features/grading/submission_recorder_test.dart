import 'package:bode1001/data/repositories/roster_repository.dart';

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:bode1001/core/images/sheet_image_codec.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/data/submission_images.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/roster.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/grading/live_scan_session.dart';
import 'package:bode1001/features/grading/submission_recorder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:omr/omr.dart';

import '../../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

/// A straightened sheet larger than 300 KB (grey noise at A4, 8 px/mm).
Uint8List _bigSheetJpeg() {
  final random = math.Random(3);
  final image = img.Image(width: 1680, height: 2376);
  for (final p in image) {
    final v = random.nextInt(256);
    p
      ..r = v
      ..g = v
      ..b = v;
  }
  return img.encodeJpg(image, quality: 95);
}

/// A read sheet of variant [code] with one reading per question.
ScanSuccess _read({
  String code = '102',
  String? sharedId,
  String? student = '012345',
  required List<QuestionReading> questions,
  Uint8List? picture,
  VariantCodeSource source = VariantCodeSource.qr,
  SheetLayout? layout,
}) {
  return ScanSuccess(
    payload: sharedId == null
        ? null
        : SheetQrPayload(
            shortId: sharedId,
            variantCode: '',
            questionCount: questions.length,
          ),
    variantCode: code,
    variantCodeSource: source,
    layout: layout ?? layoutFor(questionCount: questions.length),
    questions: questions,
    studentId: DigitFieldReading(
      status: student == null
          ? DigitFieldStatus.needsReview
          : DigitFieldStatus.complete,
      value: student,
      columns: const [],
    ),
    variantCodeGrid: const DigitFieldReading(
      status: DigitFieldStatus.complete,
      value: '102',
      columns: [],
    ),
    bubbles: const [],
    threshold: const FillThreshold(
      threshold: 0.5,
      lowMean: 0.1,
      highMean: 0.9,
      hasMarks: true,
      blankLevel: 0.1,
      blankSpread: 0.01,
    ),
    pxPerMm: 8,
    warpedWidth: 1680,
    warpedHeight: 2376,
    warpedImage: picture,
    elapsedMs: 1,
  );
}

QuestionReading _marked(int question, int choice) => QuestionReading(
  question: question,
  status: MarkStatus.marked,
  choice: choice,
  fills: [for (var i = 0; i < 4; i++) i == choice ? 0.9 : 0.05],
);

QuestionReading _status(int question, MarkStatus status) => QuestionReading(
  question: question,
  status: status,
  choice: null,
  fills: const [0.4, 0.05, 0.05, 0.05],
);

class _Harness {
  _Harness(this.dir)
    : db = openTestDatabase(),
      images = SubmissionImageStore(baseDirectory: () async => dir) {
    examSets = ExamSetRepository(db);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
    recorder = SubmissionRecorder(
      examSets: examSets,
      variants: variants,
      submissions: submissions,
      images: images,
      monotonic: () => monotonic,
      now: () => DateTime(2026, 12, 19, 9),
    );
  }

  final Directory dir;
  final AppDatabase db;
  final SubmissionImageStore images;
  late final ExamSetRepository examSets;
  late final VariantRepository variants;
  late final SubmissionRepository submissions;
  late final SubmissionRecorder recorder;
  Duration monotonic = const Duration(seconds: 100);

  /// A locked set of 4 questions, max 10 points, rounding [step]; variant
  /// 102 has the answer key A, B, C, D.
  Future<ExamSet> set({double step = 0.25}) async {
    final set = await examSets.createExamSet(
      title: 'Bộ A',
      questionCount: 4,
      roundingStep: step,
    );
    for (var i = 0; i < 4; i++) {
      await examSets.addQuestion(set.id, content: 'Câu $i', options: _options);
    }
    await variants.addVariants(set.id, [
      VariantDraft(
        code: 102,
        seed: 1,
        questionOrder: const [0, 1, 2, 3],
        optionOrders: const [
          [0, 1, 2, 3],
          [1, 0, 2, 3],
          [2, 1, 0, 3],
          [3, 1, 2, 0],
        ],
        answerKey: const [0, 1, 2, 3],
        contentHash: 'h',
      ),
    ]);
    return (await examSets.getExamSet(set.id))!;
  }

  Future<List<Submission>> saved(String examSetId) =>
      submissions.watchForExamSet(examSetId).first;
}

void main() {
  late Directory dir;
  late _Harness h;
  test('US-58 a "3 phần" set is refused and nothing is stored', () async {
    final set = await h.examSets.createExamSet(
      title: 'Đề 3 phần',
      kind: ExamSetKind.threeParts,
      partPoints: const PartPoints(part1: 0.25, part2: 1, part3: 0.5),
      partCounts: const SheetPartCounts(multipleChoice: 4, trueFalse: 1),
    );
    for (final code in ['102', '']) {
      final outcome = await h.recorder.record(
        set.id,
        _read(
          code: code,
          sharedId: set.shortId,
          questions: [for (var i = 0; i < 4; i++) _marked(i + 1, i)],
          picture: _bigSheetJpeg(),
        ),
      );
      expect(outcome, isA<CaptureUnsupported>());
    }
    expect(await h.saved(set.id), isEmpty);
    expect(await h.submissions.watchPending(set.id).first, isEmpty);
    expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('US-61 a v2 sheet is never stored as a "4 đáp án" sheet', () async {
    final set = await h.set();
    final outcome = await h.recorder.record(
      set.id,
      _read(
        layout: layoutForParts(
          const SheetPartCounts(multipleChoice: 4, trueFalse: 1),
        ),
        questions: [for (var i = 0; i < 4; i++) _marked(i + 1, i)],
        picture: _bigSheetJpeg(),
      ),
    );
    expect(outcome, isA<CaptureUnsupported>());
    expect(await h.saved(set.id), isEmpty);
    expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('US-44-AC2 retain ungraded marks until manual choice', () async {
    final set = await h.set();
    final read = _read(
      code: '',
      source: VariantCodeSource.grid,
      sharedId: set.shortId,
      questions: [for (var i = 0; i < 4; i++) _marked(i + 1, i)],
    );
    await h.recorder.record(set.id, read);
    expect(await h.saved(set.id), isEmpty);
    final pending = (await h.submissions.watchPending(set.id).first).single;
    expect(pending.rawMarks, read.rawMarks);
    await h.submissions.assignVariant(pending.id, 102);
    expect(await h.submissions.watchPending(set.id).first, isEmpty);
    final saved = (await h.saved(set.id)).single;
    expect(saved.score, 10);
    expect(saved.status, SubmissionStatus.needsReview);
  });
  test(
    'US-41 identifies pupils and stores unknown numbers for review',
    () async {
      final set = await h.set();
      final repo = RosterRepository(h.db);
      final id = await repo.save(null, '10A1', [('012345', 'An')]);
      await repo.link(set.id, {id});
      final answers = [for (var i = 0; i < 4; i++) _marked(i + 1, i)];
      final known = await h.recorder.record(
        set.id,
        _read(questions: answers),
      ) as CaptureGraded;
      expect(known.studentName, 'An');
      final other = await h.recorder.record(
        set.id,
        _read(student: '999999', questions: answers),
      ) as CaptureGraded;
      expect(other.outsideRoster, isTrue);
      expect(
        (await h.saved(set.id))
            .singleWhere((s) => s.studentCode == '999999')
            .status,
        SubmissionStatus.needsReview,
      );
    },
  );

  test(
    'US-41-R1 editing a roster cannot reuse consent for a different pupil',
    () async {
      final set = await h.set();
      final repo = RosterRepository(h.db);
      final id = await repo.save(null, '10A1', [('012345', 'An')]);
      await repo.link(set.id, {id});
      await h.recorder.record(
        set.id,
        _read(questions: [for (var i = 0; i < 4; i++) _marked(i + 1, i)]),
      );
      late ScoreReassignment change;
      try {
        await repo.save(id, '10A1', [('012345', 'Bình')]);
        fail('Score transfer without confirmation');
      } on ScoreReassignment catch (e) {
        change = e;
      }
      expect(change.changes.single.before?.name, 'An');
      expect(change.changes.single.after?.name, 'Bình');
      await expectLater(
        repo.save(id, '10A1', [('012345', 'Chi')], approved: change),
        throwsA(isA<ScoreReassignment>()),
      );
      expect((await repo.roster(set.id)).names['012345'], 'An');
      await repo.save(id, '10A1', [('012345', 'Bình')], approved: change);
      expect((await repo.roster(set.id)).names['012345'], 'Bình');
    },
  );
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('bode_submissions');
    h = _Harness(dir);
  });

  tearDown(() async {
    await h.db.close();
    await dir.delete(recursive: true);
  });

  group('US-25-AC2 the sheet is saved with its picture before the result', () {
    test(
      'the row is stored, score by the set, picture at most 300 KB',
      () async {
        final set = await h.set();
        final picture = _bigSheetJpeg();
        expect(picture.length, greaterThan(maxSheetImageBytes));

        final outcome = await h.recorder.record(
          set.id,
          _read(
            questions: [
              _marked(1, 0),
              _marked(2, 1),
              _marked(3, 2),
              _marked(4, 0),
            ],
            picture: picture,
          ),
        );

        // The outcome only exists once the row is stored.
        final rows = await h.saved(set.id);
        expect(rows, hasLength(1));
        final row = rows.single;
        final graded = outcome as CaptureGraded;
        expect(graded.submission.id, row.id);
        expect(graded.grade.correctCount, 3);
        expect(graded.grade.score, 7.5);
        expect(row.score, 7.5);
        expect(row.correctCount, 3);
        expect(row.studentCode, '012345');
        expect(row.status, SubmissionStatus.auto);
        expect(row.scannedAt, DateTime(2026, 12, 19, 9));
        expect(row.rawMarks, hasLength(4));
        final file = await h.images.resolve(row.imagePath!);
        expect(row.imagePath, startsWith('$submissionImagesFolder/'));
        expect(await file.length(), lessThanOrEqualTo(maxSheetImageBytes));
        expect(img.decodeJpg(await file.readAsBytes()), isNotNull);
      },
    );

    test('a sheet with unsure answers is saved as needing review', () async {
      final set = await h.set(step: 0);
      final outcome = await h.recorder.record(
        set.id,
        _read(
          questions: [
            _marked(1, 0),
            _status(2, MarkStatus.needsReview),
            _status(3, MarkStatus.blank),
            _status(4, MarkStatus.multiple),
          ],
        ),
      ) as CaptureGraded;
      expect(outcome.grade.outcomes, [
        AnswerOutcome.correct,
        AnswerOutcome.needsReview,
        AnswerOutcome.blank,
        AnswerOutcome.wrong,
      ]);
      expect(outcome.needsReview, isTrue);
      final row = (await h.saved(set.id)).single;
      expect(row.status, SubmissionStatus.needsReview);
      expect(row.score, 2.5);
      expect(row.imagePath, isNull);
      // US-27-AC1: the machine result is kept for "Khôi phục kết quả máy".
      expect(row.machineAnswers, const [
        SheetAnswer(choice: 0),
        SheetAnswer(needsReview: true),
        SheetAnswer(),
        SheetAnswer(multiple: true),
      ]);
      expect(row.machineStatus, SubmissionStatus.needsReview);
      expect(row.machineStudentCode, row.studentCode);
      expect(row.manualAnswers, isNull);
    });

    test('an unread student number or a variant from the grid needs review, '
        'even with every answer clear', () async {
      final set = await h.set();
      final clear = [
        _marked(1, 0),
        _marked(2, 1),
        _marked(3, 2),
        _marked(4, 3),
      ];
      final noStudent = await h.recorder.record(
        set.id,
        _read(student: null, questions: clear),
      ) as CaptureGraded;
      expect(noStudent.needsReview, isTrue);
      expect(noStudent.submission.studentCode, isNull);
      h.monotonic += const Duration(seconds: 5);
      final fromGrid = await h.recorder.record(
        set.id,
        _read(questions: clear, source: VariantCodeSource.grid),
      ) as CaptureGraded;
      expect(fromGrid.needsReview, isTrue);
      expect(fromGrid.grade.score, 10);
    });

    test('a variant that is gone throws, and nothing is stored', () async {
      final set = await h.set();
      await expectLater(
        h.recorder.record(
          set.id,
          _read(code: '999', questions: [_marked(1, 0)]),
        ),
        throwsStateError,
      );
      expect(await h.saved(set.id), isEmpty);
    });
  });

  group('US-25-AC3 the same sheet is not stored twice within 3 seconds', () {
    final answers = [
      _marked(1, 0),
      _marked(2, 1),
      _marked(3, 2),
      _marked(4, 3),
    ];

    test(
      'same variant, student and answers: one row until 3 s passed',
      () async {
        final set = await h.set();
        expect(
          await h.recorder.record(set.id, _read(questions: answers)),
          isA<CaptureGraded>(),
        );
        h.monotonic += const Duration(milliseconds: 2900);
        expect(
          await h.recorder.record(set.id, _read(questions: answers)),
          isA<CaptureRepeated>(),
        );
        expect(await h.saved(set.id), hasLength(1));

        h.monotonic += const Duration(milliseconds: 200);
        expect(
          await h.recorder.record(set.id, _read(questions: answers)),
          isA<CaptureGraded>(),
        );
        expect(await h.saved(set.id), hasLength(2));
      },
    );

    test('another student or other answers are stored at once', () async {
      final set = await h.set();
      await h.recorder.record(set.id, _read(questions: answers));
      h.monotonic += const Duration(milliseconds: 500);
      expect(
        await h.recorder.record(
          set.id,
          _read(student: '012346', questions: answers),
        ),
        isA<CaptureGraded>(),
      );
      expect(
        await h.recorder.record(
          set.id,
          _read(
            questions: [
              _marked(1, 0),
              _marked(2, 1),
              _marked(3, 2),
              _marked(4, 0),
            ],
          ),
        ),
        isA<CaptureGraded>(),
      );
      expect(await h.saved(set.id), hasLength(3));
    });
  });
}
