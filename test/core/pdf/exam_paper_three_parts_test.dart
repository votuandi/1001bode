import 'dart:convert';
import 'dart:typed_data';

import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:bode1001/domain/exam_parts.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant_preview.dart';
import 'package:bode1001/features/pdf/exam_paper_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'exam_paper_test_support.dart';
import 'pdf_text.dart';

const _titles = ['PHẦN I.', 'PHẦN II.', 'PHẦN III.'];

/// Text of each page without white space.
List<String> _pages(Uint8List bytes) => [
  for (final p in readPdfPages(bytes)) compact(p.join()),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('US-60-AC1: the paper prints the stored order of all three parts, '
      'numbered from 1 in each', () async {
    final questions = partQuestions(
      const SheetPartCounts(multipleChoice: 12, trueFalse: 4, shortAnswer: 6),
    );
    for (final code in [101, 102, 103]) {
      final v = partVariant(questions, code: code);
      final text = _pages(await buildSample(partPaper(questions, variant: v)))
          .map((p) => p.replaceAll(RegExp('Mãđề$code–Trang\\d+/\\d+'), ''))
          .join();
      final expected = StringBuffer();
      void question(int number, int position) =>
          expected.write('Câu $number. Nội dung gốc $position.');
      expected.write(
        'PHẦN I. Câu trắc nghiệm nhiều phương án lựa chọn. Thí sinh trả lời '
        'từ câu 1 đến câu 12. Mỗi câu chỉ chọn một phương án.',
      );
      for (final (i, q) in v.questionOrder.indexed) {
        question(i + 1, q);
        for (final (k, o) in v.optionOrders[i].indexed) {
          expected.write('${'ABCD'[k]}. Ý $q-$o.');
        }
      }
      expected.write(
        'PHẦN II. Câu trắc nghiệm đúng sai. Thí sinh trả lời từ câu 1 đến '
        'câu 4. Ở mỗi ý a), b), c), d) của mỗi câu, chọn đúng hoặc sai.',
      );
      for (final (i, q) in v.trueFalse!.questionOrder.indexed) {
        question(i + 1, q);
        for (final (k, o) in v.trueFalse!.statementOrders[i].indexed) {
          expected.write('${'abcd'[k]}) Ý $q-$o.');
        }
      }
      expected.write(
        'PHẦN III. Câu trắc nghiệm trả lời ngắn. Thí sinh trả lời từ câu 1 '
        'đến câu 6. Ghi và tô đáp số vào phiếu trả lời.',
      );
      for (final (i, q) in v.shortAnswer!.questionOrder.indexed) {
        question(i + 1, q);
      }
      expected.write('----- HẾT -----');
      // Nothing else: no answer, no place to write one.
      expect(text, endsWith(compact('$expected')));
      expect('PHẦN'.allMatches(text), hasLength(3));
    }
  });

  test('a part without questions is not printed', () async {
    final questions = partQuestions(
      const SheetPartCounts(trueFalse: 1, shortAnswer: 2),
    );
    final text = _pages(await buildSample(partPaper(questions))).join();
    expect(text, isNot(contains(compact('PHẦN I. '))));
    expect(text, contains(compact('Thí sinh trả lời câu 1. Ở mỗi ý')));
    expect(text, contains(compact('PHẦN III. ')));
  });

  test(
    'US-60-AC2: wherever the page ends, a part title is on the page of its '
    'first question and a question with its statements stays whole',
    () async {
      final seen = <int>{};
      for (var lines = 0; lines < 60; lines += 2) {
        final questions = [
          partQuestion(QuestionType.mcq4, 0, content: 'Dòng\n' * lines),
          for (var i = 1; i < 4; i++)
            partQuestion(
              QuestionType.trueFalse,
              i,
              option: (k) => 'BẮT$i$k ${'mệnh đề dài ' * 12} KẾT$i$k',
            ),
          partQuestion(QuestionType.shortAnswer, 4, content: 'ĐÁP SỐ 4'),
          partQuestion(QuestionType.shortAnswer, 5, content: 'ĐÁP SỐ 5'),
        ];
        final pages = _pages(await buildSample(partPaper(questions)));
        String pageOf(String s) => pages.singleWhere(
          (p) => p.contains(compact(s)),
          orElse: () => fail('$lines lines: "$s" is not on one page'),
        );
        for (final (title, first) in [
          ('PHẦN II.', 'BẮT30'),
          ('PHẦN III.', 'ĐÁP SỐ 5'),
        ]) {
          final page = pageOf(title);
          seen.add(pages.indexOf(page));
          expect(page, same(pageOf(first)), reason: '$lines lines, $title');
          expect(
            page.indexOf(compact(title)),
            lessThan(page.indexOf(compact(first))),
          );
        }
        for (var i = 1; i < 4; i++) {
          for (var k = 0; k < 4; k++) {
            expect(pageOf('BẮT$i$k'), same(pageOf('KẾT$i$k')));
            expect(pageOf('BẮT$i$k'), same(pageOf('BẮT${i}0')));
          }
        }
      }
      // The sweep did move the titles over a page end.
      expect(seen.length, greaterThan(1));
    },
  );

  test('US-60-AC2: a Đúng/Sai question longer than a page breaks between '
      'statements, its title still above its first line', () async {
    for (var lines = 0; lines < 50; lines += 5) {
      final questions = [
        partQuestion(QuestionType.mcq4, 0, content: 'Dòng\n' * lines),
        partQuestion(
          QuestionType.trueFalse,
          1,
          content: 'ĐỀ BÀI ${'dữ kiện của bài toán ' * 40}',
          option: (k) => 'BẮT$k ${'mệnh đề rất dài ' * 75} KẾT$k',
        ),
      ];
      final pages = _pages(await buildSample(partPaper(questions)));
      int pageOf(String s) => pages.indexWhere((p) => p.contains(compact(s)));
      expect(pageOf('BẮT0'), isNonNegative);
      expect(
        {for (var k = 0; k < 4; k++) pageOf('BẮT$k')}.length,
        greaterThan(1),
      );
      for (var k = 0; k < 4; k++) {
        expect(pageOf('BẮT$k'), pageOf('KẾT$k'), reason: '$lines lines, $k');
      }
      expect(pageOf('PHẦN II.'), pageOf('ĐỀ BÀI'), reason: '$lines lines');
    }
  });

  test('US-60-AC3: pictures, formulas and a shared passage print in every '
      'part', () async {
    Uint8List picture(int shade) => img.encodePng(
      img.Image(width: 40, height: 20)..clear(img.ColorRgb8(shade, 0, 0)),
    );
    final types = [
      QuestionType.mcq4,
      QuestionType.trueFalse,
      QuestionType.shortAnswer,
    ];
    final questions = [
      for (final (t, type) in types.indexed)
        for (var i = 0; i < 3; i++)
          partQuestion(
            type,
            t * 3 + i,
            content: 'Gốc ${t * 3 + i}: \$x^{${t * 3 + i}}\$ .',
            option: (k) => 'Ý ${t * 3 + i}-$k \$y_{${t * 3 + i}}\$ .',
            imagePath: i == 0 ? 'q$t.png' : null,
            optionImagePath: i == 0 && type != QuestionType.shortAnswer
                ? 'o$t.png'
                : null,
            groupId: i < 2 ? 'g$t' : null,
            passage: i < 2 ? 'ĐOẠN DẪN $t' : null,
          ),
    ];
    final images = {
      for (var t = 0; t < 3; t++) ...{
        'q$t.png': picture(40 + t),
        'o$t.png': picture(80 + t),
      },
    };
    expect(paperImagePaths(questions), {
      'q0.png',
      'q1.png',
      'q2.png',
      'o0.png',
      'o1.png',
    });
    final bytes = await buildSample(partPaper(questions, images: images));
    final text = _pages(bytes).join();
    final starts = [for (final t in _titles) text.indexOf(compact('$t Câu'))];
    for (var t = 0; t < 3; t++) {
      final part = text.substring(starts[t], t == 2 ? null : starts[t + 1]);
      // Printed back to front: the group is questions 2 and 3 of its part.
      expect(
        part,
        contains(
          compact(
            'Đọc đoạn văn sau và trả lời từ câu 2 đến câu 3 ĐOẠN DẪN $t '
            'Câu 2. Gốc ${t * 3 + 1}:',
          ),
        ),
      );
      expect('ĐOẠNDẪN'.allMatches(part), hasLength(1));
      expect(part, isNot(contains(r'$')));
    }
    // 5 pictures; a formula in each question, option and statement.
    final drawn = RegExp(r'/I\d+ Do').allMatches(latin1.decode(bytes));
    expect(drawn, hasLength(5 + 9 + 6 * 4));
  });

  group('refused rather than printed wrong', () {
    final questions = [
      for (var i = 0; i < 3; i++)
        partQuestion(
          QuestionType.trueFalse,
          i,
          groupId: i < 2 ? 'g' : null,
          passage: i < 2 ? 'ĐOẠN' : null,
        ),
    ];

    test('a passage group split in Phần II', () {
      final split = [questions[0], questions[2].at(1), questions[1].at(2)];
      expect(() => partPaper(split), throwsA(isA<VariantMismatch>()));
    });

    test('a picture of a statement that is missing', () {
      expect(
        () => partPaper([
          partQuestion(QuestionType.trueFalse, 0, optionImagePath: 'x.png'),
        ]),
        throwsA(isA<MissingPaperImage>()),
      );
    });

    test('a passage longer than a page in Phần III', () async {
      final long = [
        for (var i = 0; i < 2; i++)
          partQuestion(
            QuestionType.shortAnswer,
            i,
            groupId: 'g',
            passage: 'Dòng\n' * 100,
          ),
      ];
      await expectLater(
        buildSample(partPaper(long)),
        throwsA(isA<PassageTooLong>()),
      );
    });

    test('a variant of the other kind of set', () {
      expect(
        () => partPaper(questions, variant: sampleVariant(3)),
        throwsA(isA<VariantMismatch>()),
      );
      expect(
        () => samplePaper(questions, partVariant(questions)),
        throwsA(isA<VariantMismatch>()),
      );
    });
  });
}

extension on QuestionWithOptions {
  QuestionWithOptions at(int position) => partQuestion(
    question.type,
    position,
    groupId: question.groupId,
    passage: question.passage,
  );
}
