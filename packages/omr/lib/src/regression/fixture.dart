/// Định dạng kết quả mong đợi của bộ ảnh hồi quy OMR (US-06).
///
/// Mỗi ảnh `X.jpg` trong thư mục bộ ảnh đi kèm `X.json` (một [PhotoFixture]).
/// Nội dung đã tô trên phiếu giấy ([ExpectedSheet]) ghi trực tiếp trong tệp
/// ảnh, hoặc tham chiếu một phiếu chung trong `sheets/<id>.json` vì một phiếu
/// giấy được chụp nhiều lần trong điều kiện khác nhau.
library;

import '../scan/part_reading.dart';
import '../sheet_layout/sheet_layout.dart';
import '../short_answer_rule.dart';

/// Phiên bản định dạng tệp JSON.
const int fixtureSchemaVersion = 1;

/// Nguồn ảnh. Chỉ ảnh [real] được tính cho Gate 1 và Gate 2.
enum FixtureSource { real, synthetic }

/// Lỗi định dạng tệp mong đợi; [file] là tệp gây lỗi.
class FixtureFormatException implements Exception {
  const FixtureFormatException(this.file, this.message);

  final String file;
  final String message;

  @override
  String toString() => 'FixtureFormatException($file: $message)';
}

/// Hai ô của một ý phần II trong JSON: Đúng (chỉ số 0), Sai (chỉ số 1).
const statementSymbols = 'ĐS';

/// Vết tô mong đợi của một nhóm ô loại trừ nhau: một câu A–D, một ý phần II
/// hoặc một cột phần III. Chỉ số ô là chữ A–D, Đúng/Sai, hoặc ký tự trong
/// [ShortAnswerBubble.symbols].
///
/// Trong JSON: `""` bỏ trống, `"A"`…`"D"` tô một ô, `"AC"` tô nhiều ô, `"?"`
/// cố ý mơ hồ (tẩy dở): chỉ "cần xem lại" là đọc đúng.
sealed class ExpectedAnswer {
  const ExpectedAnswer();

  factory ExpectedAnswer.of(Set<int> filled) => switch (filled.length) {
    0 => const BlankAnswer(),
    1 => SingleAnswer(filled.single),
    _ => MultipleAnswer(filled),
  };

  /// Các ô phải được đọc là đã tô; rỗng với [AmbiguousAnswer].
  Set<int> get filled;

  /// Dạng viết trong JSON với tên ô [symbols].
  String codeIn(String symbols) =>
      [for (final c in filled.toList()..sort()) symbols[c]].join();

  /// Dạng viết của câu A–D.
  String get code => codeIn(_choices);

  static final _choices = AnswerBubble.choiceLetters.join();

  static ExpectedAnswer parse(
    String raw, {
    required String file,
    String? symbols,
  }) {
    final s = raw.trim().toUpperCase();
    if (s.isEmpty) return const BlankAnswer();
    if (s == '?') return const AmbiguousAnswer();
    final choices = <int>{};
    for (final ch in s.split('')) {
      final i = (symbols ?? _choices).indexOf(ch);
      if (i < 0 || !choices.add(i)) {
        throw FixtureFormatException(file, 'đáp án không hợp lệ: "$raw"');
      }
    }
    return ExpectedAnswer.of(choices);
  }
}

final class BlankAnswer extends ExpectedAnswer {
  const BlankAnswer();
  @override
  Set<int> get filled => const {};
}

final class SingleAnswer extends ExpectedAnswer {
  const SingleAnswer(this.choice);
  final int choice;
  @override
  Set<int> get filled => {choice};
}

final class MultipleAnswer extends ExpectedAnswer {
  const MultipleAnswer(this.choices);
  final Set<int> choices;
  @override
  Set<int> get filled => choices;
}

final class AmbiguousAnswer extends ExpectedAnswer {
  const AmbiguousAnswer();
  @override
  Set<int> get filled => const {};
  @override
  String codeIn(String symbols) => '?';
}

/// Kết quả đúng của một câu phần III có các cột [columns] từ trái sang phải:
/// đáp số khi các cột tô liền nhau, mỗi cột một ô và chuỗi viết được; bỏ
/// trống khi không cột nào tô; còn lại chỉ "cần xem lại" là đọc đúng.
(ShortAnswerStatus, String?) expectedShortAnswer(List<ExpectedAnswer> columns) {
  if (columns.any((c) => c is MultipleAnswer || c is AmbiguousAnswer)) {
    return (ShortAnswerStatus.needsReview, null);
  }
  final text = [
    for (final c in columns)
      c is BlankAnswer ? ' ' : c.codeIn(ShortAnswerBubble.symbols),
  ].join().trim();
  if (text.isEmpty) return (ShortAnswerStatus.blank, null);
  return isValidShortAnswer(text)
      ? (ShortAnswerStatus.complete, text)
      : (ShortAnswerStatus.needsReview, null);
}

