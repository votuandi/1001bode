import 'model.dart';
import 'prng.dart';

/// A variant is rebuilt when it matches an earlier one on more than this
/// share of positions (same question or same answer letter). Random letters
/// alone match about 25%.
const defaultSimilarityThreshold = 0.35;

/// Builds per variant before the least similar one is accepted.
const defaultMaxAttempts = 50;

/// Longest run of one answer letter the letter sequence allows.
const maxLetterRun = 3;

const _letterTries = 20;

/// Builds [count] variants coded [startCode], [startCode] + 1, …
///
/// Pure: the result depends only on the arguments. Each variant gets a seed
/// derived from [baseSeed], its code and the attempt number; a variant more
/// alike an earlier one than [similarityThreshold] is rebuilt with the next
/// seed, up to [maxAttempts] times, and then the least similar build is kept
/// and reported as [ShuffleWarningCode.lowDiversity].
ShuffleResult generateVariants(
  ShuffleExamSet examSet,
  int count,
  int startCode, {
  int baseSeed = 0,
  double similarityThreshold = defaultSimilarityThreshold,
  int maxAttempts = defaultMaxAttempts,
}) {
  _checkExamSet(examSet);
  final (variants, warnings) = pickDistinctVariants(
    count: count,
    startCode: startCode,
    baseSeed: baseSeed,
    similarityThreshold: similarityThreshold,
    maxAttempts: maxAttempts,
    build: (code, seed) => buildQuestions(examSet.questions, code, seed),
    similarity: similarity,
  );
  return ShuffleResult(variants, warnings);
}

/// The retry loop behind [generateVariants], for any kind of variant.
/// Internal to the package.
(List<V>, List<ShuffleWarning>) pickDistinctVariants<V>({
  required int count,
  required int startCode,
  required int baseSeed,
  required double similarityThreshold,
  required int maxAttempts,
  required V Function(int code, int seed) build,
  required double Function(V a, V b) similarity,
}) {
  if (count < 1) throw ArgumentError.value(count, 'count', 'must be ≥ 1');
  if (maxAttempts < 1) {
    throw ArgumentError.value(maxAttempts, 'maxAttempts', 'must be ≥ 1');
  }

  final variants = <V>[];
  final alikeCodes = <int>[];
  var worst = 0.0;
  for (var k = 0; k < count; k++) {
    final code = startCode + k;
    late V best;
    var bestScore = double.infinity;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final candidate = build(code, deriveSeed(baseSeed, code, attempt));
      var score = 0.0;
      for (final earlier in variants) {
        final s = similarity(candidate, earlier);
        if (s > score) score = s;
      }
      if (score < bestScore) {
        best = candidate;
        bestScore = score;
      }
      if (score <= similarityThreshold) break;
    }
    variants.add(best);
    if (bestScore > similarityThreshold) {
      alikeCodes.add(code);
      if (bestScore > worst) worst = bestScore;
    }
  }

  return (
    List.unmodifiable(variants),
    [
      if (alikeCodes.isNotEmpty)
        ShuffleWarning(
          code: ShuffleWarningCode.lowDiversity,
          variantCodes: List.unmodifiable(alikeCodes),
          maxSimilarity: worst,
        ),
    ],
  );
}

/// Builds variant [code] from [seed] alone. `generateVariants` stores the
/// seed it used, so this rebuilds any variant it returned (for debugging;
/// grading and printing read the stored variant).
ShuffledVariant buildVariant(ShuffleExamSet examSet, int code, int seed) {
  _checkExamSet(examSet);
  return buildQuestions(examSet.questions, code, seed);
}

/// Share of positions where [a] and [b] print the same question or have the
/// same answer letter.
double similarity(ShuffledVariant a, ShuffledVariant b) {
  final n = a.answerKey.length;
  if (n == 0 || b.answerKey.length != n) {
    throw ArgumentError('Variants of different exam sets');
  }
  var same = 0;
  for (var i = 0; i < n; i++) {
    if (a.questionOrder[i] == b.questionOrder[i] ||
        a.answerKey[i] == b.answerKey[i]) {
      same++;
    }
  }
  return same / n;
}

void _checkExamSet(ShuffleExamSet examSet) {
  if (examSet.questions.isEmpty) {
    throw ArgumentError.value(examSet, 'examSet', 'has no questions');
  }
  checkQuestions(examSet.questions);
}

/// Throws [ArgumentError] when [questions] cannot be shuffled. Internal to
/// the package.
void checkQuestions(List<ShuffleQuestion> questions) {
  final groups = <String>{};
  for (var i = 0; i < questions.length; i++) {
    final correct = questions[i].correctIndex;
    final id = questions[i].groupId;
    if (id != null &&
        (i == 0 || questions[i - 1].groupId != id) &&
        !groups.add(id)) {
      throw ArgumentError('Non-contiguous question group');
    }
    if (correct < 0 || correct >= optionCount) {
      throw ArgumentError.value(
        correct,
        'questions[$i].correctIndex',
        'must be 0–${optionCount - 1}',
      );
    }
  }
}

