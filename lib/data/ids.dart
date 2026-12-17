import 'dart:math';

import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// New random primary key.
String newId() => _uuid.v4();

/// Letters and digits that cannot be confused when read off paper
/// (no I, O, 0, 1).
const shortIdAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// New 6-character exam set code for the answer-sheet QR.
String newShortId([Random? random]) {
  final rng = random ?? Random.secure();
  return String.fromCharCodes([
    for (var i = 0; i < 6; i++)
      shortIdAlphabet.codeUnitAt(rng.nextInt(shortIdAlphabet.length)),
  ]);
}
