import 'package:bode1001/domain/short_answer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('US-54-AC3 isValidShortAnswer', () {
    for (final answer in [
      '0', '7', '12', '2026', '0,5', '0,50', '12,5', '-1', '-123', '-1,5', //
    ]) {
      test('accepts "$answer"', () => expect(isValidShortAnswer(answer), true));
    }

    for (final answer in [
      '', '-', ',', '12345', '-1234', '-1,25', '12,34', // empty or too long
      ',5', '5,', '-,5', '-5,', // comma not between two digits
      '1,,2', '1,2,', // more than one comma
      '--1', '1-', '1-2', '1,-2', // minus not in front, or twice
      '0.5', ' 1', '1 ', '1\n', '+1', '1/2', '1a', '−1', '١', // other signs
    ]) {
      test(
        'refuses ${Uri.encodeComponent(answer)}',
        () => expect(isValidShortAnswer(answer), false),
      );
    }

    test('agrees with the rule on every string of up to 5 symbols', () {
      // The story's rule written out, against the implementation.
      bool byTheRule(String s) {
        final minus = '-'.allMatches(s).length;
        final comma = s.indexOf(',');
        bool digit(int i) =>
            i >= 0 && i < s.length && '0123456789'.contains(s[i]);
        return s.isNotEmpty &&
            !s.contains('.') &&
            s.length <= 4 &&
            s.split('').any('0123456789'.contains) &&
            (minus == 0 || (minus == 1 && s.startsWith('-'))) &&
            (comma < 0 ||
                (comma == s.lastIndexOf(',') &&
                    digit(comma - 1) &&
                    digit(comma + 1)));
      }

      var layer = [''];
      for (var length = 0; length <= 5; length++) {
        for (final s in layer) {
          expect(isValidShortAnswer(s), byTheRule(s), reason: '"$s"');
        }
        layer = [
          for (final s in layer)
            for (final c in const ['0', '7', '-', ',', '.']) '$s$c',
        ];
      }
    });
  });

  test('symbols of the sheet columns: digits, minus, comma', () {
    expect(shortAnswerSymbols, hasLength(12));
    expect(shortAnswerSymbols[7], '7');
    expect(shortAnswerSymbols[10], '-');
    expect(shortAnswerSymbols[11], ',');
  });
}
