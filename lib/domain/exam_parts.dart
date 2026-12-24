import 'package:omr/omr.dart' show SheetPart, SheetPartCounts;

import 'question.dart';

export 'package:omr/omr.dart' show SheetPart, SheetPartCounts;

/// Points of one question in each part of a "3 phần" set; for Phần II, of a
/// question with all four statements right.
class PartPoints {
  const PartPoints({
    required this.part1,
    required this.part2,
    required this.part3,
  });

  final double part1;
  final double part2;
  final double part3;

  double of(SheetPart part) => switch (part) {
    SheetPart.multipleChoice => part1,
    SheetPart.trueFalse => part2,
    SheetPart.shortAnswer => part3,
  };

  bool get isValid => [part1, part2, part3].every((p) => p.isFinite && p >= 0);

  /// The max score of a set with [counts] questions: the only way the max
  /// score of a "3 phần" set is made (US-58-AC1).
  double maxScore(SheetPartCounts counts) {
    var total = 0.0;
    for (final part in SheetPart.values) {
      total += counts.of(part) * of(part);
    }
    // Drops floating-point noise such as 0.30000000000000004.
    return double.parse(total.toStringAsFixed(6));
  }

  @override
  bool operator ==(Object other) =>
      other is PartPoints &&
      other.part1 == part1 &&
      other.part2 == part2 &&
      other.part3 == part3;

  @override
  int get hashCode => Object.hash(part1, part2, part3);

  @override
  String toString() => 'PartPoints($part1, $part2, $part3)';
}

extension QuestionTypePart on QuestionType {
  /// The only part of a "3 phần" set a question of this type can be in.
  SheetPart get part => switch (this) {
    QuestionType.mcq4 => SheetPart.multipleChoice,
    QuestionType.trueFalse => SheetPart.trueFalse,
    QuestionType.shortAnswer => SheetPart.shortAnswer,
  };
}

extension SheetPartType on SheetPart {
  QuestionType get type => switch (this) {
    SheetPart.multipleChoice => QuestionType.mcq4,
    SheetPart.trueFalse => QuestionType.trueFalse,
    SheetPart.shortAnswer => QuestionType.shortAnswer,
  };
}

/// Question counts and points per question of the three parts.
typedef PartStructure = ({SheetPartCounts counts, PartPoints points});

/// What a new "3 phần" set starts with, as in the national exam: 10 points
/// for both, Toán having fewer Phần I and heavier Phần III questions.
PartStructure suggestedPartStructure({required bool math}) => (
  counts: SheetPartCounts(
    multipleChoice: math ? 12 : 18,
    trueFalse: 4,
    shortAnswer: 6,
  ),
  points: PartPoints(part1: 0.25, part2: 1, part3: math ? 0.5 : 0.25),
);
