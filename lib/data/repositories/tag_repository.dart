import 'package:drift/drift.dart';

import '../../domain/tag.dart';
import '../database.dart';
import '../ids.dart';

/// What a set of tags is put on.
enum TagTarget { bankQuestion, examSet }

/// Tag groups, tags and the tags on bank questions and exam sets.
///
/// The tag rules live here, not in screens: a single-select group gives at
/// most one tag per item, and a group only tags the item kinds it is used
/// for. Deleting a tag removes only its links; deleting a group removes its
/// tags (and their links). No question or exam set is ever deleted here.
class TagRepository {
  TagRepository(this._db);

  final AppDatabase _db;

  /// Every group in display order, each with its tags in order.
  Stream<List<TagGroupWithTags>> watchTagGroups() {
    final query =
        _db.select(_db.tagGroups).join([
          leftOuterJoin(_db.tags, _db.tags.groupId.equalsExp(_db.tagGroups.id)),
        ])..orderBy([
          OrderingTerm.asc(_db.tagGroups.position),
          OrderingTerm.asc(_db.tags.position),
        ]);
    return query.watch().map((rows) {
      final byId = <String, TagGroupWithTags>{};
      for (final row in rows) {
        final group = row.readTable(_db.tagGroups);
        final entry = byId.putIfAbsent(
          group.id,
          () => TagGroupWithTags(group, []),
        );
        final tag = row.readTableOrNull(_db.tags);
        if (tag != null) entry.tags.add(tag);
      }
      return byId.values.toList();
    });
  }

  /// Appends a group after the last one.
  Future<TagGroup> createGroup({
    required String name,
    TagColor color = TagColor.blue,
    bool singleSelect = false,
    bool forQuestions = true,
    bool forExamSets = true,
  }) => _db.transaction(() async {
    final group = TagGroup(
      id: newId(),
      name: name,
      color: color,
      singleSelect: singleSelect,
      forQuestions: forQuestions,
      forExamSets: forExamSets,
      position: await _nextGroupPosition(),
    );
    await _db
        .into(_db.tagGroups)
        .insert(
          TagGroupsCompanion.insert(
            id: group.id,
            name: group.name,
            color: group.color,
            singleSelect: group.singleSelect,
            forQuestions: group.forQuestions,
            forExamSets: group.forExamSets,
            position: group.position,
          ),
        );
    return group;
  });

  /// Saves name, colour and rules of [group].
  ///
  /// Throws [TagRuleException] when the new rules do not fit tags already in
  /// use: switching to single-select while an item has two tags of the
  /// group, or turning off questions or exam sets while some carry its tags.
  Future<void> updateGroup(TagGroup group) => _db.transaction(() async {
    if (group.singleSelect) {
      for (final target in TagTarget.values) {
        if (await _itemsWithSeveralTagsOf(group.id, target)) {
          throw TagRuleException(
            'Group ${group.id}: an item already has several of its tags',
          );
        }
      }
    }
    for (final (target, allowed) in [
      (TagTarget.bankQuestion, group.forQuestions),
      (TagTarget.examSet, group.forExamSets),
    ]) {
      if (!allowed && await _groupUsedOn(group.id, target)) {
        throw TagRuleException('Group ${group.id} is still used on $target');
      }
    }
    final updated =
        await (_db.update(
          _db.tagGroups,
        )..where((t) => t.id.equals(group.id))).write(
          TagGroupsCompanion(
            name: Value(group.name),
            color: Value(group.color),
            singleSelect: Value(group.singleSelect),
            forQuestions: Value(group.forQuestions),
            forExamSets: Value(group.forExamSets),
          ),
        );
    if (updated == 0) throw StateError('Tag group ${group.id} not found');
  });

  /// Deletes the group and its tags; items lose those tags but stay.
  Future<void> deleteGroup(String id) => _db.transaction(() async {
    await (_db.delete(_db.tagGroups)..where((t) => t.id.equals(id))).go();
  });

  /// Appends a tag at the end of its group.
  Future<Tag> createTag(String groupId, String name) =>
      _db.transaction(() async {
        final maxPosition = _db.tags.position.max();
        final last =
            await (_db.selectOnly(_db.tags)
                  ..addColumns([maxPosition])
                  ..where(_db.tags.groupId.equals(groupId)))
                .map((row) => row.read(maxPosition))
                .getSingle();
        final tag = Tag(
          id: newId(),
          groupId: groupId,
          name: name,
          position: last == null ? 0 : last + 1,
        );
        await _db
            .into(_db.tags)
            .insert(
              TagsCompanion.insert(
                id: tag.id,
                groupId: tag.groupId,
                name: tag.name,
                position: tag.position,
              ),
            );
        return tag;
      });

  Future<void> renameTag(String id, String name) => _db.transaction(() async {
    final updated = await (_db.update(
      _db.tags,
    )..where((t) => t.id.equals(id))).write(TagsCompanion(name: Value(name)));
    if (updated == 0) throw StateError('Tag $id not found');
  });

