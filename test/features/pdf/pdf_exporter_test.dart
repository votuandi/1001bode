import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/core/pdf/exam_package_pdf.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/answer_fix_repository.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:bode1001/domain/variant_preview.dart';
import 'package:bode1001/features/pdf/exam_paper_data.dart';
import 'package:bode1001/features/pdf/exam_paper_providers.dart';
import 'package:bode1001/features/pdf/export/export_options.dart';
import 'package:bode1001/features/pdf/export/pdf_exporter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../core/pdf/exam_paper_test_support.dart';
import '../../core/pdf/pdf_text.dart';
import '../../support/test_database.dart';
import '../../support/three_part_set.dart';

const _questions = 12;

void main() {
  late AppDatabase db;
  late ExamSetRepository examSets;
  late VariantRepository variants;
  late Directory dir;
  late ExamSet set;

  PdfExporter exporter({PaperImageLoader? loadImages}) => PdfExporter(
    examSets: examSets,
    variants: variants,
    settings: SettingsRepository(db),
    loadImages: loadImages ?? (paths) async => const {},
    // The real builder, without the isolate; uncompressed to read the text.
    build: (request, onProgress) => buildExamPackage(
      request,
      examFonts(),
      onProgress: onProgress,
      compress: false,
    ),
    store: ExportFileStore(() async => Directory('${dir.path}/exports')),
  );

  setUp(() async {
    db = openTestDatabase();
    examSets = ExamSetRepository(db);
    variants = VariantRepository(db, newSeed: () => 42);
    dir = await Directory.systemTemp.createTemp('bode_export');
    set = await examSets.createExamSet(
      title: 'Kiểm tra 15 phút',
      subject: 'Toán',
      grade: 10,
      questionCount: _questions,
    );
    for (var i = 0; i < _questions; i++) {
      await examSets.addQuestion(
        set.id,
        content: 'Nội dung câu $i',
        options: [
          for (var k = 0; k < 4; k++)
            OptionDraft(content: 'Đáp án $i-$k', isCorrect: k == i % 4),
        ],
      );
    }
    final plan = await variants.planVariants(
      set.id,
      const ShuffleSettings(count: 3, startCode: 101),
    );
    await variants.saveVariants(set.id, plan);
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('US-21-AC1/AC4: combined package from the stored set; the first '
      'export marks the set published', () async {
    expect((await examSets.getExamSet(set.id))!.published, isFalse);
    final progress = <(int, int)>[];
    final files = await exporter().export(
      set.id,
      const ExportOptions(codes: [101, 102, 103], copies: 2),
      examL10n,
      onProgress: (d, t) => progress.add((d, t)),
    );
    expect(progress, [(1, 3), (2, 3), (3, 3)]);
    expect(files.map((f) => f.fileName), [
      'KiemTra15Phut_Toan_Lop10_gop_in.pdf',
      'KiemTra15Phut_Toan_Lop10_dap_an.pdf',
    ]);
    for (final f in files) {
      expect(File(f.path).existsSync(), isTrue);
      expect(f.sizeBytes, File(f.path).lengthSync());
    }

    final stored = (await examSets.getExamSet(set.id))!;
    final published = stored.publishedAt;
    expect(published, isNotNull);

    // The answer key lists the stored keys of every code.
    final keys = {
      for (final v in await variants.watchVariants(set.id).first)
        v.code: v.answerKey,
    };
    final keyText = compactPdfText(await files.last.read());
    for (var row = 0; row < _questions; row++) {
      final letters = [
        for (final c in [101, 102, 103]) 'ABCD'[keys[c]![row]],
      ];
      expect(keyText, contains('${row + 1}${letters.join()}'));
    }

    // A second export keeps the first date.
    await exporter().export(
      set.id,
      const ExportOptions(codes: [101], kind: ExamPackageKind.sheetsOnly),
      examL10n,
    );
    expect((await examSets.getExamSet(set.id))!.publishedAt, published);
  });

  test('US-60-AC1: every kind of export of a stored "3 phần" set prints what is '
      'stored of its three parts', () async {
    final three = await addShuffledThreePartSet(db);
    final stored = await variants.watchVariants(three.id).first;
    final questions = await examSets.getQuestions(three.id);
    for (final kind in ExamPackageKind.values) {
      final files =
          await exporter(
            loadImages: (paths) async => {
              for (final path in paths)
                path: img.encodePng(img.Image(width: 4, height: 4)),
            },
          ).export(
            three.id,
            ExportOptions(codes: const [101, 102], kind: kind),
            examL10n,
          );
      final text = [for (final f in files) compactPdfText(await f.read())]
          .join();
      final papers =
          kind == ExamPackageKind.combined ||
          kind == ExamPackageKind.perVariant;
      for (final v in stored) {
        final part2 = v.trueFalse!;
        final paper = [
          for (final (i, position) in part2.questionOrder.indexed) ...[
            'Câu ${i + 1}. ${questions[position].question.content}',
            for (final (k, o) in part2.statementOrders[i].indexed)
              '${'abcd'[k]}) ${questions[position].options[o].content}',
          ],
          'PHẦN III.',
        ].join();
        final at = text.indexOf(
          compact('chọn đúng hoặc sai. ${paper.split('PHẦN').first}'),
        );
        expect(at >= 0, papers, reason: '${kind.name} ${v.code}');
      }
      // The key of question 1 of Phần II and of Phần III.
      final key = [
        compact(
          'Phần II 101 102 1${[for (final v in stored)
            for (final d in v.trueFalse!.answerKey.first) d ? 'Đ' : 'S'].join()}',
        ),
        compact(
          'Phần III 101 102 1${[for (final v in stored) v.shortAnswer!.answerKey.first.join('/')].join()}',
        ),
      ];
      for (final row in key) {
        expect(text.contains(row), kind != ExamPackageKind.shared);
      }
    }
    expect((await examSets.getExamSet(three.id))!.published, isTrue);
  });

  test('US-28-AC4: the answer key exported after a change uses the new '
      'answers', () async {
    final questions = await examSets.getQuestions(set.id);
    final fixes = AnswerFixRepository(db);
    // Question 1 (correct A) becomes D; question 2 scores on every sheet.
    await fixes.changeAnswer(set.id, questions[0].question.id, 3);
    await fixes.changeAnswer(set.id, questions[1].question.id, scoreAllAnswer);
    final files = await exporter().export(
      set.id,
      const ExportOptions(codes: [101, 102, 103]),
      examL10n,
    );
    final stored = await variants.watchVariants(set.id).first;
    final keyText = compactPdfText(await files.last.read());
    for (var row = 0; row < _questions; row++) {
      final letters = [
        for (final v in stored)
          v.answerKey[row] == scoreAllAnswer
              ? scoreAllMark
              : 'ABCD'[v.answerKey[row]],
      ];
      expect(keyText, contains('${row + 1}${letters.join()}'));
    }
    for (final v in stored) {
      final printed = v.questionOrder.indexOf(0);
      expect(v.optionOrders[printed][v.answerKey[printed]], 3);
    }
    expect(keyText, contains(compact('* Câu cho điểm mọi bài')));
  });

  test('US-21-AC1: each sheet\'s QR names this set, its code and the '
      'question count', () async {
    late ExamPackageRequest seen;
    final real = exporter();
    final spy = PdfExporter(
      examSets: real.examSets,
      variants: real.variants,
      settings: real.settings,
      loadImages: real.loadImages,
      build: (request, onProgress) {
        seen = request;
        return real.build(request, onProgress);
      },
      store: real.store,
    );
    await spy.export(
      set.id,
      const ExportOptions(codes: [102, 103], kind: ExamPackageKind.perVariant),
      examL10n,
    );
    expect(seen.variants.map((v) => v.code), [102, 103]);
    for (final v in seen.variants) {
      final qr = SheetQrPayload.decode(v.sheet.encode());
      expect(qr.shortId, set.shortId);
      expect(qr.variantCode, '${v.code}');
      expect(qr.questionCount, _questions);
    }
  });

  test('a missing picture stops the export: no file, not published', () async {
    await expectLater(
      exporter(
        loadImages: (paths) async => throw const MissingPaperImage('a.jpg'),
      ).export(set.id, const ExportOptions(codes: [101]), examL10n),
      throwsA(isA<MissingPaperImage>()),
    );
    expect((await examSets.getExamSet(set.id))!.published, isFalse);
    expect(Directory('${dir.path}/exports').existsSync(), isFalse);
  });

  test('a code that is not stored is refused', () async {
    await expectLater(
      exporter().export(set.id, const ExportOptions(codes: [999]), examL10n),
      throwsA(isA<VariantMismatch>()),
    );
    expect((await examSets.getExamSet(set.id))!.published, isFalse);
  });

  test('the store keeps only the latest export and empties on clear', () async {
    final store = ExportFileStore(() async => Directory('${dir.path}/s'));
    ExportedPdf pdf(String name) => ExportedPdf(
      kind: ExportedPdfKind.variant,
      fileName: name,
      bytes: Uint8List.fromList([1, 2, 3]),
      pageCount: 1,
      codes: const [101],
    );
    await store.replaceWith([pdf('a.pdf')]);
    await store.replaceWith([pdf('b.pdf')]);
    expect(
      Directory('${dir.path}/s').listSync().map((e) => e.uri.pathSegments.last),
      ['b.pdf'],
    );
    await store.clear();
    expect(Directory('${dir.path}/s').existsSync(), isFalse);
  });
}
