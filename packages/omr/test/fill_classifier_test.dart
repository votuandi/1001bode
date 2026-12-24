import 'package:omr/omr.dart';
import 'package:test/test.dart';

void main() {
  group('fillThresholdOtsu', () {
    test('ngưỡng nằm giữa nhóm ô trống và nhóm ô tô đậm (bút bi)', () {
      final fills = [
        for (var i = 0; i < 200; i++) 0.05 + (i % 7) * 0.01,
        for (var i = 0; i < 20; i++) 0.80 + (i % 5) * 0.02,
      ];
      final t = fillThresholdOtsu(fills);
      expect(t.hasMarks, isTrue);
      expect(t.threshold, greaterThan(0.12));
      expect(t.threshold, lessThan(0.80));
      expect(t.lowMean, closeTo(0.08, 0.02));
      expect(t.highMean, closeTo(0.84, 0.02));
    });

    test('ngưỡng tính theo từng phiếu: bút chì nhạt cho ngưỡng thấp hơn '
        'bút bi đậm', () {
      List<double> sheet(double markLevel) => [
        for (var i = 0; i < 200; i++) 0.04 + (i % 5) * 0.01,
        for (var i = 0; i < 20; i++) markLevel + (i % 3) * 0.01,
      ];
      final pencil = fillThresholdOtsu(sheet(0.35));
      final pen = fillThresholdOtsu(sheet(0.85));
      expect(pencil.hasMarks, isTrue);
      expect(pen.hasMarks, isTrue);
      expect(pencil.threshold, lessThan(pen.threshold));
      // Cùng mức 0,36: phiếu bút chì coi là đã tô, phiếu bút bi thì không.
      expect(classifyFill(0.36, pencil), FillClass.filled);
      expect(classifyFill(0.36, pen), isNot(FillClass.filled));
    });

    test('phiếu không có ô nào tô: không có nhóm tô, mọi ô trống', () {
      final fills = [for (var i = 0; i < 300; i++) 0.05 + (i % 9) * 0.01];
      final t = fillThresholdOtsu(fills);
      expect(t.hasMarks, isFalse);
      for (final f in fills) {
        expect(classifyFill(f, t), FillClass.empty);
      }
    });

    test('phiếu tối đều không có tương phản: không đoán là trống', () {
      final fills = [for (var i = 0; i < 300; i++) 0.5 + (i % 9) * 0.01];
      final t = fillThresholdOtsu(fills);
      expect(t.hasMarks, isFalse);
      expect(classifyFill(0.52, t), FillClass.uncertain);
    });

    test('danh sách rỗng ném lỗi', () {
      expect(() => fillThresholdOtsu(const []), throwsArgumentError);
    });
  });

  group('readMarkGroup', () {
    final t = fillThresholdOtsu([
      for (var i = 0; i < 200; i++) 0.06,
      for (var i = 0; i < 20; i++) 0.82,
    ]);

    test('một ô tô rõ → đáp án', () {
      final r = readMarkGroup([0.06, 0.81, 0.07, 0.05], t);
      expect(r.status, MarkStatus.marked);
      expect(r.index, 1);
    });

    test('không ô nào tô → trống', () {
      final r = readMarkGroup([0.06, 0.07, 0.05, 0.06], t);
      expect(r.status, MarkStatus.blank);
      expect(r.index, isNull);
    });

    test('hai ô tô rõ → tô nhiều, không chọn hộ', () {
      final r = readMarkGroup([0.80, 0.06, 0.83, 0.05], t);
      expect(r.status, MarkStatus.multiple);
      expect(r.index, isNull);
    });

    test('một ô nằm sát ngưỡng (tẩy chưa sạch) → cần xem lại', () {
      final r = readMarkGroup([0.80, 0.06, t.threshold, 0.05], t);
      expect(r.status, MarkStatus.needsReview);
      expect(r.index, isNull);
    });

    test('ô duy nhất nằm sát ngưỡng → cần xem lại, không coi là trống', () {
      final r = readMarkGroup([0.06, t.threshold + 0.01, 0.06, 0.05], t);
      expect(r.status, MarkStatus.needsReview);
    });
  });

  group('readDigitField', () {
    final t = fillThresholdOtsu([
      for (var i = 0; i < 200; i++) 0.06,
      for (var i = 0; i < 20; i++) 0.82,
    ]);
    List<double> column(int? digit) => [
      for (var d = 0; d < 10; d++) d == digit ? 0.8 : 0.06,
    ];

    test('đủ chữ số → giá trị', () {
      final r = readDigitField([column(1), column(0), column(9)], t);
      expect(r.status, DigitFieldStatus.complete);
      expect(r.value, '109');
    });

    test('không cột nào tô → trống', () {
      final r = readDigitField([column(null), column(null)], t);
      expect(r.status, DigitFieldStatus.empty);
      expect(r.value, isNull);
    });

    test('thiếu một chữ số giữa → cần xem lại', () {
      final r = readDigitField([column(1), column(null), column(9)], t);
      expect(r.status, DigitFieldStatus.needsReview);
      expect(r.value, isNull);
    });

    test('một cột tô hai chữ số → cần xem lại', () {
      final r = readDigitField([
        column(1),
        [for (var d = 0; d < 10; d++) d == 2 || d == 3 ? 0.8 : 0.06],
      ], t);
      expect(r.status, DigitFieldStatus.needsReview);
    });

    test('cho phép cột trống ở cuối khi [allowTrailingBlank]', () {
      final r = readDigitField(
        [column(1), column(2), column(null)],
        t,
        allowTrailingBlank: true,
      );
      expect(r.status, DigitFieldStatus.complete);
      expect(r.value, '12');
    });
  });

  group('ô tối vì giấy quanh nó tối (US-61)', () {
    final t = fillThresholdOtsu([
      for (var i = 0; i < 200; i++) 0.05,
      for (var i = 0; i < 40; i++) 0.35,
    ]);

    test('giấy tối gần bằng ô → cần xem lại, không phải đã tô', () {
      expect(classifyFill(0.30, t), FillClass.filled);
      expect(
        classifyFill(fillAgainstPaper(0.30, 0.24, t), t),
        FillClass.uncertain,
      );
    });

    test('vết tô rõ trên giấy trong bóng giữ nguyên', () {
      expect(fillAgainstPaper(0.35, 0.03, t), 0.35);
      expect(fillAgainstPaper(0.60, 0.24, t), 0.60);
    });

    test('không bao giờ đổi ô chưa đủ tối để là đã tô', () {
      for (final fill in [0.05, 0.15, t.threshold]) {
        expect(fillAgainstPaper(fill, 0.24, t), fill);
      }
    });
  });

  group('vết rõ hơn mức ô trống không bị bỏ qua (review round 1)', () {
    final blanks = [for (var i = 0; i < 200; i++) 0.05 + (i % 3) * 0.01];

    test('nét X mảnh / chì rất nhạt cạnh các ô tô đậm → cần xem lại', () {
      final t = fillThresholdOtsu([
        ...blanks,
        for (var i = 0; i < 20; i++) 0.80 + (i % 3) * 0.01,
        0.23,
        0.27,
        0.29,
      ]);
      expect(t.hasMarks, isTrue);
      expect(classifyFill(0.23, t), FillClass.uncertain);
      expect(
        readMarkGroup([0.06, 0.25, 0.06, 0.05], t).status,
        MarkStatus.needsReview,
      );
      // Ô đậm + vết thứ hai nhạt: không chấm ô đậm, giáo viên xem lại.
      final r = readMarkGroup([0.82, 0.06, 0.27, 0.05], t);
      expect(r.status, MarkStatus.needsReview);
      expect(r.index, isNull);
    });

    test('cả phiếu tô rất nhạt (fill 0,19, ô trống 0,05) → cần xem lại', () {
      final t = fillThresholdOtsu([
        ...blanks,
        for (var i = 0; i < 26; i++) 0.19,
      ]);
      expect(classifyFill(0.19, t), FillClass.uncertain);
      expect(
        readMarkGroup([0.05, 0.19, 0.06, 0.05], t).status,
        MarkStatus.needsReview,
      );
      final id = readDigitField([
        for (var c = 0; c < 2; c++)
          [for (var d = 0; d < 10; d++) d == c ? 0.19 : 0.05],
      ], t);
      expect(id.status, DigitFieldStatus.needsReview);
    });

    test('ô trống dao động nhẹ vẫn là trống', () {
      final t = fillThresholdOtsu([
        ...blanks,
        for (var i = 0; i < 20; i++) 0.8,
      ]);
      expect(
        readMarkGroup([0.05, 0.07, 0.06, 0.05], t).status,
        MarkStatus.blank,
      );
    });
  });
}
