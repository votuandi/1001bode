import 'package:test/test.dart';

import '../tool/shuffle_demo.dart';

void main() {
  test('demo prints keys, letter counts and the highest similarity', () {
    final report = renderDemo(questions: 40, variants: 8, seed: 3);

    expect(report, contains('Mã   Đáp án'));
    expect(
      RegExp(r'^10[1-8]  [ABCD]{40}$', multiLine: true).allMatches(report),
      hasLength(8),
    );
    expect(report, contains('Mã   A   B   C   D'));
    expect(report, contains('Trùng lớn nhất giữa hai mã: '));
  });

  test('the same seed prints the same report', () {
    expect(
      renderDemo(questions: 40, variants: 8, seed: 9),
      renderDemo(questions: 40, variants: 8, seed: 9),
    );
  });
}
