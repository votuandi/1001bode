/// Định dạng kết quả mong đợi của bộ ảnh hồi quy OMR (US-06).
///
/// Mỗi ảnh `X.jpg` trong thư mục bộ ảnh đi kèm `X.json` (một [PhotoFixture]).
/// Nội dung đã tô trên phiếu giấy ([ExpectedSheet]) ghi trực tiếp trong tệp
/// ảnh, hoặc tham chiếu một phiếu chung trong `sheets/<id>.json` vì một phiếu
/// giấy được chụp nhiều lần trong điều kiện khác nhau.
library;

import '../sheet_layout/sheet_layout.dart';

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

/// Đáp án mong đợi của một câu.
///
/// Trong JSON: `""` bỏ trống, `"A"`…`"D"` tô một ô, `"AC"` tô nhiều ô, `"?"`
/// cố ý mơ hồ (tẩy dở): chỉ "cần xem lại" là đọc đúng.
sealed class ExpectedAnswer {
  const ExpectedAnswer();

  /// Các ô phải được đọc là đã tô (0 = A … 3 = D); rỗng với [AmbiguousAnswer].
  Set<int> get filled;

  String get code;

  static ExpectedAnswer parse(String raw, {required String file}) {
    final s = raw.trim().toUpperCase();
    if (s.isEmpty) return const BlankAnswer();
    if (s == '?') return const AmbiguousAnswer();
    final choices = <int>{};
    for (final ch in s.split('')) {
      final i = AnswerBubble.choiceLetters.indexOf(ch);
      if (i < 0 || !choices.add(i)) {
        throw FixtureFormatException(file, 'đáp án không hợp lệ: "$raw"');
      }
    }
    if (choices.length == 1) return SingleAnswer(choices.single);
    return MultipleAnswer(choices);
  }
}

final class BlankAnswer extends ExpectedAnswer {
  const BlankAnswer();
  @override
  Set<int> get filled => const {};
  @override
  String get code => '';
}

final class SingleAnswer extends ExpectedAnswer {
  const SingleAnswer(this.choice);
  final int choice;
  @override
  Set<int> get filled => {choice};
  @override
  String get code => AnswerBubble.choiceLetters[choice];
}

final class MultipleAnswer extends ExpectedAnswer {
  const MultipleAnswer(this.choices);
  final Set<int> choices;
  @override
  Set<int> get filled => choices;
  @override
  String get code =>
      [for (final c in choices.toList()..sort()) AnswerBubble.choiceLetters[c]]
          .join();
}

final class AmbiguousAnswer extends ExpectedAnswer {
  const AmbiguousAnswer();
  @override
  Set<int> get filled => const {};
  @override
  String get code => '?';
}

/// Nội dung đã tô trên một phiếu giấy.
class ExpectedSheet {
  const ExpectedSheet({
    required this.questionCount,
    required this.variantCode,
    required this.answers,
    this.id,
    this.studentId,
    this.notes = const {},
  });

  /// Mã phiếu giấy (`S01`); `null` khi ghi trực tiếp trong tệp ảnh.
  final String? id;
  final int questionCount;

  /// Mã đề in trong QR của phiếu.
  final String variantCode;

  /// SBD đã tô; `null` khi để trống.
  final String? studentId;

  /// Câu 1…[questionCount] → đáp án mong đợi. Đủ mọi câu.
  final Map<int, ExpectedAnswer> answers;

  /// Câu → mô tả cách tô (bút, nhạt, tẩy), in trong báo cáo.
  final Map<int, String> notes;

  /// Đọc phần nội dung phiếu của [json]; dùng cho cả `sheets/<id>.json` lẫn
  /// tệp ảnh ghi trực tiếp.
  factory ExpectedSheet.fromJson(
    Map<String, Object?> json, {
    required String file,
  }) {
    final count = _int(json, 'questionCount', file);
    if (count < 1 || count > 60) {
      throw FixtureFormatException(file, 'questionCount ngoài 1–60: $count');
    }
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
    final rawNotes = json['notes'];
    final notes = <int, String>{};
    if (rawNotes is Map<String, Object?>) {
      for (final MapEntry(:key, :value) in rawNotes.entries) {
        notes[_question(key, file, count)] = '$value';
      }
    }
    return ExpectedSheet(
      id: json['id'] as String?,
      questionCount: count,
      variantCode: variant,
      studentId: sid as String?,
      answers: answers,
      notes: notes,
    );
  }

  /// Bản sao với một số câu đổi đáp án (phiếu giấy lệch khỏi kế hoạch).
  ExpectedSheet withOverrides(Map<int, ExpectedAnswer> overrides) =>
      ExpectedSheet(
        id: id,
        questionCount: questionCount,
        variantCode: variantCode,
        studentId: studentId,
        answers: {...answers, ...overrides},
        notes: notes,
      );

  Map<String, Object?> toJson() => {
    'id': ?id,
    'questionCount': questionCount,
    'variantCode': variantCode,
    'studentId': studentId,
    'answers': {
      for (var q = 1; q <= questionCount; q++) '$q': answers[q]!.code,
    },
    if (notes.isNotEmpty)
      'notes': {for (final e in notes.entries) '${e.key}': e.value},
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
    if (rawOverrides is Map<String, Object?>) {
      sheet = sheet.withOverrides(
        _answers(rawOverrides, file, sheet.questionCount),
      );
    }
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
