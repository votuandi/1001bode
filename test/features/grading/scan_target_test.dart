import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/grading/scan_target.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omr/omr.dart';

import '../../support/test_database.dart';
import '../../support/three_part_set.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

void main() {
  test('US-61: a "3 phần" set is scanned as a v2 sheet with the questions '
      'of each part', () async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final (set, _) = await addGradedThreePartSet(db);
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final target = await container.read(scanTargetLoaderProvider)(set.id);
    final variant = (await VariantRepository(
      db,
    ).watchVariants(set.id).first).single;
    expect(target.shortId, set.shortId);
    expect(target.sheetVersion, SheetV2.version);
    expect(target.variantPartCounts, {variant.code: variant.partCounts});
    expect(variant.partCounts!.total, variant.questionTotal);
  });

  test(
    'US-24: the scan target is the set short_id and each variant count',
    () async {
      final db = openTestDatabase();
      addTearDown(db.close);
      final examSets = ExamSetRepository(db);
      final variants = VariantRepository(db);
      final set = await examSets.createExamSet(title: 'Bộ A', questionCount: 3);
      for (var i = 0; i < 3; i++) {
        await examSets.addQuestion(
          set.id,
          content: 'Câu $i',
          options: _options,
        );
      }
      await variants.addVariants(set.id, [
        for (final code in [101, 102])
          VariantDraft(
            code: code,
            seed: code,
            questionOrder: const [2, 0, 1],
            optionOrders: const [
              [0, 1, 2, 3],
              [0, 1, 2, 3],
              [0, 1, 2, 3],
            ],
            answerKey: const [0, 0, 0],
            contentHash: 'h',
          ),
      ]);
      final other = await examSets.createExamSet(
        title: 'Kiểm tra 1 tiết – Hóa 11',
        questionCount: 1,
      );
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      final target = await container.read(scanTargetLoaderProvider)(set.id);
      expect(target.shortId, set.shortId);
      expect(target.variantQuestionCounts, {101: 3, 102: 3});
      await expectLater(
        container.read(scanTargetLoaderProvider)('missing'),
        throwsStateError,
      );

      final sub = container.listen(
        examSetTitleByShortIdProvider(other.shortId),
        (_, _) {},
      );
      addTearDown(sub.close);
      expect(
        await container.read(
          examSetTitleByShortIdProvider(other.shortId).future,
        ),
        'Kiểm tra 1 tiết – Hóa 11',
      );
      expect(
        await container.read(examSetTitleByShortIdProvider('ZZZZZZ').future),
        isNull,
      );
    },
  );
}
