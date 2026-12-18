import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:bode1001/domain/exam_header.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_preview.dart';
import 'package:bode1001/features/pdf/exam_paper_data.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'pdf_text.dart';

final _l10n = lookupAppLocalizations(const Locale('vi'));

ExamPaperFonts _fonts() {
  ByteData read(String path) =>
      File(path).readAsBytesSync().buffer.asByteData();
  return ExamPaperFonts(
    regular: read(ExamPaperFonts.regularAsset),
    bold: read(ExamPaperFonts.boldAsset),
    math: read(ExamPaperFonts.mathAsset),
  );
}

final _examSet = ExamSet(
  id: 'set-1',
  shortId: 'ABC123',
  title: 'Kiểm tra 15 phút',
  subject: 'Toán',
  grade: 10,
  durationMin: 45,
  maxScore: 10,
  roundingStep: 0.25,
  status: ExamSetStatus.locked,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  examPeriod: 'Kiểm tra giữa kỳ I',
);

const _printHeader = PrintHeader(
  department: 'Sở GD&ĐT Hà Nội',
  school: 'Trường THPT Chu Văn An',
  group: 'Tổ Toán – Tin',
  schoolYear: '2026–2027',
);

/// Question [position] with options "Đáp án `position`-`k`"; option 0 is
/// correct. [content] and [option] override the text.
QuestionWithOptions _question(
  int position, {
  String? content,
  String Function(int k)? option,
  String? imagePath,
}) {
  final id = 'q$position';
  return QuestionWithOptions(
    Question(
      id: id,
      examSetId: 'set-1',
      position: position,
      type: QuestionType.mcq4,
      content: content ?? 'Nội dung câu gốc số $position',
      imagePath: imagePath,
      lockOptionOrder: false,
    ),
    [
      for (var k = 0; k < 4; k++)
        AnswerOption(
          id: '$id-$k',
          questionId: id,
          originalIndex: k,
          content: option?.call(k) ?? 'Đáp án $position-$k',
          isCorrect: k == 0,
        ),
    ],
  );
}

/// A variant that prints the questions back to front with each option list
/// rotated by the printed index, so nothing stays in authoring order.
Variant _variant(int count, {int code = 101}) {
  final order = [for (var i = count - 1; i >= 0; i--) i];
  final options = [
    for (var i = 0; i < count; i++) [for (var k = 0; k < 4; k++) (k + i) % 4],
  ];
  return Variant(
    id: 'v$code',
    examSetId: 'set-1',
    code: code,
    seed: 7,
    questionOrder: order,
    optionOrders: options,
    answerKey: [for (final o in options) o.indexOf(0)],
    contentHash: 'hash',
  );
}

ExamPaper _paper(
  List<QuestionWithOptions> questions,
  Variant variant, {
  Map<String, Uint8List> images = const {},
  double fontSize = examPaperDefaultFontSize,
}) => examPaperFor(
  examSet: _examSet,
  printHeader: _printHeader,
  variant: variant,
  questions: questions,
  images: images,
  l10n: _l10n,
  fontSize: fontSize,
);

Future<Uint8List> _build(ExamPaper paper) =>
    buildExamPaperPdf(paper, _fonts(), compress: false);

