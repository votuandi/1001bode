import 'package:bode1001/domain/option_lock_hint.dart';
import 'package:bode1001/domain/option_lock_phrases.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('US-14 answers that name other answers', () {
    for (final text in [
      'Cả A và B đều đúng',
      'cả B và D',
      'A, B đều đúng',
      'A và C đều sai',
      'Tất cả các đáp án trên',
      'Tất cả các phương án trên đều đúng',
      'Không có đáp án nào đúng',
      'Không có phương án nào',
      'Cả ba đáp án trên',
      'Các đáp án trên đều sai',
      'Cả  A   và  B', // extra spaces
      'CẢ A VÀ B', // capitals
    ]) {
      test('"$text" asks to lock the order', () {
        expect(namesOtherOptions(text), isTrue);
      });
    }

    for (final text in [
      '',
      '(2; +∞)',
      'Hà Nội',
      'Tất cả học sinh lớp 10',
      'Cả lớp',
      'Vitamin A và vitamin B',
      'Kẹo cả',
    ]) {
      test('"$text" does not', () {
        expect(namesOtherOptions(text), isFalse);
      });
    }

    test('the first answer that names others is reported', () {
      expect(
        optionNamingOthers(['1', 'Cả A và B', 'Tất cả các đáp án trên', '4']),
        1,
      );
      expect(optionNamingOthers(['1', '2', '3', '4']), isNull);
    });
  });

  group('US-14-AC3 the phrase list is configuration', () {
    test('every phrase is lower case, trimmed and single-spaced', () {
      for (final phrase in optionLockPhrases) {
        expect(phrase, phrase.toLowerCase(), reason: phrase);
        expect(phrase, phrase.trim().replaceAll(RegExp(r'\s+'), ' '));
        expect(phrase, isNotEmpty);
      }
    });

    test('a phrase added to the list is matched', () {
      expect(
        namesOtherOptions('Đáp án khác', phrases: ['đáp án khác']),
        isTrue,
      );
      expect(namesOtherOptions('Cả A và B', phrases: const []), isFalse);
    });
  });
}
