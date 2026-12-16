import 'package:drift/drift.dart';

import '../../domain/variant.dart';
import '../database.dart';
import '../ids.dart';

/// Stored variants ("mã đề") of an exam set.
class VariantRepository {
  VariantRepository(this._db);

  final AppDatabase _db;

  /// Variants of an exam set by code.
  Stream<List<Variant>> watchVariants(String examSetId) =>
      (_db.select(_db.variants)
            ..where((t) => t.examSetId.equals(examSetId))
            ..orderBy([(t) => OrderingTerm.asc(t.code)]))
          .watch();

  Future<Variant?> findByCode(String examSetId, int code) =>
      (_db.select(_db.variants)
            ..where((t) => t.examSetId.equals(examSetId) & t.code.equals(code)))
          .getSingleOrNull();

  /// Stores [drafts] for an exam set in one transaction; all or none.
  Future<List<Variant>> addVariants(
    String examSetId,
    List<VariantDraft> drafts,
  ) => _db.transaction(() async {
    final saved = <Variant>[];
    for (final draft in drafts) {
      final variant = Variant(
        id: newId(),
        examSetId: examSetId,
        code: draft.code,
        seed: draft.seed,
        questionOrder: draft.questionOrder,
        optionOrders: draft.optionOrders,
        answerKey: draft.answerKey,
        contentHash: draft.contentHash,
      );
      await _db
          .into(_db.variants)
          .insert(
            VariantsCompanion.insert(
              id: variant.id,
              examSetId: examSetId,
              code: variant.code,
              seed: variant.seed,
              questionOrder: variant.questionOrder,
              optionOrders: variant.optionOrders,
              answerKey: variant.answerKey,
              contentHash: variant.contentHash,
            ),
          );
      saved.add(variant);
    }
    return saved;
  });

  /// Deletes a variant and its submissions.
  Future<void> deleteVariant(String id) => _db.transaction(() async {
    await (_db.delete(_db.variants)..where((t) => t.id.equals(id))).go();
  });
}
