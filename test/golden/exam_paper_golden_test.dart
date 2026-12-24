import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/core/pdf/exam_package_pdf.dart';
import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:bode1001/domain/exam_parts.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/features/pdf/export/export_options.dart';
import 'package:bode1001/features/pdf/export/export_package_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/pdf/exam_paper_test_support.dart';
import '../core/pdf/pdf_text.dart';

// Golden of the sample exam paper (US-20): the text drawn on each page, in
// drawing order. It pins the header, the question and option order, where
// pages break and the footer. The host has no pdfium to raster the PDF; the
// raster is checked on the emulator (integration_test/exam_paper_pdf_test.dart).
// Update: fvm flutter test --update-goldens test/golden

void main() {
  test('US-40-AC2 refuses a passage larger than a page', () async {
    final questions = [
      for (var i = 0; i < 2; i++)
        sampleQuestion(i, groupId: 'g', passage: 'Dòng văn bản\n' * 100),
    ];
    await expectLater(
      buildSample(samplePaper(questions, sampleVariant(2))),
      throwsA(isA<PassageTooLong>()),
    );
  });
  test('US-40-AC2 passage travels with the first printed question', () async {
    for (final size in examPaperFontSizes) {
      final questions = [
        for (var i = 0; i < 12; i++)
          sampleQuestion(
            i,
            groupId: i < 2 ? 'g' : null,
            passage: i < 2 ? 'ĐOẠN CHUNG' : null,
            content: i == 1 ? "CÂU ĐẦU${'\nDòng văn bản' * 12}" : null,
          ),
      ];
      final pages = readPdfPages(
        await buildSample(
          samplePaper(questions, sampleVariant(12), fontSize: size),
        ),
      ).map((p) => p.join(' ')).toList();
      expect(pages.length, greaterThan(1));
      final page = pages.singleWhere((p) => p.contains('CÂU ĐẦU'));
      expect(page, contains('ĐOẠN CHUNG'));
      expect(page, contains('từ câu 11 đến câu 12'));
      expect('ĐOẠN CHUNG'.allMatches(pages.join()).length, 1);
    }
  });

  for (final size in examPaperFontSizes) {
    test(
      'sample paper, 40 questions, code 101, $size pt matches golden',
      () async {
        final questions = [
          for (var i = 0; i < 40; i++)
            sampleQuestion(
              i,
              content: switch (i % 4) {
                0 => 'Giá trị nhỏ nhất của hàm số y = x² − 4x + 5 (câu $i) là',
                1 =>
                  'Tập nghiệm của bất phương trình 2x − 4 > 0 (câu $i) là '
                      'tập hợp nào trong các tập hợp sau đây?',
                2 => 'Câu $i:\nDòng thứ hai giữ nguyên.\nDòng thứ ba.',
                _ => 'Cho góc 30°, x ≤ ½ và y ≥ 2. Câu $i đúng khi nào?',
              },
              option: (k) => switch (i % 3) {
                0 => '${k + i}',
                1 => '(${k - 2}; +∞) – đáp án $k',
                _ =>
                  'Một đáp án dài để mỗi đáp án nằm một dòng riêng, số $k '
                      'của câu $i',
              },
            ),
        ];
        final bytes = await buildSample(
          samplePaper(questions, sampleVariant(40), fontSize: size),
        );
        _expectGolden('exam_paper_q40_${size.round()}pt.json', bytes);
      },
    );
  }

  // US-60: the three parts, with a passage and a picture-free mix of short
  // and long statements.
  for (final size in examPaperFontSizes) {
    test('"3 phần" paper 12/4/6, code 101, $size pt matches golden', () async {
      final questions = [
        for (final q in partQuestions(_counts))
          partQuestion(
            q.question.type,
            q.question.position,
            content: switch (q.question.type) {
              QuestionType.mcq4 =>
                'Giá trị nhỏ nhất của hàm số y = x² − 4x + 5 '
                    '(câu ${q.question.position}) là',
              QuestionType.trueFalse =>
                'Cho hàm số y = x³ − 3x (câu ${q.question.position}). Xét '
                    'tính đúng sai của các khẳng định sau:',
              QuestionType.shortAnswer =>
                'Một vật chuyển động với vận tốc v(t) = 3t² + 2t (m/s). '
                    'Quãng đường vật đi được trong 2 giây đầu là bao nhiêu '
                    'mét (câu ${q.question.position})?',
            },
            option: (k) => q.question.type == QuestionType.mcq4
                ? '${q.question.position + k}'
                : k == 2
                ? 'Đồ thị hàm số cắt trục hoành tại ba điểm phân biệt và nhận '
                      'gốc toạ độ làm tâm đối xứng, ý $k của câu '
                      '${q.question.position}.'
                : 'Hàm số đồng biến trên khoảng ($k; +∞).',
            groupId: q.question.position >= 20 ? 'g' : null,
            passage: q.question.position >= 20 ? 'Đoạn dẫn chung.' : null,
          ),
      ];
      final bytes = await buildSample(partPaper(questions, fontSize: size));
      _expectGolden('exam_paper_three_parts_${size.round()}pt.json', bytes);
    });
  }

  test('"3 phần" answer key of 10 codes matches golden', () async {
    final questions = partQuestions(_counts);
    final codes = [for (var c = 101; c < 111; c++) c];
    final files = await buildExamPackage(
      examPackageRequest(
        examSet: threePartExamSet,
        printHeader: samplePrintHeader,
        variants: [for (final c in codes) partVariant(questions, code: c)],
        questions: questions,
        images: const {},
        l10n: examL10n,
        options: ExportOptions(codes: codes, kind: ExamPackageKind.sheetsOnly),
      ),
      examFonts(),
      compress: false,
    );
    _expectGolden('answer_key_three_parts.json', files.last.bytes);
  });
}

const _counts = SheetPartCounts(
  multipleChoice: 12,
  trueFalse: 4,
  shortAnswer: 6,
);

void _expectGolden(String name, Uint8List bytes) {
  final actual =
      '${const JsonEncoder.withIndent('  ').convert([for (final p in readPdfPages(bytes)) p.join(' ')])}\n';
  final file = File('test/golden/$name');
  if (autoUpdateGoldenFiles) file.writeAsStringSync(actual);
  expect(actual, file.readAsStringSync());
}
