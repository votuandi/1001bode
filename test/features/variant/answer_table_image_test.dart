import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/domain/variant_parts.dart';
import 'package:bode1001/domain/variant_preview.dart';
import 'package:bode1001/features/variant/answer_table_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

typedef _Layout = AnswerTableImageLayout;

AnswerTable _table(int questions, int codes) => AnswerTable.of([
  for (var c = 0; c < codes; c++)
    Variant(
      id: 'v$c',
      examSetId: 'set',
      code: 101 + c,
      seed: c,
      questionOrder: [for (var i = 0; i < questions; i++) i],
      optionOrders: [
        for (var i = 0; i < questions; i++) [0, 1, 2, 3],
      ],
      answerKey: [for (var i = 0; i < questions; i++) (i + c) % 4],
      contentHash: 'hash',
    ),
]);

const _labels = AnswerTableImageLabels(
  title: 'Bảng đáp án – Kiểm tra 15 phút',
  subtitle: 'Toán · Lớp 10',
  questionHeader: 'Câu',
  page: _page,
);

String _page(int page, int total) => 'Trang $page/$total';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AnswerTableImageLayout (US-18-AC3: readable on A4)', () {
    test('pages are A4 at 200 dpi', () {
      for (final codes in [1, 6, 12, 13, 24]) {
        final layout = _Layout.plan(questionCount: 40, codeCount: codes);
        final short = layout.landscape ? layout.heightPx : layout.widthPx;
        final long = layout.landscape ? layout.widthPx : layout.heightPx;
        expect(short / _Layout.dpi * 25.4, closeTo(210, 0.2));
        expect(long / _Layout.dpi * 25.4, closeTo(297, 0.2));
      }
    });

    test('text is at least 10 pt and letters 14 pt on paper', () {
      double points(double px) => px / _Layout.dpi * 72;
      expect(points(_Layout.letterPx), closeTo(14, 0.01));
      expect(points(_Layout.headerTextPx), greaterThanOrEqualTo(10));
      expect(points(_Layout.smallPx), greaterThanOrEqualTo(10));
      // A row leaves room around a letter.
      expect(_Layout.rowPx, greaterThan(_Layout.letterPx * 1.2));
    });

    test('columns stay at least 8 mm wide up to 24 codes', () {
      for (var codes = 1; codes <= 24; codes++) {
        final layout = _Layout.plan(questionCount: 60, codeCount: codes);
        expect(
          layout.columnWidth / _Layout.dpi * 25.4,
          greaterThanOrEqualTo(_Layout.minColumnMm),
          reason: '$codes codes',
        );
        expect(layout.landscape, codes > _Layout.maxPortraitCodes);
      }
    });

    test('every question is on exactly one page, rows spread evenly', () {
      for (final questions in [1, 20, 33, 34, 60]) {
        for (final codes in [4, 24]) {
          final layout = _Layout.plan(
            questionCount: questions,
            codeCount: codes,
          );
          final covered = [
            for (final p in layout.pages)
              for (var i = p.start; i < p.end; i++) i,
          ];
          expect(covered, [for (var i = 0; i < questions; i++) i]);
          final sizes = [for (final p in layout.pages) p.end - p.start];
          expect(
            sizes.reduce((a, b) => a > b ? a : b) -
                sizes.reduce((a, b) => a < b ? a : b),
            lessThanOrEqualTo(sizes.length),
          );
          // Rows fit between the header and the footer.
          for (final size in sizes) {
            final used =
                2 * _Layout.marginPx +
                _Layout.headerPx +
                _Layout.footerPx +
                (size + 1) * _Layout.rowPx;
            expect(used, lessThanOrEqualTo(layout.heightPx));
          }
        }
      }
      expect(_Layout.plan(questionCount: 20, codeCount: 4).pages, hasLength(1));
      expect(_Layout.plan(questionCount: 60, codeCount: 4).pages, hasLength(2));
    });
  });

  test('renders one A4 PNG per page', () async {
    final pngs = await renderAnswerTablePngs(_table(60, 24), _labels);
    final layout = _Layout.plan(questionCount: 60, codeCount: 24);

    expect(pngs, hasLength(layout.pages.length));
    for (final png in pngs) {
      final image = img.decodePng(png)!;
      expect(image.width, layout.widthPx.toInt());
      expect(image.height, layout.heightPx.toInt());
    }
  });

  test('a small table is one portrait page', () async {
    final pngs = await renderAnswerTablePngs(_table(20, 4), _labels);

    expect(pngs, hasLength(1));
    final image = img.decodePng(pngs.single)!;
    expect(image.width, lessThan(image.height));
  });

  group('a "3 phần" table (US-59)', () {
    final marks = <String>[];
    AnswerTable table(int codes, {int part1 = 12, int part2 = 4}) =>
        AnswerTable.of([
          for (var c = 0; c < codes; c++)
            Variant(
              id: 'v$c',
              examSetId: 'set',
              code: 101 + c,
              seed: c,
              questionOrder: [for (var i = 0; i < part1; i++) i],
              optionOrders: [
                for (var i = 0; i < part1; i++) [0, 1, 2, 3],
              ],
              answerKey: [for (var i = 0; i < part1; i++) (i + c) % 4],
              contentHash: 'hash',
              trueFalse: TrueFalsePart(
                questionOrder: [for (var i = 0; i < part2; i++) part1 + i],
                statementOrders: List.filled(part2, const [0, 1, 2, 3]),
                answerKey: List.filled(part2, const [true, true, true, true]),
              ),
              shortAnswer: ShortAnswerPart(
                questionOrder: [part1 + part2, part1 + part2 + 1],
                answerKey: [
                  const ['0,5', '0,50', ',5'],
                  ['${10 + c}'],
                ],
              ),
            ),
        ]);
    final labels = AnswerTableImageLabels(
      title: 'Bảng đáp án',
      subtitle: 'Toán',
      questionHeader: 'Câu',
      page: _page,
      part: (part) => 'Phần ${part.numeral}',
      cell: (cell) {
        final text = switch (cell) {
          LetterCell(:final letter) => letter,
          VerdictsCell(:final verdicts) =>
            verdicts.map((v) => v ? 'Đ' : 'S').join(' '),
          ShortAnswerCell(:final answers) => answers.join(' / '),
        };
        marks.add(text);
        return text;
      },
    );

    test('draws every answer of every code, few codes to a page', () async {
      for (final (codes, pages) in [(4, 1), (8, 1), (9, 2), (24, 3)]) {
        marks.clear();
        final pngs = await renderAnswerTablePngs(table(codes), labels);
        expect(pngs, hasLength(pages), reason: '$codes codes');
        expect(marks, hasLength(codes * 18));
        expect(marks.where((m) => m == 'Đ Đ Đ Đ'), hasLength(codes * 4));
        expect(marks, contains('${10 + codes - 1}'));
        final image = img.decodePng(pngs.first)!;
        expect(image.width, lessThan(image.height));
      }
    });

    test('over several pages, each page starts with the name of its part, a '
        'name is never the last row, and no answer is lost', () async {
      final most = _Layout.maxRows(1);
      var split = 0;
      for (var part1 = 26; part1 <= 40; part1++) {
        final pages = <List<String>>[[]];
        final spy = AnswerTableImageLabels(
          title: '',
          subtitle: '',
          questionHeader: 'Câu',
          page: (page, total) {
            pages.add([]);
            return '';
          },
          part: (part) {
            pages.last.add('Phần ${part.numeral}');
            return '';
          },
          cell: (cell) {
            pages.last.add('');
            return '';
          },
        );
        await renderAnswerTablePngs(table(1, part1: part1, part2: 8), spy);
        if (pages.last.isEmpty) pages.removeLast();
        expect(pages, hasLength(2), reason: '$part1');
        for (final page in pages) {
          expect(page.first, startsWith('Phần'), reason: '$part1');
          expect(page.last, isEmpty, reason: '$part1');
          expect(page.length, lessThanOrEqualTo(most));
        }
        final rows = pages.expand((p) => p);
        expect(rows.where((r) => r.isEmpty), hasLength(part1 + 8 + 2));
        if (rows.where((r) => r == 'Phần I').length == 2) split++;
      }
      expect(split, greaterThan(0));
    });
  });
}