/// Nội dung đã tô trên một phiếu giấy.
class ExpectedSheet {
  const ExpectedSheet({
    required this.questionCount,
    required this.variantCode,
    required this.answers,
    this.id,
    this.studentId,
    this.partCounts,
    this.trueFalse = const [],
    this.shortAnswers = const [],
    this.notes = const {},
  });

  /// Mã phiếu giấy (`S01`); `null` khi ghi trực tiếp trong tệp ảnh.
  final String? id;

  /// Tổng số câu trên phiếu.
  final int questionCount;

  /// Số câu từng phần của phiếu 3 phần (v2); `null` ở phiếu v1.
  final SheetPartCounts? partCounts;

  /// Mã đề in trong QR của phiếu.
  final String variantCode;

  /// SBD đã tô; `null` khi để trống.
  final String? studentId;

  /// Câu A–D (cả phiếu v1, phần I của phiếu v2) → đáp án mong đợi. Đủ mọi
  /// câu.
  final Map<int, ExpectedAnswer> answers;

  /// Phần II: từng câu, từng ý a–d; ô 0 là Đúng, ô 1 là Sai.
  final List<List<ExpectedAnswer>> trueFalse;

  /// Phần III: từng câu, từng cột từ trái sang phải; chỉ số ô là ký tự trong
  /// [ShortAnswerBubble.symbols].
  final List<List<ExpectedAnswer>> shortAnswers;

  /// Tên câu hoặc ý ([label]) → mô tả cách tô (bút, nhạt, tẩy), in trong báo
  /// cáo.
  final Map<String, String> notes;

  SheetPartCounts get counts =>
      partCounts ?? SheetPartCounts(multipleChoice: questionCount);

  SheetLayout get layout => partCounts == null
      ? layoutFor(questionCount: questionCount)
      : layoutForParts(partCounts!);

  int get sheetVersion => layout.version;

  /// Tên câu trong báo cáo và `notes`: `12` ở phiếu v1; `I.12`, `II.3b`,
  /// `III.6` ở phiếu v2.
  String label(SheetPart part, int question, [int? statement]) =>
      partCounts == null
      ? '$question'
      : '${part.numeral}.$question'
            '${statement == null ? '' : TrueFalseBubble.statementLetters[statement]}';

  Set<String> get _labels => {
    for (var q = 1; q <= counts.multipleChoice; q++)
      label(SheetPart.multipleChoice, q),
    for (var q = 1; q <= counts.trueFalse; q++)
      for (var s = 0; s < TrueFalseBubble.statementLetters.length; s++)
        label(SheetPart.trueFalse, q, s),
    for (var q = 1; q <= counts.shortAnswer; q++)
      label(SheetPart.shortAnswer, q),
  };

  /// Đọc phần nội dung phiếu của [json]; dùng cho cả `sheets/<id>.json` lẫn
  /// tệp ảnh ghi trực tiếp.
  factory ExpectedSheet.fromJson(
    Map<String, Object?> json, {
    required String file,
  }) {
    final total = _int(json, 'questionCount', file);
    if (total < 1 || total > 60) {
      throw FixtureFormatException(file, 'questionCount ngoài 1–60: $total');
    }
    final partCounts = _partCounts(json['partCounts'], file);
    if (partCounts != null && partCounts.total != total) {
      throw FixtureFormatException(
        file,
        'questionCount $total khác tổng số câu các phần $partCounts',
      );
    }
    final count = partCounts?.multipleChoice ?? total;
    final variant = _string(json, 'variantCode', file);
    final sid = json['studentId'];
    if (sid != null && (sid is! String || !RegExp(r'^\d+$').hasMatch(sid))) {
      throw FixtureFormatException(file, 'studentId phải là chuỗi chữ số');
    }
    final rawAnswers = json['answers'];
    if (rawAnswers is! Map<String, Object?>) {
      throw FixtureFormatException(file, 'thiếu "answers"');
    }
    final answers = _answers(rawAnswers, file, count);
    for (var q = 1; q <= count; q++) {
      if (!answers.containsKey(q)) {
        throw FixtureFormatException(file, 'thiếu đáp án câu $q');
      }
    }
    final trueFalse = _partAnswers(
      json,
      'trueFalse',
      file,
      partCounts,
      SheetPart.trueFalse,
    );
    final shortAnswers = _partAnswers(
      json,
      'shortAnswers',
      file,
      partCounts,
      SheetPart.shortAnswer,
    );
    for (final (name, part, count) in [
      ('trueFalse', trueFalse, partCounts?.trueFalse ?? 0),
      ('shortAnswers', shortAnswers, partCounts?.shortAnswer ?? 0),
    ]) {
      for (var q = 1; q <= count; q++) {
        if (!part.containsKey(q)) {
          throw FixtureFormatException(file, 'thiếu "$name" câu $q');
        }
      }
    }
    final sheet = ExpectedSheet(
      id: json['id'] as String?,
      questionCount: total,
      partCounts: partCounts,
      trueFalse: _inOrder(trueFalse),
      shortAnswers: _inOrder(shortAnswers),
      variantCode: variant,
      studentId: sid as String?,
      answers: answers,
      notes: {
        if (json['notes'] case final Map<String, Object?> raw)
          for (final e in raw.entries) e.key: '${e.value}',
      },
    );
    final unknown = sheet.notes.keys.toSet().difference(sheet._labels);
    if (unknown.isNotEmpty) {
      throw FixtureFormatException(
        file,
        'số câu không hợp lệ: "${unknown.first}"',
      );
    }
    return sheet;
  }

