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
  Stream<List<TagGroupWithTags>> watchTagGroups() =>
      _groupsQuery().watch().map(_groupTags);

  /// The groups as they are now; see [watchTagGroups].
  Future<List<TagGroupWithTags>> getTagGroups() =>
      _groupsQuery().get().then(_groupTags);

  JoinedSelectStatement<HasResultSet, dynamic> _groupsQuery() =>
      _db.select(_db.tagGroups).join([
        leftOuterJoin(_db.tags, _db.tags.groupId.equalsExp(_db.tagGroups.id)),
      ])..orderBy([
        OrderingTerm.asc(_db.tagGroups.position),
        OrderingTerm.asc(_db.tags.position),
      ]);

  List<TagGroupWithTags> _groupTags(List<TypedResult> rows) {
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
  }

  /// Appends a group after the last one.
  ///
  /// Throws [TagLimitException] past [maxTagGroups], [TagNameTakenException]
  /// when another group has the name (case ignored) and [ArgumentError] for
  /// a blank name.
  Future<TagGroup> createGroup({
    required String name,
    TagColor color = TagColor.blue,
    bool singleSelect = false,
    bool forQuestions = true,
    bool forExamSets = true,
  }) => _db.transaction(() async {
    final cleanName = _cleanName(name);
    await _checkGroupLimit();
    await _checkGroupName(cleanName);
    final group = TagGroup(
      id: newId(),
      name: cleanName,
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
  /// group (unless [keepSeveralTags]: those items stay as they are and the
  /// rule applies from their next tagging), or turning off questions or exam
  /// sets while some carry its tags. Throws [TagNameTakenException] when
  /// another group has the name.
  Future<void> updateGroup(TagGroup group, {bool keepSeveralTags = false}) =>
      _db.transaction(
        () => _writeGroup(
          id: group.id,
          name: _cleanName(group.name),
          color: group.color,
          singleSelect: group.singleSelect,
          forQuestions: group.forQuestions,
          forExamSets: group.forExamSets,
          keepSeveralTags: keepSeveralTags,
        ),
      );

  /// Saves the edit screen (K08) in one transaction and returns the group
  /// id: a new group goes last; for an existing one, its tags become exactly
  /// [TagGroupEdit.tags] in that order (missing ones are deleted, which only
  /// removes their links).
  ///
  /// Same rules and exceptions as [createGroup], [updateGroup] and
  /// [createTag]; nothing is written when one fails.
  Future<String> saveGroup(TagGroupEdit edit, {bool keepSeveralTags = false}) =>
      _db.transaction(() async {
        final name = _cleanName(edit.name);
        final tagNames = [for (final t in edit.tags) _cleanName(t.name)];
        if (tagNames.length > maxTagsPerGroup) {
          throw const TagLimitException('Too many tags in one group');
        }
        final seen = <String>{};
        for (final tagName in tagNames) {
          if (!seen.add(tagNameKey(tagName))) {
            throw TagNameTakenException(tagName);
          }
        }

        final String groupId;
        final editId = edit.id;
        if (editId == null) {
          await _checkGroupLimit();
          await _checkGroupName(name);
          groupId = newId();
          await _db
              .into(_db.tagGroups)
              .insert(
                TagGroupsCompanion.insert(
                  id: groupId,
                  name: name,
                  color: edit.color,
                  singleSelect: edit.singleSelect,
                  forQuestions: edit.forQuestions,
                  forExamSets: edit.forExamSets,
                  position: await _nextGroupPosition(),
                ),
              );
        } else {
          groupId = editId;
          final existing = await _tagIdsOf(groupId);
          final kept = {for (final t in edit.tags) ?t.id};
          if (!existing.containsAll(kept)) {
            throw StateError('Tags ${kept.difference(existing)} not in group');
          }
          await (_db.delete(
            _db.tags,
          )..where((t) => t.id.isIn(existing.difference(kept)))).go();
          await _writeGroup(
            id: groupId,
            name: name,
            color: edit.color,
            singleSelect: edit.singleSelect,
            forQuestions: edit.forQuestions,
            forExamSets: edit.forExamSets,
            keepSeveralTags: keepSeveralTags,
          );
        }

        for (final (position, tag) in edit.tags.indexed) {
          final tagId = tag.id;
          if (tagId == null) {
            await _db
                .into(_db.tags)
                .insert(
                  TagsCompanion.insert(
                    id: newId(),
                    groupId: groupId,
                    name: tagNames[position],
                    position: position,
                  ),
                );
          } else {
            await (_db.update(
              _db.tags,
            )..where((t) => t.id.equals(tagId))).write(
              TagsCompanion(
                name: Value(tagNames[position]),
                position: Value(position),
              ),
            );
          }
        }
        return groupId;
      });

  /// Puts the groups in the order of [groupIds], which must name every
  /// group once.
  Future<void> reorderGroups(List<String> groupIds) =>
      _db.transaction(() async {
        final existing = {
          for (final g in await _db.select(_db.tagGroups).get()) g.id,
        };
        _checkSameIds(groupIds, existing);
        for (final (position, id) in groupIds.indexed) {
          await (_db.update(_db.tagGroups)..where((t) => t.id.equals(id)))
              .write(TagGroupsCompanion(position: Value(position)));
        }
      });

  /// Puts the tags of [groupId] in the order of [tagIds], which must name
  /// every tag of the group once.
  Future<void> reorderTags(String groupId, List<String> tagIds) =>
      _db.transaction(() async {
        _checkSameIds(tagIds, await _tagIdsOf(groupId));
        for (final (position, id) in tagIds.indexed) {
          await (_db.update(_db.tags)..where((t) => t.id.equals(id))).write(
            TagsCompanion(position: Value(position)),
          );
        }
      });

  /// Questions and exam sets that carry the tag (US-46-AC4).
  Future<TagUsage> tagUsage(String tagId) async {
    final row = await _db
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM bank_question_tag WHERE tag_id = ?1) '
          'AS q, (SELECT COUNT(*) FROM exam_set_tag WHERE tag_id = ?1) AS e',
          variables: [Variable.withString(tagId)],
        )
        .getSingle();
    return TagUsage(
      questions: row.read<int>('q'),
      examSets: row.read<int>('e'),
    );
  }

  /// Questions and exam sets that carry at least one tag of the group, each
  /// counted once (US-46-AC4).
  Future<TagUsage> groupUsage(String groupId) async {
    final row = await _db
        .customSelect(
          'SELECT (SELECT COUNT(DISTINCT l.bank_question_id) '
          'FROM bank_question_tag l JOIN tag t ON t.id = l.tag_id '
          'WHERE t.group_id = ?1) AS q, '
          '(SELECT COUNT(DISTINCT l.exam_set_id) '
          'FROM exam_set_tag l JOIN tag t ON t.id = l.tag_id '
          'WHERE t.group_id = ?1) AS e',
          variables: [Variable.withString(groupId)],
        )
        .getSingle();
    return TagUsage(
      questions: row.read<int>('q'),
      examSets: row.read<int>('e'),
    );
  }

  /// Questions and exam sets with more than one tag of the group: what the
  /// warning shows before switching it to "Chỉ 1 tag".
  Future<TagUsage> itemsWithSeveralTags(String groupId) async {
    Future<int> count(TagTarget target) async {
      final (table, column) = _linkTable(target);
      final row = await _db
          .customSelect(
            'SELECT COUNT(*) AS c FROM (SELECT 1 FROM $table l '
            'JOIN tag t ON t.id = l.tag_id WHERE t.group_id = ? '
            'GROUP BY l.$column HAVING COUNT(*) > 1)',
            variables: [Variable.withString(groupId)],
          )
          .getSingle();
      return row.read<int>('c');
    }

    return TagUsage(
      questions: await count(TagTarget.bankQuestion),
      examSets: await count(TagTarget.examSet),
    );
  }

  /// Number of bank questions per tag of the group; tags on none are
  /// missing from the map.
  Stream<Map<String, int>> watchTagQuestionCounts(String groupId) => _db
      .customSelect(
        'SELECT l.tag_id AS id, COUNT(*) AS c FROM bank_question_tag l '
        'JOIN tag t ON t.id = l.tag_id WHERE t.group_id = ? GROUP BY l.tag_id',
        variables: [Variable.withString(groupId)],
        readsFrom: {_db.tags, _db.bankQuestionTags},
      )
      .watch()
      .map(
        (rows) => {
          for (final r in rows) r.read<String>('id'): r.read<int>('c'),
        },
      );

  /// Deletes the group and its tags; items lose those tags but stay.
  Future<void> deleteGroup(String id) => _db.transaction(() async {
    await (_db.delete(_db.tagGroups)..where((t) => t.id.equals(id))).go();
  });

  /// Appends a tag at the end of its group.
  ///
  /// Throws [TagLimitException] past [maxTagsPerGroup],
  /// [TagNameTakenException] when the group has the name (case ignored) and
  /// [ArgumentError] for a blank name.
  Future<Tag> createTag(String groupId, String name) => _db.transaction(
    () async {
      final cleanName = _cleanName(name);
      final siblings = await (_db.select(
        _db.tags,
      )..where((t) => t.groupId.equals(groupId))).get();
      if (siblings.length >= maxTagsPerGroup) {
        throw const TagLimitException('Too many tags in one group');
      }
      _checkUnique(cleanName, siblings.map((t) => t.name));
      final last = siblings.fold(-1, (m, t) => t.position > m ? t.position : m);
      final tag = Tag(
        id: newId(),
        groupId: groupId,
        name: cleanName,
        position: last + 1,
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
    },
  );

  /// Throws [TagNameTakenException] when another tag of the group has the
  /// name (case ignored).
  Future<void> renameTag(String id, String name) => _db.transaction(() async {
    final cleanName = _cleanName(name);
    final tag = await (_db.select(
      _db.tags,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (tag == null) throw StateError('Tag $id not found');
    final siblings =
        await (_db.select(_db.tags)..where(
              (t) => t.groupId.equals(tag.groupId) & t.id.equals(id).not(),
            ))
            .get();
    _checkUnique(cleanName, siblings.map((t) => t.name));
    await (_db.update(_db.tags)..where((t) => t.id.equals(id))).write(
      TagsCompanion(name: Value(cleanName)),
    );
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

  /// Exam tags that may also be attached to bank questions (K06).
  Future<Set<String>> bankTagsFromExam(String examSetId) async {
    final rows = await _db
        .customSelect(
          'SELECT e.tag_id FROM exam_set_tag e '
          'JOIN tag t ON t.id = e.tag_id '
          'JOIN tag_group g ON g.id = t.group_id '
          'WHERE e.exam_set_id = ? AND g.for_questions = 1',
          variables: [Variable.withString(examSetId)],
        )
        .get();
    return {for (final row in rows) row.read<String>('tag_id')};
  }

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

  /// Replaces the tags of several bank questions in one transaction: each
  /// key gets its value. A rule violation stores nothing.
  Future<void> setTagsOfBankQuestions(
    Map<String, Set<String>> tagIdsByQuestion,
  ) => _db.transaction(() async {
    for (final MapEntry(key: id, value: tagIds) in tagIdsByQuestion.entries) {
      await setBankQuestionTags(id, tagIds);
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

  Future<void> _writeGroup({
    required String id,
    required String name,
    required TagColor color,
    required bool singleSelect,
    required bool forQuestions,
    required bool forExamSets,
    required bool keepSeveralTags,
  }) async {
    await _checkGroupName(name, exceptId: id);
    if (singleSelect && !keepSeveralTags) {
      for (final target in TagTarget.values) {
        if (await _itemsWithSeveralTagsOf(id, target)) {
          throw TagRuleException(
            'Group $id: an item already has several of its tags',
          );
        }
      }
    }
    for (final (target, allowed) in [
      (TagTarget.bankQuestion, forQuestions),
      (TagTarget.examSet, forExamSets),
    ]) {
      if (!allowed && await _groupUsedOn(id, target)) {
        throw TagRuleException('Group $id is still used on $target');
      }
    }
    final updated =
        await (_db.update(_db.tagGroups)..where((t) => t.id.equals(id))).write(
          TagGroupsCompanion(
            name: Value(name),
            color: Value(color),
            singleSelect: Value(singleSelect),
            forQuestions: Value(forQuestions),
            forExamSets: Value(forExamSets),
          ),
        );
    if (updated == 0) throw StateError('Tag group $id not found');
  }

  Future<void> _checkGroupLimit() async {
    final count = _db.tagGroups.id.count();
    final n = await (_db.selectOnly(
      _db.tagGroups,
    )..addColumns([count])).map((row) => row.read(count)!).getSingle();
    if (n >= maxTagGroups) {
      throw const TagLimitException('Too many tag groups');
    }
  }

  Future<void> _checkGroupName(String name, {String? exceptId}) async {
    final others =
        await (_db.select(_db.tagGroups)..where(
              (t) => exceptId == null
                  ? const Constant(true)
                  : t.id.equals(exceptId).not(),
            ))
            .get();
    _checkUnique(name, others.map((g) => g.name));
  }

  Future<Set<String>> _tagIdsOf(String groupId) async => {
    for (final t in await (_db.select(
      _db.tags,
    )..where((t) => t.groupId.equals(groupId))).get())
      t.id,
  };

  static String _cleanName(String name) {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError.value(name, 'name', 'is blank');
    return clean;
  }

  static void _checkUnique(String name, Iterable<String> others) {
    final key = tagNameKey(name);
    if (others.any((other) => tagNameKey(other) == key)) {
      throw TagNameTakenException(name);
    }
  }

  static void _checkSameIds(List<String> ordered, Set<String> existing) {
    if (ordered.length != existing.length || !existing.containsAll(ordered)) {
      throw ArgumentError.value(ordered, 'ids', 'must list each one once');
    }
  }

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
