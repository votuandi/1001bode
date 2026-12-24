import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:bode1001/core/pdf/answer_sheet_pdf.dart';
import 'package:bode1001/core/pdf/exam_package_pdf.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart'
    hide SheetPartCounts;
import 'package:bode1001/domain/exam_parts.dart' show SheetPartCounts;
import 'package:bode1001/domain/question.dart' show QuestionWithOptions;
import 'package:bode1001/domain/variant_preview.dart' show VariantMismatch;
import 'package:bode1001/features/pdf/export/export_options.dart';
import 'package:bode1001/features/pdf/export/export_package_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

import 'answer_sheet_test_support.dart';
import 'exam_paper_test_support.dart';
import 'pdf_text.dart';

const _codes = [101, 102, 103];

PackageVariant _variant(int code, int questions, {bool paper = true}) {
  final qs = [for (var i = 0; i < questions; i++) sampleQuestion(i)];
  return PackageVariant(
    code: code,
    paper: paper ? samplePaper(qs, sampleVariant(questions, code: code)) : null,
    sheet: SheetQrPayload(
      shortId: 'ABC123',
      variantCode: '$code',
      questionCount: questions,
    ),
  );
}

ExamPackageRequest _request(
  ExamPackageKind kind, {
  int questions = 40,
  int copies = 1,
  bool interleave = false,
  List<int> codes = _codes,
}) => ExamPackageRequest(
  kind: kind,
  variants: [
    for (final c in codes)
      _variant(c, questions, paper: kind != ExamPackageKind.sheetsOnly),
  ],
  copies: copies,
  interleave: interleave,
  sheetTexts: viTexts(),
  names: const ExamPackageNames('KT15p_Toan_Lop10'),
  answerKey: AnswerKeyDoc(
    title: 'Đáp án – Kiểm tra',
    subtitle: 'Toán',
    codes: codes,
    sections: [
      AnswerKeySection(
        questionHeader: 'Câu',
        columns: [
          for (final c in codes)
            [for (var i = 0; i < questions; i++) 'ABCD'[(i + c) % 4]],
        ],
      ),
    ],
    footer: (p, n) => 'Trang $p/$n',
  ),
);

pw.Font pwFont(ByteData data) => pw.Font.ttf(data);

Future<List<ExportedPdf>> _build(ExamPackageRequest r) =>
    buildExamPackage(r, examFonts(), compress: false);

/// Raw drawing of every page, font names blanked so two documents compare.
List<String> _pageDrawings(Uint8List bytes) {
  final text = latin1.decode(bytes);
  final objects = {
    for (final m in RegExp(r'(\d+) 0 obj([\s\S]*?)endobj').allMatches(text))
      int.parse(m.group(1)!): m.group(2)!,
  };
  String stream(int id) =>
      RegExp(r'stream\r?\n([\s\S]*?)\r?\nendstream')
          .firstMatch(objects[id]!)!
          .group(1)!
          .replaceAll(RegExp(r'/F\d+'), '/F')
          // Glyph codes are numbered per document; text is compared through
          // readPdfPages instead.
          .replaceAll(RegExp(r'<[0-9a-fA-F]*>'), '<>');
  final root = objects.values.firstWhere((b) => b.contains('/Type/Pages'));
  return [
    for (final kid in RegExp(
      r'(\d+) 0 R',
    ).allMatches(RegExp(r'/Kids\s*\[([^\]]*)\]').firstMatch(root)!.group(1)!))
      () {
        final page = objects[int.parse(kid.group(1)!)]!;
        final contents = RegExp(r'/Contents\s*(\[[^\]]*\]|\d+ 0 R)')
            .firstMatch(page)!
            .group(1)!;
        return [
          for (final id in RegExp(r'(\d+) 0 R').allMatches(contents))
            stream(int.parse(id.group(1)!)),
        ].join('\n');
      }(),
  ];
}