  /// Bản sao với một số câu đổi đáp án (phiếu giấy lệch khỏi kế hoạch).
  ExpectedSheet withOverrides(
    Map<int, ExpectedAnswer> overrides, {
    Map<int, List<ExpectedAnswer>> trueFalse = const {},
    Map<int, List<ExpectedAnswer>> shortAnswers = const {},
  }) => ExpectedSheet(
    id: id,
    questionCount: questionCount,
    partCounts: partCounts,
    variantCode: variantCode,
    studentId: studentId,
    answers: {...answers, ...overrides},
    trueFalse: [
      for (final (i, q) in this.trueFalse.indexed) trueFalse[i + 1] ?? q,
    ],
    shortAnswers: [
      for (final (i, q) in this.shortAnswers.indexed) shortAnswers[i + 1] ?? q,
    ],
    notes: notes,
  );

  Map<String, Object?> toJson() => {
    'id': ?id,
    'questionCount': questionCount,
    'partCounts': ?partCounts?.toJson(),
    'variantCode': variantCode,
    'studentId': studentId,
    'answers': {
      for (var q = 1; q <= counts.multipleChoice; q++) '$q': answers[q]!.code,
    },
    if (partCounts != null) ...{
      'trueFalse': {
        for (final (i, q) in trueFalse.indexed)
          '${i + 1}': [for (final s in q) s.codeIn(statementSymbols)],
      },
      'shortAnswers': {
        for (final (i, q) in shortAnswers.indexed)
          '${i + 1}': [for (final c in q) c.codeIn(ShortAnswerBubble.symbols)],
      },
    },
    if (notes.isNotEmpty) 'notes': notes,
  };
}

/// Mô tả một ảnh trong bộ hồi quy: nguồn, điều kiện chụp và nội dung phiếu.
class PhotoFixture {
  const PhotoFixture({
    required this.name,
    required this.source,
    required this.conditions,
    required this.sheet,
  });

  /// Tên tệp ảnh, không kèm đường dẫn.
  final String name;
  final FixtureSource source;

  /// Điều kiện chụp: `phone`, `light`, `angle`, `paper`, `pen`… (tự do).
  final Map<String, String> conditions;
  final ExpectedSheet sheet;

  /// Đọc tệp ảnh [json]; [loadSheet] trả nội dung `sheets/<id>.json` (đã
  /// parse) khi tệp tham chiếu `"sheet": "<id>"`.
  factory PhotoFixture.fromJson(
    Map<String, Object?> json, {
    required String name,
    required String file,
    required Map<String, Object?> Function(String sheetId) loadSheet,
  }) {
    final schema = json['schema'];
    if (schema != fixtureSchemaVersion) {
      throw FixtureFormatException(
        file,
        'schema phải là $fixtureSchemaVersion, gặp $schema',
      );
    }
    final rawSource = json['source'];
    final source = FixtureSource.values
        .where((s) => s.name == rawSource)
        .firstOrNull;
    if (source == null) {
      throw FixtureFormatException(
        file,
        'source phải là "real" hoặc "synthetic", gặp $rawSource',
      );
    }
    final rawConditions = json['conditions'];
    final conditions = <String, String>{
      if (rawConditions is Map<String, Object?>)
        for (final e in rawConditions.entries) e.key: '${e.value}',
    };
    final ref = json['sheet'];
    ExpectedSheet sheet;
    if (ref is String) {
      sheet = ExpectedSheet.fromJson(loadSheet(ref), file: 'sheets/$ref.json');
    } else if (ref == null) {
      sheet = ExpectedSheet.fromJson(json, file: file);
    } else {
      throw FixtureFormatException(file, '"sheet" phải là chuỗi mã phiếu');
    }
    final rawOverrides = json['answersOverride'];
    sheet = sheet.withOverrides(
      rawOverrides is Map<String, Object?>
          ? _answers(rawOverrides, file, sheet.counts.multipleChoice)
          : const {},
      trueFalse: _partAnswers(
        json,
        'trueFalseOverride',
        file,
        sheet.partCounts,
        SheetPart.trueFalse,
      ),
      shortAnswers: _partAnswers(
        json,
        'shortAnswersOverride',
        file,
        sheet.partCounts,
        SheetPart.shortAnswer,
      ),
    );
    return PhotoFixture(
      name: name,
      source: source,
      conditions: conditions,
      sheet: sheet,
    );
  }
}

