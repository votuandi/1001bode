/// Đọc phần II và III của phiếu 3 phần từ độ tô (US-61). Thuần Dart, không
/// phụ thuộc OpenCV.
library;

import '../sheet_layout/sheet_layout.dart';
import '../short_answer_rule.dart';
import 'fill_classifier.dart';

/// Kết quả đọc một ý phần II.
class StatementReading {
  const StatementReading({
    required this.statement,
    required this.status,
    required this.isTrue,
    required this.fills,
  });

  /// 0 = a … 3 = d.
  final int statement;
  final MarkStatus status;

  /// Đúng hay Sai khi [status] là [MarkStatus.marked], nếu không thì null.
  final bool? isTrue;

  /// Độ tô ô Đúng, ô Sai.
  final List<double> fills;

  Map<String, Object?> toJson() => {
    'statement': TrueFalseBubble.statementLetters[statement],
    'status': status.name,
    'isTrue': isTrue,
    'fills': fills,
  };
}

/// Kết quả đọc một câu phần II.
class TrueFalseReading {
  const TrueFalseReading({required this.question, required this.statements});

  /// Số câu trong phần II, từ 1.
  final int question;

  /// Ý a–d.
  final List<StatementReading> statements;

  Map<String, Object?> toJson() => {
    'question': question,
    'statements': [for (final s in statements) s.toJson()],
  };
}

/// Kết quả đọc một cột ký tự phần III.
class ShortAnswerColumn {
  const ShortAnswerColumn({
    required this.status,
    required this.symbol,
    required this.fills,
  });

  final MarkStatus status;

  /// Chỉ số trong [ShortAnswerBubble.symbols] khi [status] là
  /// [MarkStatus.marked], nếu không thì null.
  final int? symbol;

  /// Độ tô các ô của cột, từ trên xuống.
  final List<double> fills;

  Map<String, Object?> toJson() => {
    'status': status.name,
    'symbol': symbol == null ? null : ShortAnswerBubble.symbols[symbol!],
    'fills': fills,
  };
}

enum ShortAnswerStatus {
  /// Đọc được một đáp số viết đúng quy tắc.
  complete,

  /// Không cột nào tô.
  blank,

  /// Có cột trống ở giữa, cột tô nhiều ô, ô sát ngưỡng, hoặc chuỗi không
  /// phải là đáp số: không đoán, giáo viên xem lại.
  needsReview,
}

/// Kết quả đọc một câu phần III.
class ShortAnswerReading {
  const ShortAnswerReading({
    required this.question,
    required this.status,
    required this.value,
    required this.columns,
  });

  /// Số câu trong phần III, từ 1.
  final int question;
  final ShortAnswerStatus status;

  /// Đáp số khi [status] là [ShortAnswerStatus.complete], nếu không thì null.
  final String? value;

  /// Mọi cột, từ trái sang phải.
  final List<ShortAnswerColumn> columns;

  Map<String, Object?> toJson() => {
    'question': question,
    'status': status.name,
    'value': value,
    'columns': [for (final c in columns) c.toJson()],
  };
}

/// Đọc ý [statement] từ độ tô ô Đúng và ô Sai.
StatementReading readStatement(
  int statement,
  List<double> fills,
  FillThreshold t,
) {
  final group = readMarkGroup(fills, t);
  return StatementReading(
    statement: statement,
    status: group.status,
    isTrue: group.index == null ? null : group.index == 0,
    fills: fills,
  );
}

/// Đọc câu [question] phần III. [columns] là từng cột từ trái sang phải, mỗi
/// cột gồm (ký tự, độ tô) của các ô từ trên xuống.
ShortAnswerReading readShortAnswer(
  int question,
  List<List<(int symbol, double fill)>> columns,
  FillThreshold t,
) {
  final readings = <ShortAnswerColumn>[];
  for (final column in columns) {
    final fills = [for (final (_, fill) in column) fill];
    final group = readMarkGroup(fills, t);
    readings.add(
      ShortAnswerColumn(
        // Bỏ sót một cột đầu hay cuối làm đáp số ngắn đi mà vẫn hợp lệ
        // ("125" thành "12"), nên vết rất nhạt cũng phải xem lại.
        status: group.status == MarkStatus.blank && hasFaintMark(fills, t)
            ? MarkStatus.needsReview
            : group.status,
        symbol: group.index == null ? null : column[group.index!].$1,
        fills: fills,
      ),
    );
  }
  ShortAnswerReading result(ShortAnswerStatus status, [String? value]) =>
      ShortAnswerReading(
        question: question,
        status: status,
        value: value,
        columns: readings,
      );

  bool used(ShortAnswerColumn c) => c.status != MarkStatus.blank;
  final first = readings.indexWhere(used);
  if (first < 0) return result(ShortAnswerStatus.blank);
  // Chỉ bỏ cột trống ở hai đầu; cột trống ở giữa vẫn nằm trong đoạn này.
  final answer = readings.sublist(first, readings.lastIndexWhere(used) + 1);
  if (answer.any((c) => c.status != MarkStatus.marked)) {
    return result(ShortAnswerStatus.needsReview);
  }
  final value = [for (final c in answer) ShortAnswerBubble.symbols[c.symbol!]]
      .join();
  return isValidShortAnswer(value)
      ? result(ShortAnswerStatus.complete, value)
      : result(ShortAnswerStatus.needsReview);
}