/// Shuffles checked [questions], possibly none. Internal to the package.
ShuffledVariant buildQuestions(
  List<ShuffleQuestion> questions,
  int code,
  int seed,
) {
  final n = questions.length;
  final rng = Prng(seed);

  final order = _questionOrder(questions, rng);

  // 2. Target letters; questions with locked options keep their own letter.
  final fixed = [
    for (final original in order)
      questions[original].lockOptionOrder
          ? questions[original].correctIndex
          : null,
  ];
  final targets = _targetLetters(fixed, rng);

  // 3. Correct option on its target, wrong ones shuffled into the rest.
  final optionOrders = <List<int>>[];
  for (var i = 0; i < n; i++) {
    final question = questions[order[i]];
    if (question.lockOptionOrder) {
      optionOrders.add(List.unmodifiable(List.generate(optionCount, (j) => j)));
      continue;
    }
    final wrong = [
      for (var j = 0; j < optionCount; j++)
        if (j != question.correctIndex) j,
    ];
    rng.shuffle(wrong);
    final perm = List.filled(optionCount, 0);
    var w = 0;
    for (var slot = 0; slot < optionCount; slot++) {
      perm[slot] = slot == targets[i] ? question.correctIndex : wrong[w++];
    }
    optionOrders.add(List.unmodifiable(perm));
  }

  return ShuffledVariant(
    code: code,
    seed: seed,
    questionOrder: List.unmodifiable(order),
    optionOrders: List.unmodifiable(optionOrders),
    answerKey: List.unmodifiable(targets),
  );
}

List<int> _questionOrder(List<ShuffleQuestion> questions, Prng rng) {
  if (!questions.any((q) => q.groupId != null)) {
    return shuffleFree(
      [for (var i = 0; i < questions.length; i++) i],
      (q) => questions[q].keepPosition,
      rng,
    );
  }
  // A pinned member anchors the whole block. Shuffle variable-size blocks
  // between anchors so no block can straddle a fixed position.
  final result = <int>[];
  final free = <List<int>>[];
  void flush() {
    rng.shuffle(free);
    result.addAll(free.expand((b) => b));
    free.clear();
  }

  for (var start = 0; start < questions.length;) {
    final first = questions[start];
    var end = start + 1;
    while (first.groupId != null &&
        end < questions.length &&
        questions[end].groupId == first.groupId) {
      end++;
    }
    var block = [for (var i = start; i < end; i++) i];
    if (first.shuffleWithinGroup) {
      block = shuffleFree(block, (q) => questions[q].keepPosition, rng);
    }
    if (block.any((i) => questions[i].keepPosition)) {
      flush();
      result.addAll(block);
    } else {
      free.add(block);
    }
    start = end;
  }
  flush();
  return result;
}

/// Shuffles the questions of [order] that are not [kept] among their places.
/// Internal to the package.
List<int> shuffleFree(List<int> order, bool Function(int) kept, Prng rng) {
  final slots = [
    for (final (i, q) in order.indexed)
      if (!kept(q)) i,
  ];
  final moved = [for (final i in slots) order[i]];
  rng.shuffle(moved);
  for (final (k, i) in slots.indexed) {
    order[i] = moved[k];
  }
  return order;
}

/// A letter (0–3) per printed position. [fixed] holds the letter of
/// positions that cannot change. The free positions get letters so that
/// every letter is used about n/4 times overall, in an order without a run
/// longer than [maxLetterRun] where the fixed letters allow it.
List<int> _targetLetters(List<int?> fixed, Prng rng) {
  final totals = List.filled(optionCount, 0);
  var free = 0;
  for (final letter in fixed) {
    if (letter == null) {
      free++;
    } else {
      totals[letter]++;
    }
  }
  // Each free slot goes to a least-used letter (ties broken at random).
  final quota = List.filled(optionCount, 0);
  for (var k = 0; k < free; k++) {
    var least = totals[0];
    for (final t in totals) {
      if (t < least) least = t;
    }
    final candidates = [
      for (var l = 0; l < optionCount; l++)
        if (totals[l] == least) l,
    ];
    final pick = candidates[rng.nextInt(candidates.length)];
    totals[pick]++;
    quota[pick]++;
  }

  List<int>? best;
  var bestRun = 1 << 30;
  for (var tries = 0; tries < _letterTries; tries++) {
    final sequence = _placeLetters(fixed, quota, rng);
    final run = _longestRun(sequence);
    if (run <= maxLetterRun) return sequence;
    if (run < bestRun) {
      best = sequence;
      bestRun = run;
    }
  }
  return best!;
}

List<int> _placeLetters(List<int?> fixed, List<int> quota, Prng rng) {
  final n = fixed.length;
  final remaining = List.of(quota);
  final sequence = List.filled(n, 0);
  for (var i = 0; i < n; i++) {
    final letter = fixed[i];
    if (letter != null) {
      sequence[i] = letter;
      continue;
    }
    final available = [
      for (var l = 0; l < optionCount; l++)
        if (remaining[l] > 0) l,
    ];
    final allowed = [
      for (final l in available)
        if (_runIfPlaced(sequence, fixed, i, l) <= maxLetterRun) l,
    ];
    final pool = allowed.isEmpty ? available : allowed;
    // Weighted by how many of each letter are left, so no letter piles up
    // at the end.
    var total = 0;
    for (final l in pool) {
      total += remaining[l];
    }
    var pick = rng.nextInt(total);
    var chosen = pool.last;
    for (final l in pool) {
      if (pick < remaining[l]) {
        chosen = l;
        break;
      }
      pick -= remaining[l];
    }
    sequence[i] = chosen;
    remaining[chosen]--;
  }
  return sequence;
}

/// Run of [letter] through position [i] if placed there: the letters already
/// placed before it plus the fixed letters right after it.
int _runIfPlaced(List<int> sequence, List<int?> fixed, int i, int letter) {
  var run = 1;
  for (var j = i - 1; j >= 0 && sequence[j] == letter; j--) {
    run++;
  }
  for (var j = i + 1; j < fixed.length && fixed[j] == letter; j++) {
    run++;
  }
  return run;
}

int _longestRun(List<int> letters) {
  var best = 0;
  var run = 0;
  for (var i = 0; i < letters.length; i++) {
    run = i > 0 && letters[i] == letters[i - 1] ? run + 1 : 1;
    if (run > best) best = run;
  }
  return best;
}