Map<int, ExpectedAnswer> _answers(
  Map<String, Object?> raw,
  String file,
  int count,
) => {
  for (final MapEntry(:key, :value) in raw.entries)
    _question(key, file, count): value is String
        ? ExpectedAnswer.parse(value, file: file)
        : throw FixtureFormatException(file, 'đáp án câu $key phải là chuỗi'),
};

SheetPartCounts? _partCounts(Object? raw, String file) {
  if (raw == null) return null;
  if (raw is! Map<String, Object?>) {
    throw FixtureFormatException(file, 'sai kiểu "partCounts"');
  }
  final counts = SheetPartCounts(
    multipleChoice: _int(raw, SheetPart.multipleChoice.name, file),
    trueFalse: _int(raw, SheetPart.trueFalse.name, file),
    shortAnswer: _int(raw, SheetPart.shortAnswer.name, file),
  );
  try {
    counts.check();
  } on SheetLayoutException catch (e) {
    throw FixtureFormatException(file, '$e');
  }
  return counts;
}

/// Các câu phần II hoặc III ghi trong [json] ở [key]: số câu → từng ý hoặc
/// từng cột. Rỗng khi không có [key].
Map<int, List<ExpectedAnswer>> _partAnswers(
  Map<String, Object?> json,
  String key,
  String file,
  SheetPartCounts? counts,
  SheetPart part,
) {
  final raw = json[key];
  if (raw == null) return const {};
  if (raw is! Map<String, Object?> || counts == null) {
    throw FixtureFormatException(file, '"$key" chỉ có ở phiếu có "partCounts"');
  }
  // Các ô có trên phiếu của từng ý hoặc cột, theo SheetLayout.
  final full = fullLayouts.last;
  final (String symbols, List<Set<int>> groups) = switch (part) {
    SheetPart.multipleChoice => throw ArgumentError.value(part, 'part'),
    SheetPart.trueFalse => (
      statementSymbols,
      [
        for (final _ in full.trueFalseBlocks.first.statementLabels) {0, 1},
      ],
    ),
    SheetPart.shortAnswer => (
      ShortAnswerBubble.symbols,
      [
        for (
          var c = 0;
          c < full.shortAnswerBlocks.first.writeInBoxes.length;
          c++
        )
          {
            for (final b in full.shortAnswerBlocks.first.bubbles)
              if (b.column == c) b.symbol,
          },
      ],
    ),
  };
  final result = <int, List<ExpectedAnswer>>{};
  for (final MapEntry(key: q, value: list) in raw.entries) {
    if (list is! List || list.length != groups.length) {
      throw FixtureFormatException(
        file,
        '"$key" câu $q phải có ${groups.length} mục',
      );
    }
    result[_question(q, file, counts.of(part))] = [
      for (final (i, item) in list.indexed)
        if (item is String)
          _onSheet(
            ExpectedAnswer.parse(item, file: file, symbols: symbols),
            groups[i],
            '"$key" câu $q mục ${i + 1}: "$item"',
            file,
          )
        else
          throw FixtureFormatException(file, '"$key" câu $q phải là chuỗi'),
    ];
  }
  return result;
}

ExpectedAnswer _onSheet(
  ExpectedAnswer answer,
  Set<int> bubbles,
  String where,
  String file,
) => bubbles.containsAll(answer.filled)
    ? answer
    : throw FixtureFormatException(file, 'phiếu không có ô này: $where');

List<List<ExpectedAnswer>> _inOrder(
  Map<int, List<ExpectedAnswer>> byQuestion,
) => [for (var q = 1; q <= byQuestion.length; q++) byQuestion[q]!];

int _question(String key, String file, int count) {
  final q = int.tryParse(key);
  if (q == null || q < 1 || q > count) {
    throw FixtureFormatException(file, 'số câu không hợp lệ: "$key"');
  }
  return q;
}

int _int(Map<String, Object?> json, String key, String file) {
  final v = json[key];
  if (v is int) return v;
  throw FixtureFormatException(file, 'thiếu hoặc sai kiểu "$key"');
}

String _string(Map<String, Object?> json, String key, String file) {
  final v = json[key];
  if (v is String && v.isNotEmpty) return v;
  throw FixtureFormatException(file, 'thiếu hoặc sai kiểu "$key"');
}