void main() {
  test('US-20-AC1: questions and options print in the stored order', () async {
    final questions = [for (var i = 0; i < 40; i++) _question(i)];
    final variant = _variant(40);
    final pages = readPdfPages(await _build(_paper(questions, variant)));
    final text = compact(pages.expand((p) => p).join());

    // Walk the paper once: every printed question, then its options, must
    // come next in the text, read only from the stored lists.
    var cursor = 0;
    for (var i = 0; i < 40; i++) {
      final original = variant.questionOrder[i];
      final label = compact('Câu ${i + 1}. Nội dung câu gốc số $original');
      final at = text.indexOf(label, cursor);
      expect(at, greaterThanOrEqualTo(cursor), reason: 'question ${i + 1}');
      cursor = at + label.length;
      for (final (k, originalOption) in variant.optionOrders[i].indexed) {
        final option = compact(
          '${'ABCD'[k]}. Đáp án $original-$originalOption',
        );
        final found = text.indexOf(option, cursor);
        expect(
          found,
          greaterThanOrEqualTo(cursor),
          reason: 'question ${i + 1} option ${'ABCD'[k]}',
        );
        cursor = found + option.length;
      }
    }
    expect(text.indexOf(compact('----- HẾT -----'), cursor), greaterThan(0));
  });

  test(
    'US-20-AC1: a variant that does not fit its questions is not printed',
    () {
      final questions = [for (var i = 0; i < 3; i++) _question(i)];
      expect(
        () => _paper(questions, _variant(4)),
        throwsA(isA<VariantMismatch>()),
      );
    },
  );

  test('US-20-AC2: Vietnamese and special characters print as typed', () async {
    const content =
        'Đường thẳng đi qua điểm Ỹ, ữ, ạ, ơ, ư, ă: x ≤ 5; y ≥ 2; góc 30°; '
        'x² = ½; khoảng (2; +∞); số π; √2; x ∈ ℝ';
    final questions = [
      _question(
        0,
        content: content,
        option: (k) => ['≤ 1', '≥ 2', '90°', '¾'][k],
      ),
    ];
    final variant = Variant(
      id: 'v',
      examSetId: 'set-1',
      code: 101,
      seed: 1,
      questionOrder: const [0],
      optionOrders: const [
        [0, 1, 2, 3],
      ],
      answerKey: const [0],
      contentHash: 'h',
    );
    final runs = readPdfPages(await _build(_paper(questions, variant)));
    final text = compact(runs.expand((p) => p).join());
    // A character no embedded font has is drawn as an empty box and left
    // out of the text, so it would be missing here.
    expect(text, contains(compact(content)));
    for (final option in ['A.≤1', 'B.≥2', 'C.90°', 'D.¾']) {
      expect(text, contains(option));
    }
    expect(text, contains(compact('TRƯỜNG THPT CHU VĂN AN')));
    expect(text, isNot(contains('\uFFFD')));
  });

  test(
    'US-20-AC3: a 40-question paper builds in under 3 seconds (host)',
    () async {
      final questions = [
        for (var i = 0; i < 40; i++)
          _question(
            i,
            content:
                'Câu hỏi số $i: cho hàm số y = x² − 4x + 5. Giá trị nhỏ nhất '
                'của hàm số trên đoạn [0; 4] là bao nhiêu?',
            option: (k) => i.isEven
                ? '${k + i}'
                : 'Một đáp án dài hơn để buộc xuống dòng số $k của câu $i',
          ),
      ];
      final paper = _paper(questions, _variant(40));
      final fonts = _fonts();
      final watch = Stopwatch()..start();
      final bytes = await buildExamPaperPdf(paper, fonts);
      watch.stop();
      expect(bytes, isNotEmpty);
      expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
    },
  );

  group('US-20-AC4: page breaks', () {
    // Questions of very different heights so breaks fall everywhere.
    List<QuestionWithOptions> mixed(int count) => [
      for (var i = 0; i < count; i++)
        _question(
          i,
          content: [
            'Câu ngắn $i',
            'Câu vừa $i: ${'một đoạn văn bản khá dài để xuống dòng ' * 4}',
            'Câu dài $i:\n${'dòng nội dung có xuống dòng giữ nguyên\n' * 9}',
          ][i % 3],
          option: (k) => i % 2 == 0
              ? 'Đáp án $i-$k'
              : 'Đáp án dài số $k của câu $i, đủ dài để chiếm cả một dòng in',
        ),
    ];

    for (final size in examPaperFontSizes) {
      test('no question is split across pages at $size pt', () async {
        final questions = mixed(60);
        final variant = _variant(60);
        final pages = readPdfPages(
          await _build(_paper(questions, variant, fontSize: size)),
        );
        expect(pages.length, greaterThan(2));
        final compactPages = [for (final p in pages) compact(p.join())];
        int pageOf(String s) {
          final hits = [
            for (final (i, p) in compactPages.indexed)
              if (p.contains(s)) i,
          ];
          expect(hits, hasLength(1), reason: s);
          return hits.single;
        }

        for (var i = 0; i < 60; i++) {
          final original = variant.questionOrder[i];
          final last = variant.optionOrders[i].last;
          final first = pageOf(compact('Câu ${i + 1}.'));
          final end = pageOf(
            compact('D. ${questions[original].options[last].content}'),
          );
          expect(end, first, reason: 'question ${i + 1}');
        }
      });
    }

    test('a question taller than a page may continue on the next', () async {
      final questions = [
        _question(0),
        _question(1, content: 'Câu rất dài\n${'dòng\n' * 120}'),
        _question(2),
      ];
      final pages = readPdfPages(await _build(_paper(questions, _variant(3))));
      expect(pages.length, greaterThanOrEqualTo(2));
      expect(compact(pages.last.join()), contains(compact('----- HẾT -----')));
    });
  });

  test('header, page count and footer on every page', () async {
    final questions = [for (var i = 0; i < 60; i++) _question(i)];
    final pages = readPdfPages(await _build(_paper(questions, _variant(60))));
    final n = pages.length;
    expect(n, greaterThan(1));
    final first = compact(pages.first.join());
    for (final s in [
      'SỞ GD&ĐT HÀ NỘI',
      'TRƯỜNG THPT CHU VĂN AN',
      'Tổ Toán – Tin',
      'KIỂM TRA GIỮA KỲ I',
      'Môn: Toán – Lớp 10',
      'Năm học 2026–2027',
      'Thời gian: 45 phút',
      '(Đề có $n trang)',
      'Mã đề 101',
      'SBD:',
    ]) {
      expect(first, contains(compact(s)), reason: s);
    }
    for (final (i, page) in pages.indexed) {
      expect(
        compact(page.join()),
        contains(compact('Mã đề 101 – Trang ${i + 1}/$n')),
      );
    }
    expect(compact(pages.last.join()), contains(compact('----- HẾT -----')));
  });

  test('a larger font size fits fewer questions on a page', () async {
    final questions = [
      for (var i = 0; i < 80; i++)
        _question(
          i,
          content:
              'Câu hỏi $i: trong mặt phẳng toạ độ Oxy, cho hai điểm A và B. '
              'Toạ độ trung điểm của đoạn thẳng AB là',
          option: (k) => 'Đáp án vừa phải số $k ($i)',
        ),
    ];
    Future<List<List<String>>> pages(double size) async => readPdfPages(
      await _build(_paper(questions, _variant(80), fontSize: size)),
    );
    // Questions on a full page (page 2: no header).
    int onPage2(List<List<String>> p) =>
        RegExp(r'Câu\d+\.').allMatches(compact(p[1].join())).length;
    final small = await pages(11);
    final large = await pages(13);
    expect(onPage2(large), lessThan(onPage2(small)));
    expect(large.length, greaterThan(small.length));
  });

  test('pictures are embedded; a missing one stops the build', () async {
    final png = img.encodePng(img.Image(width: 400, height: 200));
    final questions = [_question(0, imagePath: 'a.jpg'), _question(1)];
    final bytes = await _build(
      _paper(questions, _variant(2), images: {'a.jpg': png}),
    );
    expect(String.fromCharCodes(bytes), contains('/Subtype/Image'));
    expect(
      () => _paper(questions, _variant(2)),
      throwsA(isA<MissingPaperImage>()),
    );
  });

  group('optionColumns', () {
    const available = 500.0;
    const gap = 10.0;
    OptionMeasure w(double width, {bool image = false, bool lines = false}) =>
        OptionMeasure(width: width, hasImage: image, multiline: lines);

    test('4 when every option fits a quarter', () {
      expect(
        optionColumns(
          [w(50), w(60), w(117), w(40)],
          available: available,
          gap: gap,
        ),
        4,
      );
    });
    test('2 when one is wider than a quarter but all fit half', () {
      expect(
        optionColumns(
          [w(50), w(118), w(245), w(40)],
          available: available,
          gap: gap,
        ),
        2,
      );
    });
    test('1 when one is wider than half', () {
      expect(
        optionColumns(
          [w(50), w(246), w(10), w(40)],
          available: available,
          gap: gap,
        ),
        1,
      );
    });
    test('a picture takes at least half a line', () {
      expect(
        optionColumns(
          [w(50, image: true), w(10), w(10), w(10)],
          available: available,
          gap: gap,
        ),
        2,
      );
    });
    test('several lines take a whole line', () {
      expect(
        optionColumns(
          [w(10, lines: true), w(10), w(10), w(10)],
          available: available,
          gap: gap,
        ),
        1,
      );
    });
  });
}