  /// Deletes the tag; items lose it but stay.
  Future<void> deleteTag(String id) => _db.transaction(() async {
    await (_db.delete(_db.tags)..where((t) => t.id.equals(id))).go();
  });

  /// Tag ids on a bank question.
  Stream<Set<String>> watchBankQuestionTagIds(String bankQuestionId) =>
      (_db.select(_db.bankQuestionTags)
            ..where((t) => t.bankQuestionId.equals(bankQuestionId)))
          .map((row) => row.tagId)
          .watch()
          .map((ids) => ids.toSet());

  /// Tag ids on an exam set.
  Stream<Set<String>> watchExamSetTagIds(String examSetId) =>
      (_db.select(_db.examSetTags)..where((t) => t.examSetId.equals(examSetId)))
          .map((row) => row.tagId)
          .watch()
          .map((ids) => ids.toSet());

  /// Replaces the tags of a bank question with [tagIds].
  Future<void> setBankQuestionTags(String bankQuestionId, Set<String> tagIds) =>
      _db.transaction(() async {
        await checkTagRules(_db, tagIds, TagTarget.bankQuestion);
        await (_db.delete(
          _db.bankQuestionTags,
        )..where((t) => t.bankQuestionId.equals(bankQuestionId))).go();
        for (final tagId in tagIds) {
          await _db
              .into(_db.bankQuestionTags)
              .insert(
                BankQuestionTagsCompanion.insert(
                  bankQuestionId: bankQuestionId,
                  tagId: tagId,
                ),
              );
        }
      });

  /// Replaces the tags of an exam set with [tagIds].
  Future<void> setExamSetTags(String examSetId, Set<String> tagIds) =>
      _db.transaction(() async {
        await checkTagRules(_db, tagIds, TagTarget.examSet);
        await (_db.delete(
          _db.examSetTags,
        )..where((t) => t.examSetId.equals(examSetId))).go();
        for (final tagId in tagIds) {
          await _db
              .into(_db.examSetTags)
              .insert(
                ExamSetTagsCompanion.insert(examSetId: examSetId, tagId: tagId),
              );
        }
      });

  Future<int> _nextGroupPosition() async {
    final maxPosition = _db.tagGroups.position.max();
    final last =
        await (_db.selectOnly(_db.tagGroups)..addColumns([maxPosition]))
            .map((row) => row.read(maxPosition))
            .getSingle();
    return last == null ? 0 : last + 1;
  }

  Future<bool> _itemsWithSeveralTagsOf(String groupId, TagTarget target) async {
    final (table, column) = _linkTable(target);
    final rows = await _db
        .customSelect(
          'SELECT 1 FROM $table l JOIN tag t ON t.id = l.tag_id '
          'WHERE t.group_id = ? GROUP BY l.$column HAVING COUNT(*) > 1 LIMIT 1',
          variables: [Variable.withString(groupId)],
        )
        .get();
    return rows.isNotEmpty;
  }

  Future<bool> _groupUsedOn(String groupId, TagTarget target) async {
    final (table, _) = _linkTable(target);
    final rows = await _db
        .customSelect(
          'SELECT 1 FROM $table l JOIN tag t ON t.id = l.tag_id '
          'WHERE t.group_id = ? LIMIT 1',
          variables: [Variable.withString(groupId)],
        )
        .get();
    return rows.isNotEmpty;
  }

  static (String, String) _linkTable(TagTarget target) => switch (target) {
    TagTarget.bankQuestion => ('bank_question_tag', 'bank_question_id'),
    TagTarget.examSet => ('exam_set_tag', 'exam_set_id'),
  };
}

/// Throws [TagRuleException] unless [tagIds] may all go on one [target]
/// item: every group is used for that kind of item, and a single-select
/// group contributes at most one tag. Unknown ids throw [StateError].
Future<void> checkTagRules(
  AppDatabase db,
  Set<String> tagIds,
  TagTarget target,
) async {
  if (tagIds.isEmpty) return;
  final rows = await (db.select(db.tags).join([
    innerJoin(db.tagGroups, db.tagGroups.id.equalsExp(db.tags.groupId)),
  ])..where(db.tags.id.isIn(tagIds))).get();
  if (rows.length != tagIds.length) {
    final found = {for (final r in rows) r.readTable(db.tags).id};
    throw StateError('Unknown tag ids: ${tagIds.difference(found)}');
  }
  final perGroup = <String, int>{};
  for (final row in rows) {
    final group = row.readTable(db.tagGroups);
    final allowed = switch (target) {
      TagTarget.bankQuestion => group.forQuestions,
      TagTarget.examSet => group.forExamSets,
    };
    if (!allowed) {
      throw TagRuleException('Group "${group.name}" is not used on $target');
    }
    final count = perGroup[group.id] = (perGroup[group.id] ?? 0) + 1;
    if (group.singleSelect && count > 1) {
      throw TagRuleException('Group "${group.name}" allows only one tag');
    }
  }
}
