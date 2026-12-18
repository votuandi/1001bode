import 'dart:convert';
import 'dart:io';

import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/pdf/exam_paper_test_support.dart';
import '../core/pdf/pdf_text.dart';

// Golden of the sample exam paper (US-20): the text drawn on each page, in
// drawing order. It pins the header, the question and option order, where
// pages break and the footer. The host has no pdfium to raster the PDF; the
// raster is checked on the emulator (integration_test/exam_paper_pdf_test.dart).
// Update: fvm flutter test --update-goldens test/golden

void main() {
  for (final size in examPaperFontSizes) {
    test('sample paper, 40 questions, code 101, $size pt matches golden', () async {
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
      final pages = readPdfPages(
        await buildSample(
          samplePaper(questions, sampleVariant(40), fontSize: size),
        ),
      );
      final actual =
          '${const JsonEncoder.withIndent('  ').convert([for (final p in pages) p.join(' ')])}\n';
      final file = File('test/golden/exam_paper_q40_${size.round()}pt.json');
      if (autoUpdateGoldenFiles) {
        file.writeAsStringSync(actual);
      }
      expect(actual, file.readAsStringSync());
    });
  }
}
