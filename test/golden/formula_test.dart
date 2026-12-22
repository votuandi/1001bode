import 'dart:convert';
import 'dart:ui' as ui;

import 'package:bode1001/core/pdf/exam_paper_pdf.dart';
import 'package:bode1001/core/pdf/formula_image.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/pdf/exam_paper_test_support.dart';
import '../core/pdf/pdf_text.dart';
import '../core/pdf/pdf_text_runs.dart';

const examples = [
  r'\frac{1}{2}+\sqrt{9}',
  r'x^2+y^2=z^2',
  r'\sqrt[3]{27}',
  r'a_{n+1}=a_n+d',
  r'90^\circ',
  r'S=\pi r^2',
  r'\vec{u}+\vec{v}',
  r'\overrightarrow{AB}',
  r'\Delta=b^2-4ac',
  r'\frac{-b\pm\sqrt{\Delta}}{2a}',
  r'|x-1|\le 3',
  r'x\in\mathbb{R}',
  r'A\cap B',
  r'A\cup B',
  r'a\ne 0',
  r'\sin^2 x+\cos^2 x=1',
  r'\tan x=\frac{\sin x}{\cos x}',
  r'\log_2 8=3',
  r'\ln e=1',
  r'e^{2x}',
  r'\lim_{x\to 0}\frac{\sin x}{x}',
  r'\int_0^1 x^2\,dx',
  r'\sum_{i=1}^n i',
  r"f'(x)=2x",
  r'\binom{n}{k}',
  r'n!',
  r'P(A\mid B)',
  r'\bar{x}',
  r'\sigma^2',
  r'\angle ABC',
  r'AB\perp CD',
  r'AB\parallel CD',
  r'\triangle ABC',
  r'\alpha+\beta=\pi',
  r'V=\frac{4}{3}\pi r^3',
  r'F=ma',
  r'v=\frac{s}{t}',
  r'E=mc^2',
  r'I=\frac{U}{R}',
  r'R=5\,\Omega',
  r'\lambda=\frac{v}{f}',
  r'T=2\pi\sqrt{\frac{l}{g}}',
  r'W=\frac{mv^2}{2}',
  r'Q=I^2Rt',
  r'g\approx9.8',
  r'\mathrm{H_2O}',
  r'\mathrm{CO_2}',
  r'\mathrm{Na}^{+}',
  r'2H_2+O_2\rightarrow 2H_2O',
  r'N_A=6.02\times10^{23}',
];