void main() {
  test('US-44-AC1 45 identical sheets without a preset code', () async {
    final file = (await _build(_request(ExamPackageKind.shared, copies: 45)))
        .first;
    final pages = readPdfPages(file.bytes);
    expect(pages, hasLength(45));
    expect(file.pages.map((p) => p.qr).toSet(), hasLength(1));
    expect(SheetQrPayload.decode(file.pages.first.qr!).variantCode, isEmpty);
    expect(compact(pages.first.join()), contains(compact('Nhớ tô mã đề')));
    expect(file.codes, isEmpty);
  });
  group('packageCodeOrder', () {
    test('interleaved: 101, 102, 103, 101, 102, 103', () {
      expect(packageCodeOrder(_codes, copies: 2, interleave: true), [
        101, 102, 103, 101, 102, 103, //
      ]);
    });

    test('not interleaved: each code\'s copies together', () {
      expect(packageCodeOrder(_codes, copies: 2, interleave: false), [
        101, 101, 102, 102, 103, 103, //
      ]);
    });
  });

  group('US-21-AC1: every answer sheet carries its variant', () {
    for (final kind in ExamPackageKind.values) {
      test('${kind.name}: code, question count and QR of each sheet', () async {
        final files = await _build(
          _request(kind, questions: 30, copies: 2, interleave: true),
        );
        final students = files.where(
          (f) => f.kind != ExportedPdfKind.answerKey,
        );
        expect(students, isNotEmpty);
        var sheets = 0;
        for (final file in students) {
          final drawings = _pageDrawings(file.bytes);
          expect(drawings, hasLength(file.pages.length));
          for (final (i, page) in file.pages.indexed) {
            if (!page.isSheet) continue;
            sheets++;
            final qr = SheetQrPayload.decode(page.qr!);
            expect(
              qr.variantCode,
              kind == ExamPackageKind.shared ? '' : '${page.code}',
            );
            expect(qr.questionCount, 30);
            expect(qr.shortId, 'ABC123');
            // The page draws exactly the US-04 sheet of that QR.
            final single = await buildAnswerSheetPdf(
              layout: layoutFor(questionCount: 30),
              payload: qr,
              texts: viTexts(),
              fonts: AnswerSheetFonts(
                regular: pwFont(examFonts().regular),
                bold: pwFont(examFonts().bold),
              ),
              compress: false,
            );
            expect(drawings[i], _pageDrawings(single).single);
            expect(readPdfPages(file.bytes)[i], readPdfPages(single).single);
          }
        }
        expect(sheets, switch (kind) {
          ExamPackageKind.shared => 2,
          ExamPackageKind.combined => 6,
          _ => 3,
        });
      });
    }

    test('per variant: one file per code, exam then its sheet', () async {
      final files = await _build(_request(ExamPackageKind.perVariant));
      final students = files
          .where((f) => f.kind == ExportedPdfKind.variant)
          .toList();
      expect(students.map((f) => f.fileName), [
        'KT15p_Toan_Lop10_ma101.pdf',
        'KT15p_Toan_Lop10_ma102.pdf',
        'KT15p_Toan_Lop10_ma103.pdf',
      ]);
      for (final (i, f) in students.indexed) {
        final code = _codes[i];
        expect(f.pages.last, PackagePage.sheet(code, f.pages.last.qr!));
        expect(f.pages.where((p) => p.isSheet), hasLength(1));
        final text = readPdfPages(f.bytes);
        expect(text, hasLength(f.pageCount));
        expect(compact(text.first.join()), contains(compact('Mã đề $code')));
      }
    });

    test('a sheet whose QR names another code is refused', () async {
      final wrong = PackageVariant(
        code: 101,
        paper: _variant(101, 20).paper,
        sheet: SheetQrPayload(
          shortId: 'ABC123',
          variantCode: '102',
          questionCount: 20,
        ),
      );
      await expectLater(
        buildExamPackage(
          ExamPackageRequest(
            kind: ExamPackageKind.combined,
            variants: [wrong],
            sheetTexts: viTexts(),
            names: const ExamPackageNames('x'),
          ),
          examFonts(),
        ),
        throwsArgumentError,
      );
    });
  });

  group('US-21-AC2: combined file', () {
    test(
      'interleaved order and pages = codes × copies × pages per code',
      () async {
        final files = await _build(
          _request(ExamPackageKind.combined, copies: 4, interleave: true),
        );
        final combined = files.firstWhere(
          (f) => f.kind == ExportedPdfKind.combined,
        );
        final perCode = combined.pages.where((p) => p.code == 101).length ~/ 4;
        expect(perCode, greaterThanOrEqualTo(2)); // exam pages + sheet
        expect(combined.pageCount, 3 * 4 * perCode);

        final text = readPdfPages(combined.bytes);
        expect(text, hasLength(combined.pageCount));

        // Sequence of codes, one entry per copy, read from the sheets.
        final sheetCodes = [
          for (final p in combined.pages)
            if (p.isSheet) p.code,
        ];
        expect(
          sheetCodes,
          packageCodeOrder(_codes, copies: 4, interleave: true),
        );

        // Every exam page of a copy is that code's page, in order, also in
        // the PDF itself (footer "Mã đề 102 – Trang 1/2").
        for (final (i, page) in combined.pages.indexed) {
          if (page.isSheet) continue;
          expect(
            compact(text[i].join()),
            contains(compact('Mã đề ${page.code} – Trang ${page.index + 1}/')),
            reason: 'page ${i + 1}',
          );
        }
      },
    );

    test('not interleaved keeps each code together', () async {
      final files = await _build(
        _request(ExamPackageKind.combined, questions: 10, copies: 3),
      );
      final combined = files.firstWhere(
        (f) => f.kind == ExportedPdfKind.combined,
      );
      expect(
        [
          for (final p in combined.pages)
            if (p.isSheet) p.code,
        ],
        [101, 101, 101, 102, 102, 102, 103, 103, 103],
      );
      expect(readPdfPages(combined.bytes), hasLength(combined.pageCount));
    });

    test(
      'copies share the first copy\'s content: the file barely grows',
      () async {
        Future<int> size(int copies) async => (await buildExamPackage(
          _request(ExamPackageKind.combined, copies: copies),
          examFonts(),
        )).firstWhere((f) => f.kind == ExportedPdfKind.combined).bytes.length;
        final one = await size(1);
        final ten = await size(10);
        expect(ten, lessThan(one * 1.5));
      },
    );
  });

  test(
    'US-21-AC3: 6 codes × 10 copies of 40 questions well under 20 s',
    () async {
      final watch = Stopwatch()..start();
      final progress = <int>[];
      final files = await buildExamPackage(
        _request(
          ExamPackageKind.combined,
          codes: const [101, 102, 103, 104, 105, 106],
          copies: 10,
          interleave: true,
        ),
        examFonts(),
        onProgress: (done, total) {
          expect(total, 6);
          progress.add(done);
        },
      );
      watch.stop();
      expect(progress, [1, 2, 3, 4, 5, 6]);
      final combined = files.firstWhere(
        (f) => f.kind == ExportedPdfKind.combined,
      );
      expect(combined.pages.where((p) => p.isSheet), hasLength(60));
      // The phone budget is 20 s; on the dev machine it must be far below.
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
    },
  );

  test('in an isolate: progress reaches a listener that cannot cross '
      'isolates', () async {
    // A ReceivePort cannot be sent; a screen's state behaves the same.
    final unsendable = ReceivePort();
    addTearDown(unsendable.close);
    final progress = <int>[];
    final files = await buildExamPackageInIsolate(
      _request(ExamPackageKind.perVariant, questions: 10),
      examFonts(),
      onProgress: (done, total) {
        unsendable.hashCode;
        progress.add(done);
      },
    );
    expect(files.map((f) => f.kind), [
      ExportedPdfKind.variant,
      ExportedPdfKind.variant,
      ExportedPdfKind.variant,
      ExportedPdfKind.answerKey,
    ]);
    await pumpEventQueue();
    expect(progress, [1, 2, 3]);
  });

  test('answer key: a column per code, a row per question', () async {
    final files = await _build(_request(ExamPackageKind.sheetsOnly));
    final key = files.last;
    expect(key.kind, ExportedPdfKind.answerKey);
    expect(key.fileName, 'KT15p_Toan_Lop10_dap_an.pdf');
    final text = compact(readPdfPages(key.bytes).expand((p) => p).join());
    expect(text, contains(compact('Đáp án – Kiểm tra')));
    expect(text, contains('Câu101102103'));
    // Question 1: (0 + code) % 4 → B, C, D.
    expect(text, contains('1BCD'));
  });

  group('US-60: a "3 phần" set', () {
    const counts = SheetPartCounts(
      multipleChoice: 12,
      trueFalse: 4,
      shortAnswer: 6,
    );
    final questions = partQuestions(counts);
    Future<List<ExportedPdf>> export(
      ExamPackageKind kind, {
      List<int> codes = _codes,
      List<QuestionWithOptions>? of,
    }) => _build(
      examPackageRequest(
        examSet: threePartExamSet,
        printHeader: samplePrintHeader,
        variants: [
          for (final c in codes) partVariant(of ?? questions, code: c),
        ],
        questions: of ?? questions,
        images: const {},
        l10n: examL10n,
        options: ExportOptions(codes: codes, kind: kind, copies: 2),
      ),
    );

    for (final kind in ExamPackageKind.values) {
      test('${kind.name}: every sheet is v2 with its code and part counts, and '
          'says how to fill in Phần III (AC5)', () async {
        final files = await export(kind);
        var sheets = 0;
        for (final file in files) {
          final text = readPdfPages(file.bytes);
          expect(text, hasLength(file.pageCount));
          final drawings = _pageDrawings(file.bytes);
          for (final (i, page) in file.pages.indexed) {
            if (!page.isSheet) {
              expect(
                compact(text[i].join()),
                contains(compact('Mã đề ${page.code} – Trang')),
              );
              continue;
            }
            sheets++;
            final qr = SheetQrPayload.decode(page.qr!);
            expect(qr.version, 2);
            expect(qr.partCounts, counts);
            expect(qr.shortId, threePartExamSet.shortId);
            expect(
              qr.variantCode,
              kind == ExamPackageKind.shared ? '' : '${page.code}',
            );
            expect(
              compact(text[i].join()),
              contains(
                compact('tô từ trái sang phải, bỏ trống cột không dùng'),
              ),
            );
            final single = await buildAnswerSheetPdf(
              layout: layoutForParts(counts),
              payload: qr,
              texts: viTexts(),
              fonts: AnswerSheetFonts(
                regular: pwFont(examFonts().regular),
                bold: pwFont(examFonts().bold),
              ),
              compress: false,
            );
            expect(drawings[i], _pageDrawings(single).single);
          }
        }
        expect(sheets, switch (kind) {
          ExamPackageKind.shared => 2,
          ExamPackageKind.combined => 6,
          _ => 3,
        });
      });
    }

    test('answer key: a table per part, a column per code', () async {
      final key = (await export(ExamPackageKind.sheetsOnly)).last;
      expect(key.kind, ExportedPdfKind.answerKey);
      final text = compactPdfText(key.bytes);
      final variants = [
        for (final c in _codes) partVariant(questions, code: c),
      ];
      var from = 0;
      void next(String part) {
        final at = text.indexOf(compact(part), from);
        expect(at, isNonNegative, reason: part);
        from = at + compact(part).length;
      }

      next('Phần I · 4 đáp án');
      next('Phần I 101 102 103');
      for (var i = 0; i < counts.multipleChoice; i++) {
        next('${i + 1}${variants.map((v) => 'ABCD'[v.answerKey[i]]).join()}');
      }
      next('Phần II · Đúng/Sai');
      next('Phần II 101 102 103');
      for (var i = 0; i < counts.trueFalse; i++) {
        next(
          '${i + 1}${[for (final v in variants)
            for (final d in v.trueFalse!.answerKey[i]) d ? 'Đ' : 'S'].join()}',
        );
      }
      next('Phần III · Trả lời ngắn');
      next('Phần III 101 102 103');
      for (var i = 0; i < counts.shortAnswer; i++) {
        next(
          '${i + 1}${[for (final v in variants) v.shortAnswer!.answerKey[i].join('/')].join()}',
        );
      }
    });

    test('answer key over several pages: each page starts by naming the part, '
        'and no title is left without rows', () async {
      // 24 codes make three tables per part; the counts move the breaks.
      for (final n in [1, 9, 18, 27, 40]) {
        final many = SheetPartCounts(
          multipleChoice: n,
          trueFalse: 8,
          shortAnswer: 6,
        );
        final key = (await export(
          ExamPackageKind.sheetsOnly,
          codes: [for (var c = 101; c < 125; c++) c],
          of: partQuestions(many),
        )).last;
        final pages = readPdfPages(key.bytes);
        expect(pages.length, greaterThan(1));
        for (final (i, page) in pages.indexed) {
          // The footer is drawn first.
          final text = page.join(' ').replaceFirst(RegExp(r'^Trang \S+ '), '');
          if (i > 0) expect(text, startsWith('Phần I'), reason: '$n, page $i');
          expect(
            text,
            isNot(matches(RegExp(r'(· [^\d]*|1\d\d)$'))),
            reason: '$n, page $i ends with a title or a table header',
          );
        }
      }
    });

    test('a variant without Phần II and III is refused', () {
      expect(
        () => examPackageRequest(
          examSet: threePartExamSet,
          printHeader: samplePrintHeader,
          variants: [sampleVariant(12)],
          questions: questions,
          images: const {},
          l10n: examL10n,
          options: const ExportOptions(
            codes: [101],
            kind: ExamPackageKind.sheetsOnly,
          ),
        ),
        throwsA(isA<VariantMismatch>()),
      );
    });
  });

  test('sheets only: one file, a sheet per code, no exam pages', () async {
    final files = await _build(_request(ExamPackageKind.sheetsOnly));
    expect(files.first.fileName, 'KT15p_Toan_Lop10_phieu_tra_loi.pdf');
    expect(files.first.pages.every((p) => p.isSheet), isTrue);
    expect(readPdfPages(files.first.bytes), hasLength(3));
  });
}
