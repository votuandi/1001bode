import 'package:bode1001/features/exam_set/exam_set_form_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseDecimal', () {
    test('accepts a comma or a point', () {
      expect(parseDecimal('7,5'), 7.5);
      expect(parseDecimal('7.5'), 7.5);
      expect(parseDecimal(' 10 '), 10);
      expect(parseDecimal(''), isNull);
      expect(parseDecimal('abc'), isNull);
    });
  });

  group('validateQuestionCount', () {
    test('1 to 60 questions', () {
      expect(validateQuestionCount(''), QuestionCountError.missing);
      expect(validateQuestionCount('0'), QuestionCountError.tooFew);
      expect(validateQuestionCount('1'), isNull);
      expect(validateQuestionCount('60'), isNull);
      expect(validateQuestionCount('61'), QuestionCountError.tooMany);
      expect(validateQuestionCount('70'), QuestionCountError.tooMany);
      expect(validateQuestionCount('2,5'), QuestionCountError.missing);
    });
  });

  group('validateMaxScore', () {
    test('more than 0, at most 100', () {
      expect(validateMaxScore(''), MaxScoreError.missing);
      expect(validateMaxScore('0'), MaxScoreError.outOfRange);
      expect(validateMaxScore('-1'), MaxScoreError.outOfRange);
      expect(validateMaxScore('0,5'), isNull);
      expect(validateMaxScore('100'), isNull);
      expect(validateMaxScore('100,5'), MaxScoreError.outOfRange);
    });
  });

  group('validateDuration', () {
    test('optional, 1 to 300 minutes', () {
      expect(validateDuration(''), isNull);
      expect(validateDuration('0'), DurationError.outOfRange);
      expect(validateDuration('1'), isNull);
      expect(validateDuration('300'), isNull);
      expect(validateDuration('301'), DurationError.outOfRange);
      expect(validateDuration('1,5'), DurationError.outOfRange);
    });
  });
}