String inline(String tex) => r'$' + tex + r'$';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final manifest = jsonDecode(
      await rootBundle.loadString('FontManifest.json'),
    ) as List<dynamic>;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final family = entry['family'] as String;
      if (!family.contains('KaTeX')) continue;
      final loader = FontLoader(family);
      for (final font
          in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });
  test('US-39-AC1: printed glyphs for all 50 samples', () async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawColor(const ui.Color(0xffffffff), ui.BlendMode.src);
    for (final (i, tex) in examples.indexed) {
      final formula = await rasterFormula(tex, 12);
      final codec = await ui.instantiateImageCodec(formula.png);
      final image = (await codec.getNextFrame()).image;
      expect(image.width, lessThanOrEqualTo(600), reason: tex);
      expect(image.height, lessThanOrEqualTo(240), reason: tex);
      canvas.drawImage(
        image,
        ui.Offset(
          (i % 5) * 600 + (600 - image.width) / 2,
          (i ~/ 5) * 240 + (240 - image.height) / 2,
        ),
        ui.Paint(),
      );
      image.dispose();
      codec.dispose();
    }
    final picture = recorder.endRecording();
    final sheet = await picture.toImage(3000, 2400);
    addTearDown(sheet.dispose);
    picture.dispose();
    await expectLater(sheet, matchesGoldenFile('formula_samples.png'));
  });
  test('US-39-AC1: malformed formulas in either field prevent shuffle', () {
    for (final bad in [r'$\frac{1}{$', r'$\unknown{x}$', r'$x', r'$$']) {
      final question = sampleQuestion(0, content: bad);
      expect(isQuestionComplete(question), isFalse);
      final draft = QuestionDraft.fromQuestion(question)
          .withContent('Tính')
          .withOption(1, bad);
      expect(draft.isComplete, isFalse);
      expect(draft.isBlank, isFalse);
    }
  });
  test('unmatched currency marker remains printable legacy prose', () async {
    final paper = samplePaper([
      sampleQuestion(0, content: 'Giá là 5\$', option: (_) => 'Giá 5\$'),
    ], sampleVariant(1));
    final pdf = await buildSample(paper);
    expect(compactPdfText(pdf), contains(r'Giálà5$'));
    expect(r'Giá5$'.allMatches(compactPdfText(pdf)), hasLength(4));
  });
  for (final legacy in [
    r'Giá là $5',
    r'Giá 5$/kg',
    r'Tính $x',
    r'$\unknown$',
  ]) {
    test('print legacy text verbatim but reject new draft: $legacy', () async {
      final question = sampleQuestion(
        0,
        content: legacy,
        option: (_) => legacy,
      );
      expect(isQuestionComplete(question), isFalse);
      expect(QuestionDraft.fromQuestion(question).isComplete, isFalse);
      final pdf = await buildSample(samplePaper([question], sampleVariant(1)));
      final compact = legacy.replaceAll(' ', '');
      expect(compact.allMatches(compactPdfText(pdf)), hasLength(5));
    });
  }
  final rows = List.filled(100, 'x').join(r'\\');
  for (final (name, tex) in [
    ('200 letters', 'W' * 200),
    ('500 letters', 'W' * 500),
    ('100 rows', r'\begin{matrix}' + rows + r'\end{matrix}'),
  ]) {
    test('fit formula into question and answer cells: $name', () async {
      final question = sampleQuestion(
        0,
        content: inline(tex),
        option: (_) => inline(tex),
      );
      expect(isQuestionComplete(question), isTrue);
      final paper = samplePaper([question], sampleVariant(1), fontSize: 12);
      final pdf = await buildSample(paper);
      expect(readPdfPages(pdf), hasLength(1));
      expect(latin1.decode(pdf), matches(RegExp(r'/Subtype\s*/Image')));
      expect(compactPdfText(pdf), isNot(contains(r'$')));
    });
  }
  test(
    'US-39-AC1/3: 50 formulas in a 40-question PDF under 6 seconds',
    () async {
      expect(examples, hasLength(50));
      final paper = samplePaper([
        for (var i = 0; i < 40; i++)
          sampleQuestion(
            i,
            content: 'Tính ${inline(examples[i])}',
            option: (k) => inline(examples[(40 + i + k) % 50]),
          ),
      ], sampleVariant(40));
      final watch = Stopwatch()..start();
      final bytes = await renderExamPaperInIsolate(paper, examFonts());
      watch.stop();
      // ignore: avoid_print, measured for US-39 development evidence.
      print('US-39 40 questions: ${watch.elapsedMilliseconds} ms');
      expect(watch.elapsedMilliseconds, lessThan(6000));
      expect(
        RegExp(r'/Subtype\s*/Image').allMatches(latin1.decode(bytes)).length,
        greaterThanOrEqualTo(50),
      );
    },
  );
  test(
    'US-39-AC2: answer rows use rendered widths for 4/2/1 columns',
    () async {
      for (final (tex, rows) in [
        (r'\frac{123}{456}', 1),
        ('x' * 22, 2),
        ('x' * 42, 4),
      ]) {
        final pdf = await buildSample(
          samplePaper([
            sampleQuestion(
              0,
              content: r'Tính $x$ và $y$',
              option: (_) => inline(tex),
            ),
          ], sampleVariant(1)),
        );
        final words = readPdfPages(pdf).single;
        expect(words.join(), isNot(contains(r'$')));
        final runs = readTextRuns(pdf, 297);
        expect(runs.length, words.length);
        final labels = [
          for (final (i, w) in words.indexed)
            if (['A.', 'B.', 'C.', 'D.'].contains(w))
              runs[i].baselineMm.round(),
        ];
        expect(labels, hasLength(4));
        expect(labels.toSet(), hasLength(rows));
      }
    },
  );
}
