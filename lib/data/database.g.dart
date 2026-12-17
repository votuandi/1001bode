// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ExamSetsTable extends ExamSets with TableInfo<$ExamSetsTable, ExamSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortIdMeta = const VerificationMeta(
    'shortId',
  );
  @override
  late final GeneratedColumn<String> shortId = GeneratedColumn<String>(
    'short_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 6,
      maxTextLength: 6,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<int> grade = GeneratedColumn<int>(
    'grade',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<int> durationMin = GeneratedColumn<int>(
    'duration_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxScoreMeta = const VerificationMeta(
    'maxScore',
  );
  @override
  late final GeneratedColumn<double> maxScore = GeneratedColumn<double>(
    'max_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _roundingStepMeta = const VerificationMeta(
    'roundingStep',
  );
  @override
  late final GeneratedColumn<double> roundingStep = GeneratedColumn<double>(
    'rounding_step',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.25),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExamSetStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ExamSetStatus>($ExamSetsTable.$converterstatus);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shortId,
    title,
    subject,
    grade,
    durationMin,
    maxScore,
    roundingStep,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_set';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('short_id')) {
      context.handle(
        _shortIdMeta,
        shortId.isAcceptableOrUnknown(data['short_id']!, _shortIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shortIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    }
    if (data.containsKey('max_score')) {
      context.handle(
        _maxScoreMeta,
        maxScore.isAcceptableOrUnknown(data['max_score']!, _maxScoreMeta),
      );
    }
    if (data.containsKey('rounding_step')) {
      context.handle(
        _roundingStepMeta,
        roundingStep.isAcceptableOrUnknown(
          data['rounding_step']!,
          _roundingStepMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shortId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      ),
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grade'],
      ),
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_min'],
      ),
      maxScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_score'],
      )!,
      roundingStep: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rounding_step'],
      )!,
      status: $ExamSetsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExamSetsTable createAlias(String alias) {
    return $ExamSetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExamSetStatus, String, String> $converterstatus =
      const EnumNameConverter<ExamSetStatus>(ExamSetStatus.values);
}

class ExamSetsCompanion extends UpdateCompanion<ExamSet> {
  final Value<String> id;
  final Value<String> shortId;
  final Value<String> title;
  final Value<String?> subject;
  final Value<int?> grade;
  final Value<int?> durationMin;
  final Value<double> maxScore;
  final Value<double> roundingStep;
  final Value<ExamSetStatus> status;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ExamSetsCompanion({
    this.id = const Value.absent(),
    this.shortId = const Value.absent(),
    this.title = const Value.absent(),
    this.subject = const Value.absent(),
    this.grade = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.maxScore = const Value.absent(),
    this.roundingStep = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamSetsCompanion.insert({
    required String id,
    required String shortId,
    required String title,
    this.subject = const Value.absent(),
    this.grade = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.maxScore = const Value.absent(),
    this.roundingStep = const Value.absent(),
    required ExamSetStatus status,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shortId = Value(shortId),
       title = Value(title),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<ExamSet> custom({
    Expression<String>? id,
    Expression<String>? shortId,
    Expression<String>? title,
    Expression<String>? subject,
    Expression<int>? grade,
    Expression<int>? durationMin,
    Expression<double>? maxScore,
    Expression<double>? roundingStep,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shortId != null) 'short_id': shortId,
      if (title != null) 'title': title,
      if (subject != null) 'subject': subject,
      if (grade != null) 'grade': grade,
      if (durationMin != null) 'duration_min': durationMin,
      if (maxScore != null) 'max_score': maxScore,
      if (roundingStep != null) 'rounding_step': roundingStep,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamSetsCompanion copyWith({
    Value<String>? id,
    Value<String>? shortId,
    Value<String>? title,
    Value<String?>? subject,
    Value<int?>? grade,
    Value<int?>? durationMin,
    Value<double>? maxScore,
    Value<double>? roundingStep,
    Value<ExamSetStatus>? status,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ExamSetsCompanion(
      id: id ?? this.id,
      shortId: shortId ?? this.shortId,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      grade: grade ?? this.grade,
      durationMin: durationMin ?? this.durationMin,
      maxScore: maxScore ?? this.maxScore,
      roundingStep: roundingStep ?? this.roundingStep,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shortId.present) {
      map['short_id'] = Variable<String>(shortId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (grade.present) {
      map['grade'] = Variable<int>(grade.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<int>(durationMin.value);
    }
    if (maxScore.present) {
      map['max_score'] = Variable<double>(maxScore.value);
    }
    if (roundingStep.present) {
      map['rounding_step'] = Variable<double>(roundingStep.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ExamSetsTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamSetsCompanion(')
          ..write('id: $id, ')
          ..write('shortId: $shortId, ')
          ..write('title: $title, ')
          ..write('subject: $subject, ')
          ..write('grade: $grade, ')
          ..write('durationMin: $durationMin, ')
          ..write('maxScore: $maxScore, ')
          ..write('roundingStep: $roundingStep, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionsTable extends Questions
    with TableInfo<$QuestionsTable, Question> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examSetIdMeta = const VerificationMeta(
    'examSetId',
  );
  @override
  late final GeneratedColumn<String> examSetId = GeneratedColumn<String>(
    'exam_set_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exam_set (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuestionType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<QuestionType>($QuestionsTable.$convertertype);
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockOptionOrderMeta = const VerificationMeta(
    'lockOptionOrder',
  );
  @override
  late final GeneratedColumn<bool> lockOptionOrder = GeneratedColumn<bool>(
    'lock_option_order',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("lock_option_order" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examSetId,
    position,
    type,
    content,
    imagePath,
    lockOptionOrder,
    groupId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question';
  @override
  VerificationContext validateIntegrity(
    Insertable<Question> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('exam_set_id')) {
      context.handle(
        _examSetIdMeta,
        examSetId.isAcceptableOrUnknown(data['exam_set_id']!, _examSetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examSetIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('lock_option_order')) {
      context.handle(
        _lockOptionOrderMeta,
        lockOptionOrder.isAcceptableOrUnknown(
          data['lock_option_order']!,
          _lockOptionOrderMeta,
        ),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Question map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Question(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      examSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_set_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      type: $QuestionsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      lockOptionOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}lock_option_order'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      ),
    );
  }

  @override
  $QuestionsTable createAlias(String alias) {
    return $QuestionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<QuestionType, String, String> $convertertype =
      const EnumNameConverter<QuestionType>(QuestionType.values);
}

class QuestionsCompanion extends UpdateCompanion<Question> {
  final Value<String> id;
  final Value<String> examSetId;
  final Value<int> position;
  final Value<QuestionType> type;
  final Value<String> content;
  final Value<String?> imagePath;
  final Value<bool> lockOptionOrder;
  final Value<String?> groupId;
  final Value<int> rowid;
  const QuestionsCompanion({
    this.id = const Value.absent(),
    this.examSetId = const Value.absent(),
    this.position = const Value.absent(),
    this.type = const Value.absent(),
    this.content = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.lockOptionOrder = const Value.absent(),
    this.groupId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionsCompanion.insert({
    required String id,
    required String examSetId,
    required int position,
    required QuestionType type,
    required String content,
    this.imagePath = const Value.absent(),
    this.lockOptionOrder = const Value.absent(),
    this.groupId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       examSetId = Value(examSetId),
       position = Value(position),
       type = Value(type),
       content = Value(content);
  static Insertable<Question> custom({
    Expression<String>? id,
    Expression<String>? examSetId,
    Expression<int>? position,
    Expression<String>? type,
    Expression<String>? content,
    Expression<String>? imagePath,
    Expression<bool>? lockOptionOrder,
    Expression<String>? groupId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examSetId != null) 'exam_set_id': examSetId,
      if (position != null) 'position': position,
      if (type != null) 'type': type,
      if (content != null) 'content': content,
      if (imagePath != null) 'image_path': imagePath,
      if (lockOptionOrder != null) 'lock_option_order': lockOptionOrder,
      if (groupId != null) 'group_id': groupId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? examSetId,
    Value<int>? position,
    Value<QuestionType>? type,
    Value<String>? content,
    Value<String?>? imagePath,
    Value<bool>? lockOptionOrder,
    Value<String?>? groupId,
    Value<int>? rowid,
  }) {
    return QuestionsCompanion(
      id: id ?? this.id,
      examSetId: examSetId ?? this.examSetId,
      position: position ?? this.position,
      type: type ?? this.type,
      content: content ?? this.content,
      imagePath: imagePath ?? this.imagePath,
      lockOptionOrder: lockOptionOrder ?? this.lockOptionOrder,
      groupId: groupId ?? this.groupId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (examSetId.present) {
      map['exam_set_id'] = Variable<String>(examSetId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $QuestionsTable.$convertertype.toSql(type.value),
      );
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (lockOptionOrder.present) {
      map['lock_option_order'] = Variable<bool>(lockOptionOrder.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsCompanion(')
          ..write('id: $id, ')
          ..write('examSetId: $examSetId, ')
          ..write('position: $position, ')
          ..write('type: $type, ')
          ..write('content: $content, ')
          ..write('imagePath: $imagePath, ')
          ..write('lockOptionOrder: $lockOptionOrder, ')
          ..write('groupId: $groupId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnswerOptionsTable extends AnswerOptions
    with TableInfo<$AnswerOptionsTable, AnswerOption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnswerOptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES question (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _originalIndexMeta = const VerificationMeta(
    'originalIndex',
  );
  @override
  late final GeneratedColumn<int> originalIndex = GeneratedColumn<int>(
    'original_index',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('original_index BETWEEN 0 AND 3'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    questionId,
    originalIndex,
    content,
    imagePath,
    isCorrect,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'option';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnswerOption> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('original_index')) {
      context.handle(
        _originalIndexMeta,
        originalIndex.isAcceptableOrUnknown(
          data['original_index']!,
          _originalIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalIndexMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {questionId, originalIndex},
  ];
  @override
  AnswerOption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnswerOption(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      originalIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_index'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
    );
  }

  @override
  $AnswerOptionsTable createAlias(String alias) {
    return $AnswerOptionsTable(attachedDatabase, alias);
  }
}

class AnswerOptionsCompanion extends UpdateCompanion<AnswerOption> {
  final Value<String> id;
  final Value<String> questionId;
  final Value<int> originalIndex;
  final Value<String> content;
  final Value<String?> imagePath;
  final Value<bool> isCorrect;
  final Value<int> rowid;
  const AnswerOptionsCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.originalIndex = const Value.absent(),
    this.content = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnswerOptionsCompanion.insert({
    required String id,
    required String questionId,
    required int originalIndex,
    required String content,
    this.imagePath = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       questionId = Value(questionId),
       originalIndex = Value(originalIndex),
       content = Value(content);
  static Insertable<AnswerOption> custom({
    Expression<String>? id,
    Expression<String>? questionId,
    Expression<int>? originalIndex,
    Expression<String>? content,
    Expression<String>? imagePath,
    Expression<bool>? isCorrect,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (originalIndex != null) 'original_index': originalIndex,
      if (content != null) 'content': content,
      if (imagePath != null) 'image_path': imagePath,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnswerOptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? questionId,
    Value<int>? originalIndex,
    Value<String>? content,
    Value<String?>? imagePath,
    Value<bool>? isCorrect,
    Value<int>? rowid,
  }) {
    return AnswerOptionsCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      originalIndex: originalIndex ?? this.originalIndex,
      content: content ?? this.content,
      imagePath: imagePath ?? this.imagePath,
      isCorrect: isCorrect ?? this.isCorrect,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (originalIndex.present) {
      map['original_index'] = Variable<int>(originalIndex.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnswerOptionsCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('originalIndex: $originalIndex, ')
          ..write('content: $content, ')
          ..write('imagePath: $imagePath, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VariantsTable extends Variants with TableInfo<$VariantsTable, Variant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VariantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examSetIdMeta = const VerificationMeta(
    'examSetId',
  );
  @override
  late final GeneratedColumn<String> examSetId = GeneratedColumn<String>(
    'exam_set_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exam_set (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seedMeta = const VerificationMeta('seed');
  @override
  late final GeneratedColumn<int> seed = GeneratedColumn<int>(
    'seed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> questionOrder =
      GeneratedColumn<String>(
        'question_order',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int>>($VariantsTable.$converterquestionOrder);
  @override
  late final GeneratedColumnWithTypeConverter<List<List<int>>, String>
  optionOrders = GeneratedColumn<String>(
    'option_orders',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<List<int>>>($VariantsTable.$converteroptionOrders);
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> answerKey =
      GeneratedColumn<String>(
        'answer_key',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int>>($VariantsTable.$converteranswerKey);
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examSetId,
    code,
    seed,
    questionOrder,
    optionOrders,
    answerKey,
    contentHash,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'variant';
  @override
  VerificationContext validateIntegrity(
    Insertable<Variant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('exam_set_id')) {
      context.handle(
        _examSetIdMeta,
        examSetId.isAcceptableOrUnknown(data['exam_set_id']!, _examSetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examSetIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('seed')) {
      context.handle(
        _seedMeta,
        seed.isAcceptableOrUnknown(data['seed']!, _seedMeta),
      );
    } else if (isInserting) {
      context.missing(_seedMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {examSetId, code},
  ];
  @override
  Variant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Variant(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      examSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_set_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      seed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed'],
      )!,
      questionOrder: $VariantsTable.$converterquestionOrder.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}question_order'],
        )!,
      ),
      optionOrders: $VariantsTable.$converteroptionOrders.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}option_orders'],
        )!,
      ),
      answerKey: $VariantsTable.$converteranswerKey.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}answer_key'],
        )!,
      ),
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
    );
  }

  @override
  $VariantsTable createAlias(String alias) {
    return $VariantsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int>, String> $converterquestionOrder =
      const IntListConverter();
  static TypeConverter<List<List<int>>, String> $converteroptionOrders =
      const IntMatrixConverter();
  static TypeConverter<List<int>, String> $converteranswerKey =
      const IntListConverter();
}

class VariantsCompanion extends UpdateCompanion<Variant> {
  final Value<String> id;
  final Value<String> examSetId;
  final Value<int> code;
  final Value<int> seed;
  final Value<List<int>> questionOrder;
  final Value<List<List<int>>> optionOrders;
  final Value<List<int>> answerKey;
  final Value<String> contentHash;
  final Value<int> rowid;
  const VariantsCompanion({
    this.id = const Value.absent(),
    this.examSetId = const Value.absent(),
    this.code = const Value.absent(),
    this.seed = const Value.absent(),
    this.questionOrder = const Value.absent(),
    this.optionOrders = const Value.absent(),
    this.answerKey = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VariantsCompanion.insert({
    required String id,
    required String examSetId,
    required int code,
    required int seed,
    required List<int> questionOrder,
    required List<List<int>> optionOrders,
    required List<int> answerKey,
    required String contentHash,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       examSetId = Value(examSetId),
       code = Value(code),
       seed = Value(seed),
       questionOrder = Value(questionOrder),
       optionOrders = Value(optionOrders),
       answerKey = Value(answerKey),
       contentHash = Value(contentHash);
  static Insertable<Variant> custom({
    Expression<String>? id,
    Expression<String>? examSetId,
    Expression<int>? code,
    Expression<int>? seed,
    Expression<String>? questionOrder,
    Expression<String>? optionOrders,
    Expression<String>? answerKey,
    Expression<String>? contentHash,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examSetId != null) 'exam_set_id': examSetId,
      if (code != null) 'code': code,
      if (seed != null) 'seed': seed,
      if (questionOrder != null) 'question_order': questionOrder,
      if (optionOrders != null) 'option_orders': optionOrders,
      if (answerKey != null) 'answer_key': answerKey,
      if (contentHash != null) 'content_hash': contentHash,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VariantsCompanion copyWith({
    Value<String>? id,
    Value<String>? examSetId,
    Value<int>? code,
    Value<int>? seed,
    Value<List<int>>? questionOrder,
    Value<List<List<int>>>? optionOrders,
    Value<List<int>>? answerKey,
    Value<String>? contentHash,
    Value<int>? rowid,
  }) {
    return VariantsCompanion(
      id: id ?? this.id,
      examSetId: examSetId ?? this.examSetId,
      code: code ?? this.code,
      seed: seed ?? this.seed,
      questionOrder: questionOrder ?? this.questionOrder,
      optionOrders: optionOrders ?? this.optionOrders,
      answerKey: answerKey ?? this.answerKey,
      contentHash: contentHash ?? this.contentHash,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (examSetId.present) {
      map['exam_set_id'] = Variable<String>(examSetId.value);
    }
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (seed.present) {
      map['seed'] = Variable<int>(seed.value);
    }
    if (questionOrder.present) {
      map['question_order'] = Variable<String>(
        $VariantsTable.$converterquestionOrder.toSql(questionOrder.value),
      );
    }
    if (optionOrders.present) {
      map['option_orders'] = Variable<String>(
        $VariantsTable.$converteroptionOrders.toSql(optionOrders.value),
      );
    }
    if (answerKey.present) {
      map['answer_key'] = Variable<String>(
        $VariantsTable.$converteranswerKey.toSql(answerKey.value),
      );
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VariantsCompanion(')
          ..write('id: $id, ')
          ..write('examSetId: $examSetId, ')
          ..write('code: $code, ')
          ..write('seed: $seed, ')
          ..write('questionOrder: $questionOrder, ')
          ..write('optionOrders: $optionOrders, ')
          ..write('answerKey: $answerKey, ')
          ..write('contentHash: $contentHash, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubmissionsTable extends Submissions
    with TableInfo<$SubmissionsTable, Submission> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubmissionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES variant (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentCodeMeta = const VerificationMeta(
    'studentCode',
  );
  @override
  late final GeneratedColumn<String> studentCode = GeneratedColumn<String>(
    'student_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<List<double>>, String>
  rawMarks = GeneratedColumn<String>(
    'raw_marks',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<List<double>>>($SubmissionsTable.$converterrawMarks);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SubmissionStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SubmissionStatus>($SubmissionsTable.$converterstatus);
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scannedAtMeta = const VerificationMeta(
    'scannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> scannedAt = GeneratedColumn<DateTime>(
    'scanned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    variantId,
    studentCode,
    rawMarks,
    score,
    correctCount,
    status,
    imagePath,
    scannedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'submission';
  @override
  VerificationContext validateIntegrity(
    Insertable<Submission> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('student_code')) {
      context.handle(
        _studentCodeMeta,
        studentCode.isAcceptableOrUnknown(
          data['student_code']!,
          _studentCodeMeta,
        ),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('scanned_at')) {
      context.handle(
        _scannedAtMeta,
        scannedAt.isAcceptableOrUnknown(data['scanned_at']!, _scannedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_scannedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Submission map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Submission(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      )!,
      studentCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_code'],
      ),
      rawMarks: $SubmissionsTable.$converterrawMarks.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}raw_marks'],
        )!,
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      ),
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      ),
      status: $SubmissionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      scannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scanned_at'],
      )!,
    );
  }

  @override
  $SubmissionsTable createAlias(String alias) {
    return $SubmissionsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<List<double>>, String> $converterrawMarks =
      const DoubleMatrixConverter();
  static JsonTypeConverter2<SubmissionStatus, String, String> $converterstatus =
      const EnumNameConverter<SubmissionStatus>(SubmissionStatus.values);
}

class SubmissionsCompanion extends UpdateCompanion<Submission> {
  final Value<String> id;
  final Value<String> variantId;
  final Value<String?> studentCode;
  final Value<List<List<double>>> rawMarks;
  final Value<double?> score;
  final Value<int?> correctCount;
  final Value<SubmissionStatus> status;
  final Value<String?> imagePath;
  final Value<DateTime> scannedAt;
  final Value<int> rowid;
  const SubmissionsCompanion({
    this.id = const Value.absent(),
    this.variantId = const Value.absent(),
    this.studentCode = const Value.absent(),
    this.rawMarks = const Value.absent(),
    this.score = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.status = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.scannedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubmissionsCompanion.insert({
    required String id,
    required String variantId,
    this.studentCode = const Value.absent(),
    required List<List<double>> rawMarks,
    this.score = const Value.absent(),
    this.correctCount = const Value.absent(),
    required SubmissionStatus status,
    this.imagePath = const Value.absent(),
    required DateTime scannedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       variantId = Value(variantId),
       rawMarks = Value(rawMarks),
       status = Value(status),
       scannedAt = Value(scannedAt);
  static Insertable<Submission> custom({
    Expression<String>? id,
    Expression<String>? variantId,
    Expression<String>? studentCode,
    Expression<String>? rawMarks,
    Expression<double>? score,
    Expression<int>? correctCount,
    Expression<String>? status,
    Expression<String>? imagePath,
    Expression<DateTime>? scannedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (variantId != null) 'variant_id': variantId,
      if (studentCode != null) 'student_code': studentCode,
      if (rawMarks != null) 'raw_marks': rawMarks,
      if (score != null) 'score': score,
      if (correctCount != null) 'correct_count': correctCount,
      if (status != null) 'status': status,
      if (imagePath != null) 'image_path': imagePath,
      if (scannedAt != null) 'scanned_at': scannedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubmissionsCompanion copyWith({
    Value<String>? id,
    Value<String>? variantId,
    Value<String?>? studentCode,
    Value<List<List<double>>>? rawMarks,
    Value<double?>? score,
    Value<int?>? correctCount,
    Value<SubmissionStatus>? status,
    Value<String?>? imagePath,
    Value<DateTime>? scannedAt,
    Value<int>? rowid,
  }) {
    return SubmissionsCompanion(
      id: id ?? this.id,
      variantId: variantId ?? this.variantId,
      studentCode: studentCode ?? this.studentCode,
      rawMarks: rawMarks ?? this.rawMarks,
      score: score ?? this.score,
      correctCount: correctCount ?? this.correctCount,
      status: status ?? this.status,
      imagePath: imagePath ?? this.imagePath,
      scannedAt: scannedAt ?? this.scannedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (studentCode.present) {
      map['student_code'] = Variable<String>(studentCode.value);
    }
    if (rawMarks.present) {
      map['raw_marks'] = Variable<String>(
        $SubmissionsTable.$converterrawMarks.toSql(rawMarks.value),
      );
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $SubmissionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (scannedAt.present) {
      map['scanned_at'] = Variable<DateTime>(scannedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubmissionsCompanion(')
          ..write('id: $id, ')
          ..write('variantId: $variantId, ')
          ..write('studentCode: $studentCode, ')
          ..write('rawMarks: $rawMarks, ')
          ..write('score: $score, ')
          ..write('correctCount: $correctCount, ')
          ..write('status: $status, ')
          ..write('imagePath: $imagePath, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ExamSetsTable examSets = $ExamSetsTable(this);
  late final $QuestionsTable questions = $QuestionsTable(this);
  late final $AnswerOptionsTable answerOptions = $AnswerOptionsTable(this);
  late final $VariantsTable variants = $VariantsTable(this);
  late final $SubmissionsTable submissions = $SubmissionsTable(this);
  late final Index examSetCreatedAt = Index(
    'exam_set_created_at',
    'CREATE INDEX exam_set_created_at ON exam_set (created_at)',
  );
  late final Index questionExamSet = Index(
    'question_exam_set',
    'CREATE INDEX question_exam_set ON question (exam_set_id, position)',
  );
  late final Index submissionVariant = Index(
    'submission_variant',
    'CREATE INDEX submission_variant ON submission (variant_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    examSets,
    questions,
    answerOptions,
    variants,
    submissions,
    examSetCreatedAt,
    questionExamSet,
    submissionVariant,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exam_set',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('question', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'question',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('option', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exam_set',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('variant', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'variant',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('submission', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ExamSetsTableCreateCompanionBuilder = ExamSetsCompanion Function({
  required String id,
  required String shortId,
  required String title,
  Value<String?> subject,
  Value<int?> grade,
  Value<int?> durationMin,
  Value<double> maxScore,
  Value<double> roundingStep,
  required ExamSetStatus status,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$ExamSetsTableUpdateCompanionBuilder = ExamSetsCompanion Function({
  Value<String> id,
  Value<String> shortId,
  Value<String> title,
  Value<String?> subject,
  Value<int?> grade,
  Value<int?> durationMin,
  Value<double> maxScore,
  Value<double> roundingStep,
  Value<ExamSetStatus> status,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$ExamSetsTableReferences
    extends BaseReferences<_$AppDatabase, $ExamSetsTable, ExamSet> {
  $$ExamSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$QuestionsTable, List<Question>>
  _questionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.questions,
    aliasName: 'exam_set__id__question__exam_set_id',
  );

  $$QuestionsTableProcessedTableManager get questionsRefs {
    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.examSetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_questionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VariantsTable, List<Variant>> _variantsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.variants,
    aliasName: 'exam_set__id__variant__exam_set_id',
  );

  $$VariantsTableProcessedTableManager get variantsRefs {
    final manager = $$VariantsTableTableManager(
      $_db,
      $_db.variants,
    ).filter((f) => f.examSetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_variantsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExamSetsTableFilterComposer
    extends Composer<_$AppDatabase, $ExamSetsTable> {
  $$ExamSetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortId => $composableBuilder(
    column: $table.shortId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxScore => $composableBuilder(
    column: $table.maxScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get roundingStep => $composableBuilder(
    column: $table.roundingStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExamSetStatus, ExamSetStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> questionsRefs(
    Expression<bool> Function($$QuestionsTableFilterComposer f) f,
  ) {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> variantsRefs(
    Expression<bool> Function($$VariantsTableFilterComposer f) f,
  ) {
    final $$VariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.variants,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantsTableFilterComposer(
            $db: $db,
            $table: $db.variants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamSetsTable> {
  $$ExamSetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortId => $composableBuilder(
    column: $table.shortId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxScore => $composableBuilder(
    column: $table.maxScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get roundingStep => $composableBuilder(
    column: $table.roundingStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamSetsTable> {
  $$ExamSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shortId =>
      $composableBuilder(column: $table.shortId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<int> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxScore =>
      $composableBuilder(column: $table.maxScore, builder: (column) => column);

  GeneratedColumn<double> get roundingStep => $composableBuilder(
    column: $table.roundingStep,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ExamSetStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> questionsRefs<T extends Object>(
    Expression<T> Function($$QuestionsTableAnnotationComposer a) f,
  ) {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> variantsRefs<T extends Object>(
    Expression<T> Function($$VariantsTableAnnotationComposer a) f,
  ) {
    final $$VariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.variants,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.variants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamSetsTable,
          ExamSet,
          $$ExamSetsTableFilterComposer,
          $$ExamSetsTableOrderingComposer,
          $$ExamSetsTableAnnotationComposer,
          $$ExamSetsTableCreateCompanionBuilder,
          $$ExamSetsTableUpdateCompanionBuilder,
          (ExamSet, $$ExamSetsTableReferences),
          ExamSet,
          PrefetchHooks Function({bool questionsRefs, bool variantsRefs})
        > {
  $$ExamSetsTableTableManager(_$AppDatabase db, $ExamSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shortId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> subject = const Value.absent(),
                Value<int?> grade = const Value.absent(),
                Value<int?> durationMin = const Value.absent(),
                Value<double> maxScore = const Value.absent(),
                Value<double> roundingStep = const Value.absent(),
                Value<ExamSetStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamSetsCompanion(
                id: id,
                shortId: shortId,
                title: title,
                subject: subject,
                grade: grade,
                durationMin: durationMin,
                maxScore: maxScore,
                roundingStep: roundingStep,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String shortId,
                required String title,
                Value<String?> subject = const Value.absent(),
                Value<int?> grade = const Value.absent(),
                Value<int?> durationMin = const Value.absent(),
                Value<double> maxScore = const Value.absent(),
                Value<double> roundingStep = const Value.absent(),
                required ExamSetStatus status,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ExamSetsCompanion.insert(
                id: id,
                shortId: shortId,
                title: title,
                subject: subject,
                grade: grade,
                durationMin: durationMin,
                maxScore: maxScore,
                roundingStep: roundingStep,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamSetsTable, ExamSet>(table),
                  $$ExamSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({questionsRefs = false, variantsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (questionsRefs) db.questions,
                    if (variantsRefs) db.variants,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (questionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExamSet,
                          $ExamSetsTable,
                          Question,
                          $QuestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamSetsTableReferences
                              ._questionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamSetsTableReferences(
                                db,
                                table,
                                p0,
                              ).questionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_set_id',
                          typedResults: items,
                        ),
                      if (variantsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExamSet,
                          $ExamSetsTable,
                          Variant,
                          $VariantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamSetsTableReferences
                              ._variantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamSetsTableReferences(
                                db,
                                table,
                                p0,
                              ).variantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_set_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExamSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamSetsTable,
      ExamSet,
      $$ExamSetsTableFilterComposer,
      $$ExamSetsTableOrderingComposer,
      $$ExamSetsTableAnnotationComposer,
      $$ExamSetsTableCreateCompanionBuilder,
      $$ExamSetsTableUpdateCompanionBuilder,
      (ExamSet, $$ExamSetsTableReferences),
      ExamSet,
      PrefetchHooks Function({bool questionsRefs, bool variantsRefs})
    >;
typedef $$QuestionsTableCreateCompanionBuilder = QuestionsCompanion Function({
  required String id,
  required String examSetId,
  required int position,
  required QuestionType type,
  required String content,
  Value<String?> imagePath,
  Value<bool> lockOptionOrder,
  Value<String?> groupId,
  Value<int> rowid,
});
typedef $$QuestionsTableUpdateCompanionBuilder = QuestionsCompanion Function({
  Value<String> id,
  Value<String> examSetId,
  Value<int> position,
  Value<QuestionType> type,
  Value<String> content,
  Value<String?> imagePath,
  Value<bool> lockOptionOrder,
  Value<String?> groupId,
  Value<int> rowid,
});

final class $$QuestionsTableReferences
    extends BaseReferences<_$AppDatabase, $QuestionsTable, Question> {
  $$QuestionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamSetsTable _examSetIdTable(_$AppDatabase db) =>
      db.examSets.createAlias('question__exam_set_id__exam_set__id');

  $$ExamSetsTableProcessedTableManager get examSetId {
    final $_column = $_itemColumn<String>('exam_set_id')!;

    final manager = $$ExamSetsTableTableManager(
      $_db,
      $_db.examSets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examSetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AnswerOptionsTable, List<AnswerOption>>
  _answerOptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.answerOptions,
    aliasName: 'question__id__option__question_id',
  );

  $$AnswerOptionsTableProcessedTableManager get answerOptionsRefs {
    final manager = $$AnswerOptionsTableTableManager(
      $_db,
      $_db.answerOptions,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_answerOptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<QuestionType, QuestionType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lockOptionOrder => $composableBuilder(
    column: $table.lockOptionOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamSetsTableFilterComposer get examSetId {
    final $$ExamSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examSetId,
      referencedTable: $db.examSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetsTableFilterComposer(
            $db: $db,
            $table: $db.examSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> answerOptionsRefs(
    Expression<bool> Function($$AnswerOptionsTableFilterComposer f) f,
  ) {
    final $$AnswerOptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answerOptions,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswerOptionsTableFilterComposer(
            $db: $db,
            $table: $db.answerOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lockOptionOrder => $composableBuilder(
    column: $table.lockOptionOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamSetsTableOrderingComposer get examSetId {
    final $$ExamSetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examSetId,
      referencedTable: $db.examSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetsTableOrderingComposer(
            $db: $db,
            $table: $db.examSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumnWithTypeConverter<QuestionType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get lockOptionOrder => $composableBuilder(
    column: $table.lockOptionOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  $$ExamSetsTableAnnotationComposer get examSetId {
    final $$ExamSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examSetId,
      referencedTable: $db.examSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.examSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> answerOptionsRefs<T extends Object>(
    Expression<T> Function($$AnswerOptionsTableAnnotationComposer a) f,
  ) {
    final $$AnswerOptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answerOptions,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswerOptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.answerOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionsTable,
          Question,
          $$QuestionsTableFilterComposer,
          $$QuestionsTableOrderingComposer,
          $$QuestionsTableAnnotationComposer,
          $$QuestionsTableCreateCompanionBuilder,
          $$QuestionsTableUpdateCompanionBuilder,
          (Question, $$QuestionsTableReferences),
          Question,
          PrefetchHooks Function({bool examSetId, bool answerOptionsRefs})
        > {
  $$QuestionsTableTableManager(_$AppDatabase db, $QuestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> examSetId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<QuestionType> type = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> lockOptionOrder = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionsCompanion(
                id: id,
                examSetId: examSetId,
                position: position,
                type: type,
                content: content,
                imagePath: imagePath,
                lockOptionOrder: lockOptionOrder,
                groupId: groupId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String examSetId,
                required int position,
                required QuestionType type,
                required String content,
                Value<String?> imagePath = const Value.absent(),
                Value<bool> lockOptionOrder = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionsCompanion.insert(
                id: id,
                examSetId: examSetId,
                position: position,
                type: type,
                content: content,
                imagePath: imagePath,
                lockOptionOrder: lockOptionOrder,
                groupId: groupId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionsTable, Question>(table),
                  $$QuestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({examSetId = false, answerOptionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (answerOptionsRefs) db.answerOptions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (examSetId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.examSetId,
                            referencedTable: $$QuestionsTableReferences
                                ._examSetIdTable(db),
                            referencedColumn: $$QuestionsTableReferences
                                ._examSetIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (answerOptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Question,
                          $QuestionsTable,
                          AnswerOption,
                          $AnswerOptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsTableReferences
                              ._answerOptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).answerOptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$QuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionsTable,
      Question,
      $$QuestionsTableFilterComposer,
      $$QuestionsTableOrderingComposer,
      $$QuestionsTableAnnotationComposer,
      $$QuestionsTableCreateCompanionBuilder,
      $$QuestionsTableUpdateCompanionBuilder,
      (Question, $$QuestionsTableReferences),
      Question,
      PrefetchHooks Function({bool examSetId, bool answerOptionsRefs})
    >;
typedef $$AnswerOptionsTableCreateCompanionBuilder =
    AnswerOptionsCompanion Function({
      required String id,
      required String questionId,
      required int originalIndex,
      required String content,
      Value<String?> imagePath,
      Value<bool> isCorrect,
      Value<int> rowid,
    });
typedef $$AnswerOptionsTableUpdateCompanionBuilder =
    AnswerOptionsCompanion Function({
      Value<String> id,
      Value<String> questionId,
      Value<int> originalIndex,
      Value<String> content,
      Value<String?> imagePath,
      Value<bool> isCorrect,
      Value<int> rowid,
    });

final class $$AnswerOptionsTableReferences
    extends BaseReferences<_$AppDatabase, $AnswerOptionsTable, AnswerOption> {
  $$AnswerOptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QuestionsTable _questionIdTable(_$AppDatabase db) =>
      db.questions.createAlias('option__question_id__question__id');

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<String>('question_id')!;

    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnswerOptionsTableFilterComposer
    extends Composer<_$AppDatabase, $AnswerOptionsTable> {
  $$AnswerOptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalIndex => $composableBuilder(
    column: $table.originalIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnswerOptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnswerOptionsTable> {
  $$AnswerOptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalIndex => $composableBuilder(
    column: $table.originalIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnswerOptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnswerOptionsTable> {
  $$AnswerOptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get originalIndex => $composableBuilder(
    column: $table.originalIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnswerOptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnswerOptionsTable,
          AnswerOption,
          $$AnswerOptionsTableFilterComposer,
          $$AnswerOptionsTableOrderingComposer,
          $$AnswerOptionsTableAnnotationComposer,
          $$AnswerOptionsTableCreateCompanionBuilder,
          $$AnswerOptionsTableUpdateCompanionBuilder,
          (AnswerOption, $$AnswerOptionsTableReferences),
          AnswerOption,
          PrefetchHooks Function({bool questionId})
        > {
  $$AnswerOptionsTableTableManager(_$AppDatabase db, $AnswerOptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnswerOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnswerOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnswerOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<int> originalIndex = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnswerOptionsCompanion(
                id: id,
                questionId: questionId,
                originalIndex: originalIndex,
                content: content,
                imagePath: imagePath,
                isCorrect: isCorrect,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String questionId,
                required int originalIndex,
                required String content,
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnswerOptionsCompanion.insert(
                id: id,
                questionId: questionId,
                originalIndex: originalIndex,
                content: content,
                imagePath: imagePath,
                isCorrect: isCorrect,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnswerOptionsTable, AnswerOption>(table),
                  $$AnswerOptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (questionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questionId,
                        referencedTable: $$AnswerOptionsTableReferences
                            ._questionIdTable(db),
                        referencedColumn: $$AnswerOptionsTableReferences
                            ._questionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnswerOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnswerOptionsTable,
      AnswerOption,
      $$AnswerOptionsTableFilterComposer,
      $$AnswerOptionsTableOrderingComposer,
      $$AnswerOptionsTableAnnotationComposer,
      $$AnswerOptionsTableCreateCompanionBuilder,
      $$AnswerOptionsTableUpdateCompanionBuilder,
      (AnswerOption, $$AnswerOptionsTableReferences),
      AnswerOption,
      PrefetchHooks Function({bool questionId})
    >;
typedef $$VariantsTableCreateCompanionBuilder = VariantsCompanion Function({
  required String id,
  required String examSetId,
  required int code,
  required int seed,
  required List<int> questionOrder,
  required List<List<int>> optionOrders,
  required List<int> answerKey,
  required String contentHash,
  Value<int> rowid,
});
typedef $$VariantsTableUpdateCompanionBuilder = VariantsCompanion Function({
  Value<String> id,
  Value<String> examSetId,
  Value<int> code,
  Value<int> seed,
  Value<List<int>> questionOrder,
  Value<List<List<int>>> optionOrders,
  Value<List<int>> answerKey,
  Value<String> contentHash,
  Value<int> rowid,
});

final class $$VariantsTableReferences
    extends BaseReferences<_$AppDatabase, $VariantsTable, Variant> {
  $$VariantsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamSetsTable _examSetIdTable(_$AppDatabase db) =>
      db.examSets.createAlias('variant__exam_set_id__exam_set__id');

  $$ExamSetsTableProcessedTableManager get examSetId {
    final $_column = $_itemColumn<String>('exam_set_id')!;

    final manager = $$ExamSetsTableTableManager(
      $_db,
      $_db.examSets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examSetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SubmissionsTable, List<Submission>>
  _submissionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.submissions,
    aliasName: 'variant__id__submission__variant_id',
  );

  $$SubmissionsTableProcessedTableManager get submissionsRefs {
    final manager = $$SubmissionsTableTableManager(
      $_db,
      $_db.submissions,
    ).filter((f) => f.variantId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_submissionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VariantsTableFilterComposer
    extends Composer<_$AppDatabase, $VariantsTable> {
  $$VariantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get questionOrder => $composableBuilder(
    column: $table.questionOrder,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<List<int>>, List<List<int>>, String>
  get optionOrders => $composableBuilder(
    column: $table.optionOrders,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String> get answerKey =>
      $composableBuilder(
        column: $table.answerKey,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamSetsTableFilterComposer get examSetId {
    final $$ExamSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examSetId,
      referencedTable: $db.examSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetsTableFilterComposer(
            $db: $db,
            $table: $db.examSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> submissionsRefs(
    Expression<bool> Function($$SubmissionsTableFilterComposer f) f,
  ) {
    final $$SubmissionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.submissions,
      getReferencedColumn: (t) => t.variantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubmissionsTableFilterComposer(
            $db: $db,
            $table: $db.submissions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VariantsTableOrderingComposer
    extends Composer<_$AppDatabase, $VariantsTable> {
  $$VariantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionOrder => $composableBuilder(
    column: $table.questionOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionOrders => $composableBuilder(
    column: $table.optionOrders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerKey => $composableBuilder(
    column: $table.answerKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamSetsTableOrderingComposer get examSetId {
    final $$ExamSetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examSetId,
      referencedTable: $db.examSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetsTableOrderingComposer(
            $db: $db,
            $table: $db.examSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VariantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VariantsTable> {
  $$VariantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get questionOrder =>
      $composableBuilder(
        column: $table.questionOrder,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<List<int>>, String> get optionOrders =>
      $composableBuilder(
        column: $table.optionOrders,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<int>, String> get answerKey =>
      $composableBuilder(column: $table.answerKey, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  $$ExamSetsTableAnnotationComposer get examSetId {
    final $$ExamSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examSetId,
      referencedTable: $db.examSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.examSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> submissionsRefs<T extends Object>(
    Expression<T> Function($$SubmissionsTableAnnotationComposer a) f,
  ) {
    final $$SubmissionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.submissions,
      getReferencedColumn: (t) => t.variantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubmissionsTableAnnotationComposer(
            $db: $db,
            $table: $db.submissions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VariantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VariantsTable,
          Variant,
          $$VariantsTableFilterComposer,
          $$VariantsTableOrderingComposer,
          $$VariantsTableAnnotationComposer,
          $$VariantsTableCreateCompanionBuilder,
          $$VariantsTableUpdateCompanionBuilder,
          (Variant, $$VariantsTableReferences),
          Variant,
          PrefetchHooks Function({bool examSetId, bool submissionsRefs})
        > {
  $$VariantsTableTableManager(_$AppDatabase db, $VariantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VariantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VariantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VariantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> examSetId = const Value.absent(),
                Value<int> code = const Value.absent(),
                Value<int> seed = const Value.absent(),
                Value<List<int>> questionOrder = const Value.absent(),
                Value<List<List<int>>> optionOrders = const Value.absent(),
                Value<List<int>> answerKey = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VariantsCompanion(
                id: id,
                examSetId: examSetId,
                code: code,
                seed: seed,
                questionOrder: questionOrder,
                optionOrders: optionOrders,
                answerKey: answerKey,
                contentHash: contentHash,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String examSetId,
                required int code,
                required int seed,
                required List<int> questionOrder,
                required List<List<int>> optionOrders,
                required List<int> answerKey,
                required String contentHash,
                Value<int> rowid = const Value.absent(),
              }) => VariantsCompanion.insert(
                id: id,
                examSetId: examSetId,
                code: code,
                seed: seed,
                questionOrder: questionOrder,
                optionOrders: optionOrders,
                answerKey: answerKey,
                contentHash: contentHash,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VariantsTable, Variant>(table),
                  $$VariantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({examSetId = false, submissionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (submissionsRefs) db.submissions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (examSetId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.examSetId,
                            referencedTable: $$VariantsTableReferences
                                ._examSetIdTable(db),
                            referencedColumn: $$VariantsTableReferences
                                ._examSetIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (submissionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Variant,
                          $VariantsTable,
                          Submission,
                          $SubmissionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VariantsTableReferences
                              ._submissionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VariantsTableReferences(
                                db,
                                table,
                                p0,
                              ).submissionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'variant_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VariantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VariantsTable,
      Variant,
      $$VariantsTableFilterComposer,
      $$VariantsTableOrderingComposer,
      $$VariantsTableAnnotationComposer,
      $$VariantsTableCreateCompanionBuilder,
      $$VariantsTableUpdateCompanionBuilder,
      (Variant, $$VariantsTableReferences),
      Variant,
      PrefetchHooks Function({bool examSetId, bool submissionsRefs})
    >;
typedef $$SubmissionsTableCreateCompanionBuilder =
    SubmissionsCompanion Function({
      required String id,
      required String variantId,
      Value<String?> studentCode,
      required List<List<double>> rawMarks,
      Value<double?> score,
      Value<int?> correctCount,
      required SubmissionStatus status,
      Value<String?> imagePath,
      required DateTime scannedAt,
      Value<int> rowid,
    });
typedef $$SubmissionsTableUpdateCompanionBuilder =
    SubmissionsCompanion Function({
      Value<String> id,
      Value<String> variantId,
      Value<String?> studentCode,
      Value<List<List<double>>> rawMarks,
      Value<double?> score,
      Value<int?> correctCount,
      Value<SubmissionStatus> status,
      Value<String?> imagePath,
      Value<DateTime> scannedAt,
      Value<int> rowid,
    });

final class $$SubmissionsTableReferences
    extends BaseReferences<_$AppDatabase, $SubmissionsTable, Submission> {
  $$SubmissionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VariantsTable _variantIdTable(_$AppDatabase db) =>
      db.variants.createAlias('submission__variant_id__variant__id');

  $$VariantsTableProcessedTableManager get variantId {
    final $_column = $_itemColumn<String>('variant_id')!;

    final manager = $$VariantsTableTableManager(
      $_db,
      $_db.variants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_variantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SubmissionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubmissionsTable> {
  $$SubmissionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentCode => $composableBuilder(
    column: $table.studentCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<List<double>>, List<List<double>>, String>
  get rawMarks => $composableBuilder(
    column: $table.rawMarks,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SubmissionStatus, SubmissionStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VariantsTableFilterComposer get variantId {
    final $$VariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.variants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantsTableFilterComposer(
            $db: $db,
            $table: $db.variants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubmissionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubmissionsTable> {
  $$SubmissionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentCode => $composableBuilder(
    column: $table.studentCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawMarks => $composableBuilder(
    column: $table.rawMarks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VariantsTableOrderingComposer get variantId {
    final $$VariantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.variants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantsTableOrderingComposer(
            $db: $db,
            $table: $db.variants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubmissionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubmissionsTable> {
  $$SubmissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get studentCode => $composableBuilder(
    column: $table.studentCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<List<double>>, String> get rawMarks =>
      $composableBuilder(column: $table.rawMarks, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SubmissionStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<DateTime> get scannedAt =>
      $composableBuilder(column: $table.scannedAt, builder: (column) => column);

  $$VariantsTableAnnotationComposer get variantId {
    final $$VariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.variants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.variants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubmissionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubmissionsTable,
          Submission,
          $$SubmissionsTableFilterComposer,
          $$SubmissionsTableOrderingComposer,
          $$SubmissionsTableAnnotationComposer,
          $$SubmissionsTableCreateCompanionBuilder,
          $$SubmissionsTableUpdateCompanionBuilder,
          (Submission, $$SubmissionsTableReferences),
          Submission,
          PrefetchHooks Function({bool variantId})
        > {
  $$SubmissionsTableTableManager(_$AppDatabase db, $SubmissionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubmissionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubmissionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubmissionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> variantId = const Value.absent(),
                Value<String?> studentCode = const Value.absent(),
                Value<List<List<double>>> rawMarks = const Value.absent(),
                Value<double?> score = const Value.absent(),
                Value<int?> correctCount = const Value.absent(),
                Value<SubmissionStatus> status = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<DateTime> scannedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubmissionsCompanion(
                id: id,
                variantId: variantId,
                studentCode: studentCode,
                rawMarks: rawMarks,
                score: score,
                correctCount: correctCount,
                status: status,
                imagePath: imagePath,
                scannedAt: scannedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String variantId,
                Value<String?> studentCode = const Value.absent(),
                required List<List<double>> rawMarks,
                Value<double?> score = const Value.absent(),
                Value<int?> correctCount = const Value.absent(),
                required SubmissionStatus status,
                Value<String?> imagePath = const Value.absent(),
                required DateTime scannedAt,
                Value<int> rowid = const Value.absent(),
              }) => SubmissionsCompanion.insert(
                id: id,
                variantId: variantId,
                studentCode: studentCode,
                rawMarks: rawMarks,
                score: score,
                correctCount: correctCount,
                status: status,
                imagePath: imagePath,
                scannedAt: scannedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubmissionsTable, Submission>(table),
                  $$SubmissionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({variantId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (variantId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.variantId,
                        referencedTable: $$SubmissionsTableReferences
                            ._variantIdTable(db),
                        referencedColumn: $$SubmissionsTableReferences
                            ._variantIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SubmissionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubmissionsTable,
      Submission,
      $$SubmissionsTableFilterComposer,
      $$SubmissionsTableOrderingComposer,
      $$SubmissionsTableAnnotationComposer,
      $$SubmissionsTableCreateCompanionBuilder,
      $$SubmissionsTableUpdateCompanionBuilder,
      (Submission, $$SubmissionsTableReferences),
      Submission,
      PrefetchHooks Function({bool variantId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ExamSetsTableTableManager get examSets =>
      $$ExamSetsTableTableManager(_db, _db.examSets);
  $$QuestionsTableTableManager get questions =>
      $$QuestionsTableTableManager(_db, _db.questions);
  $$AnswerOptionsTableTableManager get answerOptions =>
      $$AnswerOptionsTableTableManager(_db, _db.answerOptions);
  $$VariantsTableTableManager get variants =>
      $$VariantsTableTableManager(_db, _db.variants);
  $$SubmissionsTableTableManager get submissions =>
      $$SubmissionsTableTableManager(_db, _db.submissions);
}
