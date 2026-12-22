import 'package:bode1001/domain/paste_parser.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kinds of the problems of [q], for compact expectations.
List<(PasteProblemKind, int?)> _problems(PastedQuestion q) => [
  for (final p in q.problems) (p.kind, p.option),
];

void _expectValid(
  PastedQuestion q, {
  required String content,
  required List<String> options,
  required int correct,
}) {
  expect(q.problems, isEmpty, reason: 'problems of "${q.draft.content}"');
  expect(q.draft.content, content);
  expect(q.draft.options, options);
  expect(q.draft.correctIndex, correct);
}

void main() {
  test('invalid formulas identify the question and option', () {
    final q = parsePastedQuestions('Câu 1. Tính \$x\n*A. a\nB. \$y\nC. c\nD. d')
        .single;
    expect(q.isValid, isFalse);
    expect(q.problems.map((p) => p.option), [null, 1]);
  });
  group('US-15-AC1: question and answer markers', () {
    test('reads the documented syntax', () {
      final result = parsePastedQuestions(
        'Câu 1. Tập xác định của hàm số y = √(x − 1) là:\n'
        'A. (−∞; 1]\n'
        '*B. [1; +∞)\n'
        'C. (1; +∞)\n'
        'D. ℝ',
      );
      expect(result, hasLength(1));
      expect(result.single.number, 1);
      _expectValid(
        result.single,
        content: 'Tập xác định của hàm số y = √(x − 1) là:',
        options: ['(−∞; 1]', '[1; +∞)', '(1; +∞)', 'ℝ'],
        correct: 1,
      );
    });

    test('accepts "Câu 1.", "Câu 1:", "1." and "1)" as question starts', () {
      final result = parsePastedQuestions(
        'Câu 1. Một\nA. a\n*B. b\nC. c\nD. d\n'
        'Câu 2: Hai\n*A. a\nB. b\nC. c\nD. d\n'
        '3. Ba\nA. a\nB. b\n*C. c\nD. d\n'
        '4) Bốn\nA. a\nB. b\nC. c\n*D. d',
      );
      expect(
        [for (final q in result) q.draft.content],
        ['Một', 'Hai', 'Ba', 'Bốn'],
      );
      expect([for (final q in result) q.number], [1, 2, 3, 4]);
      expect([for (final q in result) q.draft.correctIndex], [1, 0, 2, 3]);
      expect(result.every((q) => q.isValid), isTrue);
    });

    test('accepts "A.", "A)" and "a." as answer markers', () {
      final result = parsePastedQuestions(
        'Câu 1. Một\nA) 1\n*B) 2\nC) 3\nD) 4\n'
        'Câu 2. Hai\na. 1\nb. 2\n*c. 3\nd. 4\n'
        'Câu 3. Ba\na) 1\nb) 2\nc) 3\n*d) 4',
      );
      for (final (i, q) in result.indexed) {
        _expectValid(
          q,
          content: ['Một', 'Hai', 'Ba'][i],
          options: ['1', '2', '3', '4'],
          correct: i + 1,
        );
      }
    });

    test('ignores missing or extra spaces around markers', () {
      final result = parsePastedQuestions(
        '   Câu1.Năm   nay   là năm nào?  \n'
        'A.2024\n'
        '  B .   2025   \n'
        '* C.2026\n'
        'D.    2027\n'
        'Câu   2   :  Hai\n'
        'A )x\n'
        'B)y\n'
        'C)z\n'
        '*D)t',
      );
      _expectValid(
        result[0],
        content: 'Năm nay là năm nào?',
        options: ['2024', '2025', '2026', '2027'],
        correct: 2,
      );
      _expectValid(
        result[1],
        content: 'Hai',
        options: ['x', 'y', 'z', 't'],
        correct: 3,
      );
    });

    test('takes the correct answer from an "Đáp án: C" line', () {
      final result = parsePastedQuestions(
        'Câu 1. Một\nA. 1\nB. 2\nC. 3\nD. 4\nĐáp án: C\n'
        'Câu 2. Hai\nA. 1\nB. 2\nC. 3\nD. 4\nĐÁP ÁN: a\n'
        'Câu 3. Ba\nA. 1\nB. 2\nC. 3\nD. 4\nĐáp án D.',
      );
      expect([for (final q in result) q.draft.correctIndex], [2, 0, 3]);
      expect(result.every((q) => q.isValid), isTrue);
    });

    test('does not split a decimal number into a question start', () {
      final result = parsePastedQuestions(
        'Câu 1. Giá trị của biểu thức là\n1.5 + 2\nA. 3\n*B. 3.5\nC. 4\nD. 5',
      );
      expect(result, hasLength(1));
      expect(result.single.draft.content, 'Giá trị của biểu thức là\n1.5 + 2');
    });
  });

  group('US-15-AC2: line breaks inside the question', () {
    test('keeps every line of the question content', () {
      final result = parsePastedQuestions(
        'Câu 1. Cho các mệnh đề sau:\n'
        '(1) 2 là số nguyên tố.\n'
        '(2) 9 là số chính phương.\n'
        'Số mệnh đề đúng là:\n'
        'A. 0\nB. 1\n*C. 2\nD. 3',
      );
      _expectValid(
        result.single,
        content:
            'Cho các mệnh đề sau:\n'
            '(1) 2 là số nguyên tố.\n'
            '(2) 9 là số chính phương.\n'
            'Số mệnh đề đúng là:',
        options: ['0', '1', '2', '3'],
        correct: 2,
      );
    });

    test('content may start on the line after "Câu 1."', () {
      final result = parsePastedQuestions(
        'Câu 1.\nĐọc đoạn thơ sau:\nMọc giữa dòng sông xanh\n'
        'Một bông hoa tím biếc\nTác giả là ai?\n'
        'A. Thanh Hải\nB. Tố Hữu\nC. Huy Cận\nD. Xuân Diệu\nĐáp án: A',
      );
      _expectValid(
        result.single,
        content:
            'Đọc đoạn thơ sau:\nMọc giữa dòng sông xanh\n'
            'Một bông hoa tím biếc\nTác giả là ai?',
        options: ['Thanh Hải', 'Tố Hữu', 'Huy Cận', 'Xuân Diệu'],
        correct: 0,
      );
    });

    test('a numbered list inside the question is not a new question', () {
      final result = parsePastedQuestions(
        'Câu 5. Xét các phát biểu:\n1) Nước sôi ở 100 °C.\n2) Băng tan ở 0 °C.\n'
        'Phát biểu đúng là:\nA. Chỉ 1)\nB. Chỉ 2)\n*C. Cả hai\nD. Không có',
      );
      expect(result, hasLength(1));
      expect(
        result.single.draft.content,
        'Xét các phát biểu:\n1) Nước sôi ở 100 °C.\n2) Băng tan ở 0 °C.\n'
        'Phát biểu đúng là:',
      );
      expect(result.single.isValid, isTrue);
    });
  });

  group('US-15-AC3: no correct answer is an error, never a guess', () {
    test('a question without * or "Đáp án" is marked, nothing chosen', () {
      final q = parsePastedQuestions('Câu 1. Một\nA. 1\nB. 2\nC. 3\nD. 4')
          .single;
      expect(q.draft.correctIndex, isNull);
      expect(q.isValid, isFalse);
      expect(_problems(q), [(PasteProblemKind.missingCorrect, null)]);
    });

    test('two answers marked with * is an error, nothing chosen', () {
      final q = parsePastedQuestions('Câu 1. Một\n*A. 1\nB. 2\n*C. 3\nD. 4')
          .single;
      expect(q.draft.correctIndex, isNull);
      expect(_problems(q), [(PasteProblemKind.multipleCorrect, null)]);
    });

    test('* and "Đáp án" that disagree are an error, nothing chosen', () {
      final q = parsePastedQuestions(
        'Câu 1. Một\nA. 1\n*B. 2\nC. 3\nD. 4\nĐáp án: C',
      ).single;
      expect(q.draft.correctIndex, isNull);
      expect(_problems(q), [(PasteProblemKind.conflictingAnswer, null)]);
    });

    test('* and "Đáp án" that agree are fine', () {
      final q = parsePastedQuestions(
        'Câu 1. Một\nA. 1\n*B. 2\nC. 3\nD. 4\nĐáp án: B',
      ).single;
      expect(q.isValid, isTrue);
      expect(q.draft.correctIndex, 1);
    });

    test('a missing answer and missing content are reported', () {
      final result = parsePastedQuestions(
        'Câu 7. Cho hai tập hợp A = [1; 5) và B = (3; 7]. Tập A ∩ B là:\n'
        '*A. (3; 5)\nB. [1; 7]\nC. (3; 5]\n'
        'Câu 8.\nA. 1\n*B. 2\nC. 3\nD. 4',
      );
      expect(_problems(result[0]), [(PasteProblemKind.missingOption, 3)]);
      expect(result[0].draft.correctIndex, 0);
      expect(_problems(result[1]), [(PasteProblemKind.missingContent, null)]);
    });

    test('a fifth answer or a repeated letter is reported', () {
      final result = parsePastedQuestions(
        'Câu 1. Một\nA. 1\n*B. 2\nC. 3\nD. 4\nE. 5\n'
        'Câu 2. Hai\nA. 1\n*B. 2\nB. 3\nD. 4',
      );
      expect(_problems(result[0]), [(PasteProblemKind.extraOption, 4)]);
      expect(_problems(result[1]), [
        (PasteProblemKind.duplicateOption, 1),
        (PasteProblemKind.missingOption, 2),
      ]);
    });

    test('editing a question replaces what was read', () {
      final q = parsePastedQuestions('Câu 7. Bảy\n*A. 1\nB. 2\nC. 3').single;
      expect(q.isValid, isFalse);
      final fixed = q.edited(q.draft.withOption(3, '4'));
      expect(fixed.isValid, isTrue);
      expect(fixed.number, 7);
      expect(fixed.draft.options, ['1', '2', '3', '4']);
    });
  });

  group('US-15-AC4: text copied from Word', () {
    test('Windows line breaks, tabs and non-breaking spaces', () {
      final result = parsePastedQuestions(
        'Câu 1.\tCho tập A = {1;\u00a02;\u00a03}. Số tập con của A là:\r\n'
        'A.\t3\r\n'
        'B.\t6\r\n'
        'C.\t7\r\n'
        '*D.\t8\r\n'
        '\r\n'
        'Câu 2:\u00a0Tập nghiệm của bất phương trình 2x − 4 > 0 là:\r\n'
        'A.\u00a0(−∞; 2)\r\n'
        'B.\u00a0(2; +∞)\r\n'
        'C.\u00a0[2; +∞)\r\n'
        'D.\u00a0(−∞; −2)\r\n'
        'Đáp án:\u00a0B\r\n',
      );
      _expectValid(
        result[0],
        content: 'Cho tập A = {1; 2; 3}. Số tập con của A là:',
        options: ['3', '6', '7', '8'],
        correct: 3,
      );
      _expectValid(
        result[1],
        content: 'Tập nghiệm của bất phương trình 2x − 4 > 0 là:',
        options: ['(−∞; 2)', '(2; +∞)', '[2; +∞)', '(−∞; −2)'],
        correct: 1,
      );
    });

    test('answers laid out on one line separated by tabs', () {
      final result = parsePastedQuestions(
        'Câu 1. Số tập con của A = {1; 2; 3} là:\r\n'
        'A. 3\tB. 6\t*C. 8\tD. 9\r\n'
        'Câu 2. Hai\r\n'
        'A. 1        B. 2\r\n'
        'C. 3        *D. 4\r\n',
      );
      _expectValid(
        result[0],
        content: 'Số tập con của A = {1; 2; 3} là:',
        options: ['3', '6', '8', '9'],
        correct: 2,
      );
      _expectValid(
        result[1],
        content: 'Hai',
        options: ['1', '2', '3', '4'],
        correct: 3,
      );
    });

    test('a soft line break (Shift+Enter) and invisible characters', () {
      final result = parsePastedQuestions(
        '\ufeffCâu 1. Dòng một\u000bDòng hai\u200b\r\n'
        'A. 1\r\n*B. 2\r\nC. 3\r\nD. 4',
      );
      _expectValid(
        result.single,
        content: 'Dòng một\nDòng hai',
        options: ['1', '2', '3', '4'],
        correct: 1,
      );
    });

    test('Vietnamese typed with combining accents (Zalo, some fonts)', () {
      final result = parsePastedQuestions(
        'Ca\u0302u 1. Một\nA. 1\nB. 2\nC. 3\nD. 4\n'
        'Đa\u0301p a\u0301n: D',
      );
      expect(result.single.number, 1);
      expect(result.single.draft.correctIndex, 3);
      expect(result.single.isValid, isTrue);
    });

    test('a title before the first question is not a question', () {
      final result = parsePastedQuestions(
        'ĐỀ KIỂM TRA 15 PHÚT – TOÁN 10\r\nThời gian: 15 phút\r\n\r\n'
        'Câu 1. Một\r\nA. 1\r\n*B. 2\r\nC. 3\r\nD. 4\r\n',
      );
      expect(result, hasLength(1));
      expect(result.single.draft.content, 'Một');
    });

    test('a single question without a number', () {
      final result = parsePastedQuestions(
        'Thủ đô của Việt Nam là\nA. Hà Nội\nB. Huế\nC. Đà Nẵng\nD. TP HCM\n'
        'Đáp án: A',
      );
      expect(result.single.number, isNull);
      _expectValid(
        result.single,
        content: 'Thủ đô của Việt Nam là',
        options: ['Hà Nội', 'Huế', 'Đà Nẵng', 'TP HCM'],
        correct: 0,
      );
    });

    test('an explanation after "Đáp án" is not part of the question', () {
      final result = parsePastedQuestions(
        'Câu 1. Một\nA. 1\nB. 2\nC. 3\nD. 4\nĐáp án: B\n'
        'Lời giải: vì 2 là số nguyên tố chẵn duy nhất.\n'
        'Câu 2. Hai\n*A. 1\nB. 2\nC. 3\nD. 4',
      );
      expect(result, hasLength(2));
      expect(result[0].draft.options[3], '4');
      expect(result.every((q) => q.isValid), isTrue);
    });

    test('twenty questions in a row', () {
      final text = StringBuffer();
      for (var i = 1; i <= 20; i++) {
        text.write('Câu $i. Nội dung $i\r\nA. a$i\r\n');
        text.write(i == 7 ? 'B. b$i\r\n*C. c$i\r\n' : '*B. b$i\r\nC. c$i\r\n');
        if (i != 7) text.write('D. d$i\r\n');
      }
      final result = parsePastedQuestions(text.toString());
      expect(result, hasLength(20));
      expect(result.where((q) => q.isValid), hasLength(19));
      expect(result[6].number, 7);
      expect(_problems(result[6]), [(PasteProblemKind.missingOption, 3)]);
    });

    test('empty or blank text has no questions', () {
      expect(parsePastedQuestions(''), isEmpty);
      expect(parsePastedQuestions(' \r\n\t\r\n'), isEmpty);
    });
  });
}
