/// Seeded 32-bit PRNG (Mulberry32). Written out instead of `dart:math`
/// Random so the sequence for a seed is fixed by this file, not by the SDK.
class Prng {
  Prng(int seed) : _state = seed & _mask;

  static const _mask = 0xFFFFFFFF;

  int _state;

  /// Next value in [0, 2^32).
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & _mask;
    var t = _imul(_state ^ (_state >> 15), _state | 1);
    t = ((t + _imul(t ^ (t >> 7), t | 61)) & _mask) ^ t;
    return (t ^ (t >> 14)) & _mask;
  }

  /// Uniform value in [0, max), without modulo bias.
  int nextInt(int max) {
    if (max <= 0 || max > _mask) {
      throw RangeError.range(max, 1, _mask, 'max');
    }
    final limit = 0x100000000 - (0x100000000 % max);
    while (true) {
      final value = nextUint32();
      if (value < limit) return value % max;
    }
  }

  /// Fisher–Yates shuffle of [list] in place.
  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }

  static int _imul(int a, int b) => (a * b) & _mask;
}

/// Seed of attempt [attempt] for variant [code], derived from [baseSeed]
/// (murmur3 finaliser over the three values). Always in [0, 2^32).
int deriveSeed(int baseSeed, int code, int attempt) {
  var h = _fmix(baseSeed & Prng._mask);
  for (final value in [code, attempt]) {
    h = _fmix(((h ^ (value & Prng._mask)) * 0x9E3779B1) & Prng._mask);
  }
  return h;
}

int _fmix(int h) {
  h ^= h >> 16;
  h = (h * 0x85EBCA6B) & Prng._mask;
  h ^= h >> 13;
  h = (h * 0xC2B2AE35) & Prng._mask;
  h ^= h >> 16;
  return h;
}
