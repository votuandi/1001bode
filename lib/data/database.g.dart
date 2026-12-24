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
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examPeriodMeta = const VerificationMeta(
    'examPeriod',
  );
  @override
  late final GeneratedColumn<String> examPeriod = GeneratedColumn<String>(
    'exam_period',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSampleMeta = const VerificationMeta(
    'isSample',
  );
  @override
  late final GeneratedColumn<bool> isSample = GeneratedColumn<bool>(
    'is_sample',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_sample" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _variantCountMeta = const VerificationMeta(
    'variantCount',
  );
  @override
  late final GeneratedColumn<int> variantCount = GeneratedColumn<int>(
    'variant_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pdfFontSizeMeta = const VerificationMeta(
    'pdfFontSize',
  );
  @override
  late final GeneratedColumn<double> pdfFontSize = GeneratedColumn<double>(
    'pdf_font_size',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExamSetKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ExamSetKind.mcq4.name),
      ).withConverter<ExamSetKind>($ExamSetsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<PartPoints?, String> partPoints =
      GeneratedColumn<String>(
        'part_points',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PartPoints?>($ExamSetsTable.$converterpartPointsn);
  @override
  late final GeneratedColumnWithTypeConverter<SheetPartCounts?, String>
  partCounts = GeneratedColumn<String>(
    'part_counts',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<SheetPartCounts?>($ExamSetsTable.$converterpartCountsn);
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
    questionCount,
    updatedAt,
    examPeriod,
    publishedAt,
    isSample,
    variantCount,
    pdfFontSize,
    kind,
    partPoints,
    partCounts,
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
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('exam_period')) {
      context.handle(
        _examPeriodMeta,
        examPeriod.isAcceptableOrUnknown(data['exam_period']!, _examPeriodMeta),
      );
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    }
    if (data.containsKey('is_sample')) {
      context.handle(
        _isSampleMeta,
        isSample.isAcceptableOrUnknown(data['is_sample']!, _isSampleMeta),
      );
    }
    if (data.containsKey('variant_count')) {
      context.handle(
        _variantCountMeta,
        variantCount.isAcceptableOrUnknown(
          data['variant_count']!,
          _variantCountMeta,
        ),
      );
    }
    if (data.containsKey('pdf_font_size')) {
      context.handle(
        _pdfFontSizeMeta,
        pdfFontSize.isAcceptableOrUnknown(
          data['pdf_font_size']!,
          _pdfFontSizeMeta,
        ),
      );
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
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      examPeriod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_period'],
      ),
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      ),
      isSample: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_sample'],
      )!,
      variantCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}variant_count'],
      ),
      pdfFontSize: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pdf_font_size'],
      ),
      kind: $ExamSetsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      partPoints: $ExamSetsTable.$converterpartPointsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}part_points'],
        ),
      ),
      partCounts: $ExamSetsTable.$converterpartCountsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}part_counts'],
        ),
      ),
    );
  }

  @override
  $ExamSetsTable createAlias(String alias) {
    return $ExamSetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExamSetStatus, String, String> $converterstatus =
      const EnumNameConverter<ExamSetStatus>(ExamSetStatus.values);
  static JsonTypeConverter2<ExamSetKind, String, String> $converterkind =
      const EnumNameConverter<ExamSetKind>(ExamSetKind.values);
  static TypeConverter<PartPoints, String> $converterpartPoints =
      const PartPointsConverter();
  static TypeConverter<PartPoints?, String?> $converterpartPointsn =
      NullAwareTypeConverter.wrap($converterpartPoints);
  static TypeConverter<SheetPartCounts, String> $converterpartCounts =
      const PartCountsConverter();
  static TypeConverter<SheetPartCounts?, String?> $converterpartCountsn =
      NullAwareTypeConverter.wrap($converterpartCounts);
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
  final Value<int?> questionCount;
  final Value<DateTime> updatedAt;
  final Value<String?> examPeriod;
  final Value<DateTime?> publishedAt;
  final Value<bool> isSample;
  final Value<int?> variantCount;
  final Value<double?> pdfFontSize;
  final Value<ExamSetKind> kind;
  final Value<PartPoints?> partPoints;
  final Value<SheetPartCounts?> partCounts;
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
    this.questionCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.examPeriod = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.isSample = const Value.absent(),
    this.variantCount = const Value.absent(),
    this.pdfFontSize = const Value.absent(),
    this.kind = const Value.absent(),
    this.partPoints = const Value.absent(),
    this.partCounts = const Value.absent(),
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
    this.questionCount = const Value.absent(),
    required DateTime updatedAt,
    this.examPeriod = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.isSample = const Value.absent(),
    this.variantCount = const Value.absent(),
    this.pdfFontSize = const Value.absent(),
    this.kind = const Value.absent(),
    this.partPoints = const Value.absent(),
    this.partCounts = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shortId = Value(shortId),
       title = Value(title),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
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
    Expression<int>? questionCount,
    Expression<DateTime>? updatedAt,
    Expression<String>? examPeriod,
    Expression<DateTime>? publishedAt,
    Expression<bool>? isSample,
    Expression<int>? variantCount,
    Expression<double>? pdfFontSize,
    Expression<String>? kind,
    Expression<String>? partPoints,
    Expression<String>? partCounts,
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
      if (questionCount != null) 'question_count': questionCount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (examPeriod != null) 'exam_period': examPeriod,
      if (publishedAt != null) 'published_at': publishedAt,
      if (isSample != null) 'is_sample': isSample,
      if (variantCount != null) 'variant_count': variantCount,
      if (pdfFontSize != null) 'pdf_font_size': pdfFontSize,
      if (kind != null) 'kind': kind,
      if (partPoints != null) 'part_points': partPoints,
      if (partCounts != null) 'part_counts': partCounts,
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
    Value<int?>? questionCount,
    Value<DateTime>? updatedAt,
    Value<String?>? examPeriod,
    Value<DateTime?>? publishedAt,
    Value<bool>? isSample,
    Value<int?>? variantCount,
    Value<double?>? pdfFontSize,
    Value<ExamSetKind>? kind,
    Value<PartPoints?>? partPoints,
    Value<SheetPartCounts?>? partCounts,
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
      questionCount: questionCount ?? this.questionCount,
      updatedAt: updatedAt ?? this.updatedAt,
      examPeriod: examPeriod ?? this.examPeriod,
      publishedAt: publishedAt ?? this.publishedAt,
      isSample: isSample ?? this.isSample,
      variantCount: variantCount ?? this.variantCount,
      pdfFontSize: pdfFontSize ?? this.pdfFontSize,
      kind: kind ?? this.kind,
      partPoints: partPoints ?? this.partPoints,
      partCounts: partCounts ?? this.partCounts,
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
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (examPeriod.present) {
      map['exam_period'] = Variable<String>(examPeriod.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (isSample.present) {
      map['is_sample'] = Variable<bool>(isSample.value);
    }
    if (variantCount.present) {
      map['variant_count'] = Variable<int>(variantCount.value);
    }
    if (pdfFontSize.present) {
      map['pdf_font_size'] = Variable<double>(pdfFontSize.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ExamSetsTable.$converterkind.toSql(kind.value),
      );
    }
    if (partPoints.present) {
      map['part_points'] = Variable<String>(
        $ExamSetsTable.$converterpartPointsn.toSql(partPoints.value),
      );
    }
    if (partCounts.present) {
      map['part_counts'] = Variable<String>(
        $ExamSetsTable.$converterpartCountsn.toSql(partCounts.value),
      );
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
          ..write('questionCount: $questionCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('examPeriod: $examPeriod, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('isSample: $isSample, ')
          ..write('variantCount: $variantCount, ')
          ..write('pdfFontSize: $pdfFontSize, ')
          ..write('kind: $kind, ')
          ..write('partPoints: $partPoints, ')
          ..write('partCounts: $partCounts, ')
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
  static const VerificationMeta _passageMeta = const VerificationMeta(
    'passage',
  );
  @override
  late final GeneratedColumn<String> passage = GeneratedColumn<String>(
    'passage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shuffleWithinGroupMeta =
      const VerificationMeta('shuffleWithinGroup');
  @override
  late final GeneratedColumn<bool> shuffleWithinGroup = GeneratedColumn<bool>(
    'shuffle_within_group',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("shuffle_within_group" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceBankIdMeta = const VerificationMeta(
    'sourceBankId',
  );
  @override
  late final GeneratedColumn<String> sourceBankId = GeneratedColumn<String>(
    'source_bank_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keepPositionMeta = const VerificationMeta(
    'keepPosition',
  );
  @override
  late final GeneratedColumn<bool> keepPosition = GeneratedColumn<bool>(
    'keep_position',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("keep_position" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _optionLockHintDoneMeta =
      const VerificationMeta('optionLockHintDone');
  @override
  late final GeneratedColumn<bool> optionLockHintDone = GeneratedColumn<bool>(
    'option_lock_hint_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("option_lock_hint_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scoreAllMeta = const VerificationMeta(
    'scoreAll',
  );
  @override
  late final GeneratedColumn<bool> scoreAll = GeneratedColumn<bool>(
    'score_all',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("score_all" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  shortAnswers = GeneratedColumn<String>(
    'short_answers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($QuestionsTable.$convertershortAnswers);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  unfinishedAnswers = GeneratedColumn<String>(
    'unfinished_answers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($QuestionsTable.$converterunfinishedAnswers);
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
    passage,
    shuffleWithinGroup,
    sourceBankId,
    keepPosition,
    optionLockHintDone,
    scoreAll,
    shortAnswers,
    unfinishedAnswers,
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
    if (data.containsKey('passage')) {
      context.handle(
        _passageMeta,
        passage.isAcceptableOrUnknown(data['passage']!, _passageMeta),
      );
    }
    if (data.containsKey('shuffle_within_group')) {
      context.handle(
        _shuffleWithinGroupMeta,
        shuffleWithinGroup.isAcceptableOrUnknown(
          data['shuffle_within_group']!,
          _shuffleWithinGroupMeta,
        ),
      );
    }
    if (data.containsKey('source_bank_id')) {
      context.handle(
        _sourceBankIdMeta,
        sourceBankId.isAcceptableOrUnknown(
          data['source_bank_id']!,
          _sourceBankIdMeta,
        ),
      );
    }
    if (data.containsKey('keep_position')) {
      context.handle(
        _keepPositionMeta,
        keepPosition.isAcceptableOrUnknown(
          data['keep_position']!,
          _keepPositionMeta,
        ),
      );
    }
    if (data.containsKey('option_lock_hint_done')) {
      context.handle(
        _optionLockHintDoneMeta,
        optionLockHintDone.isAcceptableOrUnknown(
          data['option_lock_hint_done']!,
          _optionLockHintDoneMeta,
        ),
      );
    }
    if (data.containsKey('score_all')) {
      context.handle(
        _scoreAllMeta,
        scoreAll.isAcceptableOrUnknown(data['score_all']!, _scoreAllMeta),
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
      passage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}passage'],
      ),
      shuffleWithinGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}shuffle_within_group'],
      )!,
      sourceBankId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_bank_id'],
      ),
      keepPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}keep_position'],
      )!,
      optionLockHintDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}option_lock_hint_done'],
      )!,
      scoreAll: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}score_all'],
      )!,
      shortAnswers: $QuestionsTable.$convertershortAnswers.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}short_answers'],
        )!,
      ),
      unfinishedAnswers: $QuestionsTable.$converterunfinishedAnswers.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unfinished_answers'],
        )!,
      ),
    );
  }

  @override
  $QuestionsTable createAlias(String alias) {
    return $QuestionsTable(attachedDatabase, alias);
  }

  static TypeConverter<QuestionType, String> $convertertype =
      const QuestionTypeConverter();
  static TypeConverter<List<String>, String> $convertershortAnswers =
      const StringListConverter();
  static TypeConverter<List<String>, String> $converterunfinishedAnswers =
      const StringListConverter();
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
  final Value<String?> passage;
  final Value<bool> shuffleWithinGroup;
  final Value<String?> sourceBankId;
  final Value<bool> keepPosition;
  final Value<bool> optionLockHintDone;
  final Value<bool> scoreAll;
  final Value<List<String>> shortAnswers;
  final Value<List<String>> unfinishedAnswers;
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
    this.passage = const Value.absent(),
    this.shuffleWithinGroup = const Value.absent(),
    this.sourceBankId = const Value.absent(),
    this.keepPosition = const Value.absent(),
    this.optionLockHintDone = const Value.absent(),
    this.scoreAll = const Value.absent(),
    this.shortAnswers = const Value.absent(),
    this.unfinishedAnswers = const Value.absent(),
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
    this.passage = const Value.absent(),
    this.shuffleWithinGroup = const Value.absent(),
    this.sourceBankId = const Value.absent(),
    this.keepPosition = const Value.absent(),
    this.optionLockHintDone = const Value.absent(),
    this.scoreAll = const Value.absent(),
    this.shortAnswers = const Value.absent(),
    this.unfinishedAnswers = const Value.absent(),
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
    Expression<String>? passage,
    Expression<bool>? shuffleWithinGroup,
    Expression<String>? sourceBankId,
    Expression<bool>? keepPosition,
    Expression<bool>? optionLockHintDone,
    Expression<bool>? scoreAll,
    Expression<String>? shortAnswers,
    Expression<String>? unfinishedAnswers,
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
      if (passage != null) 'passage': passage,
      if (shuffleWithinGroup != null)
        'shuffle_within_group': shuffleWithinGroup,
      if (sourceBankId != null) 'source_bank_id': sourceBankId,
      if (keepPosition != null) 'keep_position': keepPosition,
      if (optionLockHintDone != null)
        'option_lock_hint_done': optionLockHintDone,
      if (scoreAll != null) 'score_all': scoreAll,
      if (shortAnswers != null) 'short_answers': shortAnswers,
      if (unfinishedAnswers != null) 'unfinished_answers': unfinishedAnswers,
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
    Value<String?>? passage,
    Value<bool>? shuffleWithinGroup,
    Value<String?>? sourceBankId,
    Value<bool>? keepPosition,
    Value<bool>? optionLockHintDone,
    Value<bool>? scoreAll,
    Value<List<String>>? shortAnswers,
    Value<List<String>>? unfinishedAnswers,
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
      passage: passage ?? this.passage,
      shuffleWithinGroup: shuffleWithinGroup ?? this.shuffleWithinGroup,
      sourceBankId: sourceBankId ?? this.sourceBankId,
      keepPosition: keepPosition ?? this.keepPosition,
      optionLockHintDone: optionLockHintDone ?? this.optionLockHintDone,
      scoreAll: scoreAll ?? this.scoreAll,
      shortAnswers: shortAnswers ?? this.shortAnswers,
      unfinishedAnswers: unfinishedAnswers ?? this.unfinishedAnswers,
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
    if (passage.present) {
      map['passage'] = Variable<String>(passage.value);
    }
    if (shuffleWithinGroup.present) {
      map['shuffle_within_group'] = Variable<bool>(shuffleWithinGroup.value);
    }
    if (sourceBankId.present) {
      map['source_bank_id'] = Variable<String>(sourceBankId.value);
    }
    if (keepPosition.present) {
      map['keep_position'] = Variable<bool>(keepPosition.value);
    }
    if (optionLockHintDone.present) {
      map['option_lock_hint_done'] = Variable<bool>(optionLockHintDone.value);
    }
    if (scoreAll.present) {
      map['score_all'] = Variable<bool>(scoreAll.value);
    }
    if (shortAnswers.present) {
      map['short_answers'] = Variable<String>(
        $QuestionsTable.$convertershortAnswers.toSql(shortAnswers.value),
      );
    }
    if (unfinishedAnswers.present) {
      map['unfinished_answers'] = Variable<String>(
        $QuestionsTable.$converterunfinishedAnswers.toSql(
          unfinishedAnswers.value,
        ),
      );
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
          ..write('passage: $passage, ')
          ..write('shuffleWithinGroup: $shuffleWithinGroup, ')
          ..write('sourceBankId: $sourceBankId, ')
          ..write('keepPosition: $keepPosition, ')
          ..write('optionLockHintDone: $optionLockHintDone, ')
          ..write('scoreAll: $scoreAll, ')
          ..write('shortAnswers: $shortAnswers, ')
          ..write('unfinishedAnswers: $unfinishedAnswers, ')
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
  static const VerificationMeta _undecidedMeta = const VerificationMeta(
    'undecided',
  );
  @override
  late final GeneratedColumn<bool> undecided = GeneratedColumn<bool>(
    'undecided',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("undecided" IN (0, 1))',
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
    undecided,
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
    if (data.containsKey('undecided')) {
      context.handle(
        _undecidedMeta,
        undecided.isAcceptableOrUnknown(data['undecided']!, _undecidedMeta),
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
      undecided: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}undecided'],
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
  final Value<bool> undecided;
  final Value<int> rowid;
  const AnswerOptionsCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.originalIndex = const Value.absent(),
    this.content = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.undecided = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnswerOptionsCompanion.insert({
    required String id,
    required String questionId,
    required int originalIndex,
    required String content,
    this.imagePath = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.undecided = const Value.absent(),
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
    Expression<bool>? undecided,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (originalIndex != null) 'original_index': originalIndex,
      if (content != null) 'content': content,
      if (imagePath != null) 'image_path': imagePath,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (undecided != null) 'undecided': undecided,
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
    Value<bool>? undecided,
    Value<int>? rowid,
  }) {
    return AnswerOptionsCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      originalIndex: originalIndex ?? this.originalIndex,
      content: content ?? this.content,
      imagePath: imagePath ?? this.imagePath,
      isCorrect: isCorrect ?? this.isCorrect,
      undecided: undecided ?? this.undecided,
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
    if (undecided.present) {
      map['undecided'] = Variable<bool>(undecided.value);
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
          ..write('undecided: $undecided, ')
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
  late final GeneratedColumnWithTypeConverter<TrueFalsePart?, String>
  trueFalse = GeneratedColumn<String>(
    'true_false',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<TrueFalsePart?>($VariantsTable.$convertertrueFalsen);
  @override
  late final GeneratedColumnWithTypeConverter<ShortAnswerPart?, String>
  shortAnswer = GeneratedColumn<String>(
    'short_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ShortAnswerPart?>($VariantsTable.$convertershortAnswern);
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
    trueFalse,
    shortAnswer,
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
      trueFalse: $VariantsTable.$convertertrueFalsen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}true_false'],
        ),
      ),
      shortAnswer: $VariantsTable.$convertershortAnswern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}short_answer'],
        ),
      ),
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
  static TypeConverter<TrueFalsePart, String> $convertertrueFalse =
      const TrueFalsePartConverter();
  static TypeConverter<TrueFalsePart?, String?> $convertertrueFalsen =
      NullAwareTypeConverter.wrap($convertertrueFalse);
  static TypeConverter<ShortAnswerPart, String> $convertershortAnswer =
      const ShortAnswerPartConverter();
  static TypeConverter<ShortAnswerPart?, String?> $convertershortAnswern =
      NullAwareTypeConverter.wrap($convertershortAnswer);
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
  final Value<TrueFalsePart?> trueFalse;
  final Value<ShortAnswerPart?> shortAnswer;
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
    this.trueFalse = const Value.absent(),
    this.shortAnswer = const Value.absent(),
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
    this.trueFalse = const Value.absent(),
    this.shortAnswer = const Value.absent(),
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
    Expression<String>? trueFalse,
    Expression<String>? shortAnswer,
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
      if (trueFalse != null) 'true_false': trueFalse,
      if (shortAnswer != null) 'short_answer': shortAnswer,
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
    Value<TrueFalsePart?>? trueFalse,
    Value<ShortAnswerPart?>? shortAnswer,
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
      trueFalse: trueFalse ?? this.trueFalse,
      shortAnswer: shortAnswer ?? this.shortAnswer,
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
    if (trueFalse.present) {
      map['true_false'] = Variable<String>(
        $VariantsTable.$convertertrueFalsen.toSql(trueFalse.value),
      );
    }
    if (shortAnswer.present) {
      map['short_answer'] = Variable<String>(
        $VariantsTable.$convertershortAnswern.toSql(shortAnswer.value),
      );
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
          ..write('trueFalse: $trueFalse, ')
          ..write('shortAnswer: $shortAnswer, ')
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
  late final GeneratedColumnWithTypeConverter<List<SheetAnswer>?, String>
  machineAnswers =
      GeneratedColumn<String>(
        'machine_answers',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<SheetAnswer>?>(
        $SubmissionsTable.$convertermachineAnswersn,
      );
  static const VerificationMeta _machineStudentCodeMeta =
      const VerificationMeta('machineStudentCode');
  @override
  late final GeneratedColumn<String> machineStudentCode =
      GeneratedColumn<String>(
        'machine_student_code',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SubmissionStatus?, String>
  machineStatus =
      GeneratedColumn<String>(
        'machine_status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<SubmissionStatus?>(
        $SubmissionsTable.$convertermachineStatusn,
      );
  @override
  late final GeneratedColumnWithTypeConverter<List<SheetAnswer>?, String>
  manualAnswers =
      GeneratedColumn<String>(
        'manual_answers',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<SheetAnswer>?>(
        $SubmissionsTable.$convertermanualAnswersn,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SheetPartMarks?, String>
  partMarks = GeneratedColumn<String>(
    'part_marks',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<SheetPartMarks?>($SubmissionsTable.$converterpartMarksn);
  @override
  late final GeneratedColumnWithTypeConverter<SheetPartAnswers?, String>
  machinePartAnswers =
      GeneratedColumn<String>(
        'machine_part_answers',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<SheetPartAnswers?>(
        $SubmissionsTable.$convertermachinePartAnswersn,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SheetPartAnswers?, String>
  manualPartAnswers =
      GeneratedColumn<String>(
        'manual_part_answers',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<SheetPartAnswers?>(
        $SubmissionsTable.$convertermanualPartAnswersn,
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
    machineAnswers,
    machineStudentCode,
    machineStatus,
    manualAnswers,
    partMarks,
    machinePartAnswers,
    manualPartAnswers,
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
    if (data.containsKey('machine_student_code')) {
      context.handle(
        _machineStudentCodeMeta,
        machineStudentCode.isAcceptableOrUnknown(
          data['machine_student_code']!,
          _machineStudentCodeMeta,
        ),
      );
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
      machineAnswers: $SubmissionsTable.$convertermachineAnswersn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}machine_answers'],
        ),
      ),
      machineStudentCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}machine_student_code'],
      ),
      machineStatus: $SubmissionsTable.$convertermachineStatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}machine_status'],
        ),
      ),
      manualAnswers: $SubmissionsTable.$convertermanualAnswersn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}manual_answers'],
        ),
      ),
      partMarks: $SubmissionsTable.$converterpartMarksn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}part_marks'],
        ),
      ),
      machinePartAnswers: $SubmissionsTable.$convertermachinePartAnswersn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}machine_part_answers'],
            ),
          ),
      manualPartAnswers: $SubmissionsTable.$convertermanualPartAnswersn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}manual_part_answers'],
        ),
      ),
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
  static TypeConverter<List<SheetAnswer>, String> $convertermachineAnswers =
      const SheetAnswersConverter();
  static TypeConverter<List<SheetAnswer>?, String?> $convertermachineAnswersn =
      NullAwareTypeConverter.wrap($convertermachineAnswers);
  static JsonTypeConverter2<SubmissionStatus, String, String>
  $convertermachineStatus = const EnumNameConverter<SubmissionStatus>(
    SubmissionStatus.values,
  );
  static JsonTypeConverter2<SubmissionStatus?, String?, String?>
  $convertermachineStatusn = JsonTypeConverter2.asNullable(
    $convertermachineStatus,
  );
  static TypeConverter<List<SheetAnswer>, String> $convertermanualAnswers =
      const SheetAnswersConverter();
  static TypeConverter<List<SheetAnswer>?, String?> $convertermanualAnswersn =
      NullAwareTypeConverter.wrap($convertermanualAnswers);
  static TypeConverter<SheetPartMarks, String> $converterpartMarks =
      const SheetPartMarksConverter();
  static TypeConverter<SheetPartMarks?, String?> $converterpartMarksn =
      NullAwareTypeConverter.wrap($converterpartMarks);
  static TypeConverter<SheetPartAnswers, String> $convertermachinePartAnswers =
      const SheetPartAnswersConverter();
  static TypeConverter<SheetPartAnswers?, String?>
  $convertermachinePartAnswersn = NullAwareTypeConverter.wrap(
    $convertermachinePartAnswers,
  );
  static TypeConverter<SheetPartAnswers, String> $convertermanualPartAnswers =
      const SheetPartAnswersConverter();
  static TypeConverter<SheetPartAnswers?, String?>
  $convertermanualPartAnswersn = NullAwareTypeConverter.wrap(
    $convertermanualPartAnswers,
  );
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
  final Value<List<SheetAnswer>?> machineAnswers;
  final Value<String?> machineStudentCode;
  final Value<SubmissionStatus?> machineStatus;
  final Value<List<SheetAnswer>?> manualAnswers;
  final Value<SheetPartMarks?> partMarks;
  final Value<SheetPartAnswers?> machinePartAnswers;
  final Value<SheetPartAnswers?> manualPartAnswers;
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
    this.machineAnswers = const Value.absent(),
    this.machineStudentCode = const Value.absent(),
    this.machineStatus = const Value.absent(),
    this.manualAnswers = const Value.absent(),
    this.partMarks = const Value.absent(),
    this.machinePartAnswers = const Value.absent(),
    this.manualPartAnswers = const Value.absent(),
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
    this.machineAnswers = const Value.absent(),
    this.machineStudentCode = const Value.absent(),
    this.machineStatus = const Value.absent(),
    this.manualAnswers = const Value.absent(),
    this.partMarks = const Value.absent(),
    this.machinePartAnswers = const Value.absent(),
    this.manualPartAnswers = const Value.absent(),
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
    Expression<String>? machineAnswers,
    Expression<String>? machineStudentCode,
    Expression<String>? machineStatus,
    Expression<String>? manualAnswers,
    Expression<String>? partMarks,
    Expression<String>? machinePartAnswers,
    Expression<String>? manualPartAnswers,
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
      if (machineAnswers != null) 'machine_answers': machineAnswers,
      if (machineStudentCode != null)
        'machine_student_code': machineStudentCode,
      if (machineStatus != null) 'machine_status': machineStatus,
      if (manualAnswers != null) 'manual_answers': manualAnswers,
      if (partMarks != null) 'part_marks': partMarks,
      if (machinePartAnswers != null)
        'machine_part_answers': machinePartAnswers,
      if (manualPartAnswers != null) 'manual_part_answers': manualPartAnswers,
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
    Value<List<SheetAnswer>?>? machineAnswers,
    Value<String?>? machineStudentCode,
    Value<SubmissionStatus?>? machineStatus,
    Value<List<SheetAnswer>?>? manualAnswers,
    Value<SheetPartMarks?>? partMarks,
    Value<SheetPartAnswers?>? machinePartAnswers,
    Value<SheetPartAnswers?>? manualPartAnswers,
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
      machineAnswers: machineAnswers ?? this.machineAnswers,
      machineStudentCode: machineStudentCode ?? this.machineStudentCode,
      machineStatus: machineStatus ?? this.machineStatus,
      manualAnswers: manualAnswers ?? this.manualAnswers,
      partMarks: partMarks ?? this.partMarks,
      machinePartAnswers: machinePartAnswers ?? this.machinePartAnswers,
      manualPartAnswers: manualPartAnswers ?? this.manualPartAnswers,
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
    if (machineAnswers.present) {
      map['machine_answers'] = Variable<String>(
        $SubmissionsTable.$convertermachineAnswersn.toSql(machineAnswers.value),
      );
    }
    if (machineStudentCode.present) {
      map['machine_student_code'] = Variable<String>(machineStudentCode.value);
    }
    if (machineStatus.present) {
      map['machine_status'] = Variable<String>(
        $SubmissionsTable.$convertermachineStatusn.toSql(machineStatus.value),
      );
    }
    if (manualAnswers.present) {
      map['manual_answers'] = Variable<String>(
        $SubmissionsTable.$convertermanualAnswersn.toSql(manualAnswers.value),
      );
    }
    if (partMarks.present) {
      map['part_marks'] = Variable<String>(
        $SubmissionsTable.$converterpartMarksn.toSql(partMarks.value),
      );
    }
    if (machinePartAnswers.present) {
      map['machine_part_answers'] = Variable<String>(
        $SubmissionsTable.$convertermachinePartAnswersn.toSql(
          machinePartAnswers.value,
        ),
      );
    }
    if (manualPartAnswers.present) {
      map['manual_part_answers'] = Variable<String>(
        $SubmissionsTable.$convertermanualPartAnswersn.toSql(
          manualPartAnswers.value,
        ),
      );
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
          ..write('machineAnswers: $machineAnswers, ')
          ..write('machineStudentCode: $machineStudentCode, ')
          ..write('machineStatus: $machineStatus, ')
          ..write('manualAnswers: $manualAnswers, ')
          ..write('partMarks: $partMarks, ')
          ..write('machinePartAnswers: $machinePartAnswers, ')
          ..write('manualPartAnswers: $manualPartAnswers, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingSheetsTable extends PendingSheets
    with TableInfo<$PendingSheetsTable, PendingSheet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingSheetsTable(this.attachedDatabase, [this._alias]);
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
  ).withConverter<List<List<double>>>($PendingSheetsTable.$converterrawMarks);
  @override
  late final GeneratedColumnWithTypeConverter<List<SheetAnswer>, String>
  machineAnswers =
      GeneratedColumn<String>(
        'machine_answers',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<SheetAnswer>>(
        $PendingSheetsTable.$convertermachineAnswers,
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
  static const VerificationMeta _blankCodeMeta = const VerificationMeta(
    'blankCode',
  );
  @override
  late final GeneratedColumn<bool> blankCode = GeneratedColumn<bool>(
    'blank_code',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("blank_code" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SheetPartMarks?, String>
  partMarks = GeneratedColumn<String>(
    'part_marks',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<SheetPartMarks?>($PendingSheetsTable.$converterpartMarksn);
  @override
  late final GeneratedColumnWithTypeConverter<SheetPartAnswers?, String>
  machinePartAnswers =
      GeneratedColumn<String>(
        'machine_part_answers',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<SheetPartAnswers?>(
        $PendingSheetsTable.$convertermachinePartAnswersn,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examSetId,
    studentCode,
    rawMarks,
    machineAnswers,
    imagePath,
    scannedAt,
    blankCode,
    partMarks,
    machinePartAnswers,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_sheets';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingSheet> instance, {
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
    if (data.containsKey('student_code')) {
      context.handle(
        _studentCodeMeta,
        studentCode.isAcceptableOrUnknown(
          data['student_code']!,
          _studentCodeMeta,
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
    if (data.containsKey('blank_code')) {
      context.handle(
        _blankCodeMeta,
        blankCode.isAcceptableOrUnknown(data['blank_code']!, _blankCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_blankCodeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingSheet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingSheet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      examSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_set_id'],
      )!,
      studentCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_code'],
      ),
      rawMarks: $PendingSheetsTable.$converterrawMarks.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}raw_marks'],
        )!,
      ),
      machineAnswers: $PendingSheetsTable.$convertermachineAnswers.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}machine_answers'],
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
      blankCode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}blank_code'],
      )!,
      partMarks: $PendingSheetsTable.$converterpartMarksn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}part_marks'],
        ),
      ),
      machinePartAnswers: $PendingSheetsTable.$convertermachinePartAnswersn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}machine_part_answers'],
            ),
          ),
    );
  }

  @override
  $PendingSheetsTable createAlias(String alias) {
    return $PendingSheetsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<List<double>>, String> $converterrawMarks =
      const DoubleMatrixConverter();
  static TypeConverter<List<SheetAnswer>, String> $convertermachineAnswers =
      const SheetAnswersConverter();
  static TypeConverter<SheetPartMarks, String> $converterpartMarks =
      const SheetPartMarksConverter();
  static TypeConverter<SheetPartMarks?, String?> $converterpartMarksn =
      NullAwareTypeConverter.wrap($converterpartMarks);
  static TypeConverter<SheetPartAnswers, String> $convertermachinePartAnswers =
      const SheetPartAnswersConverter();
  static TypeConverter<SheetPartAnswers?, String?>
  $convertermachinePartAnswersn = NullAwareTypeConverter.wrap(
    $convertermachinePartAnswers,
  );
}

class PendingSheet extends DataClass implements Insertable<PendingSheet> {
  final String id;
  final String examSetId;
  final String? studentCode;
  final List<List<double>> rawMarks;
  final List<SheetAnswer> machineAnswers;
  final String? imagePath;
  final DateTime scannedAt;
  final bool blankCode;

  /// v18 (US-54): Phần II and III, as in [Submissions].
  final SheetPartMarks? partMarks;
  final SheetPartAnswers? machinePartAnswers;
  const PendingSheet({
    required this.id,
    required this.examSetId,
    this.studentCode,
    required this.rawMarks,
    required this.machineAnswers,
    this.imagePath,
    required this.scannedAt,
    required this.blankCode,
    this.partMarks,
    this.machinePartAnswers,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['exam_set_id'] = Variable<String>(examSetId);
    if (!nullToAbsent || studentCode != null) {
      map['student_code'] = Variable<String>(studentCode);
    }
    {
      map['raw_marks'] = Variable<String>(
        $PendingSheetsTable.$converterrawMarks.toSql(rawMarks),
      );
    }
    {
      map['machine_answers'] = Variable<String>(
        $PendingSheetsTable.$convertermachineAnswers.toSql(machineAnswers),
      );
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['scanned_at'] = Variable<DateTime>(scannedAt);
    map['blank_code'] = Variable<bool>(blankCode);
    if (!nullToAbsent || partMarks != null) {
      map['part_marks'] = Variable<String>(
        $PendingSheetsTable.$converterpartMarksn.toSql(partMarks),
      );
    }
    if (!nullToAbsent || machinePartAnswers != null) {
      map['machine_part_answers'] = Variable<String>(
        $PendingSheetsTable.$convertermachinePartAnswersn.toSql(
          machinePartAnswers,
        ),
      );
    }
    return map;
  }

  PendingSheetsCompanion toCompanion(bool nullToAbsent) {
    return PendingSheetsCompanion(
      id: Value(id),
      examSetId: Value(examSetId),
      studentCode: studentCode == null && nullToAbsent
          ? const Value.absent()
          : Value(studentCode),
      rawMarks: Value(rawMarks),
      machineAnswers: Value(machineAnswers),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      scannedAt: Value(scannedAt),
      blankCode: Value(blankCode),
      partMarks: partMarks == null && nullToAbsent
          ? const Value.absent()
          : Value(partMarks),
      machinePartAnswers: machinePartAnswers == null && nullToAbsent
          ? const Value.absent()
          : Value(machinePartAnswers),
    );
  }

  factory PendingSheet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingSheet(
      id: serializer.fromJson<String>(json['id']),
      examSetId: serializer.fromJson<String>(json['examSetId']),
      studentCode: serializer.fromJson<String?>(json['studentCode']),
      rawMarks: serializer.fromJson<List<List<double>>>(json['rawMarks']),
      machineAnswers: serializer.fromJson<List<SheetAnswer>>(
        json['machineAnswers'],
      ),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      scannedAt: serializer.fromJson<DateTime>(json['scannedAt']),
      blankCode: serializer.fromJson<bool>(json['blankCode']),
      partMarks: serializer.fromJson<SheetPartMarks?>(json['partMarks']),
      machinePartAnswers: serializer.fromJson<SheetPartAnswers?>(
        json['machinePartAnswers'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'examSetId': serializer.toJson<String>(examSetId),
      'studentCode': serializer.toJson<String?>(studentCode),
      'rawMarks': serializer.toJson<List<List<double>>>(rawMarks),
      'machineAnswers': serializer.toJson<List<SheetAnswer>>(machineAnswers),
      'imagePath': serializer.toJson<String?>(imagePath),
      'scannedAt': serializer.toJson<DateTime>(scannedAt),
      'blankCode': serializer.toJson<bool>(blankCode),
      'partMarks': serializer.toJson<SheetPartMarks?>(partMarks),
      'machinePartAnswers': serializer.toJson<SheetPartAnswers?>(
        machinePartAnswers,
      ),
    };
  }

  PendingSheet copyWith({
    String? id,
    String? examSetId,
    Value<String?> studentCode = const Value.absent(),
    List<List<double>>? rawMarks,
    List<SheetAnswer>? machineAnswers,
    Value<String?> imagePath = const Value.absent(),
    DateTime? scannedAt,
    bool? blankCode,
    Value<SheetPartMarks?> partMarks = const Value.absent(),
    Value<SheetPartAnswers?> machinePartAnswers = const Value.absent(),
  }) => PendingSheet(
    id: id ?? this.id,
    examSetId: examSetId ?? this.examSetId,
    studentCode: studentCode.present ? studentCode.value : this.studentCode,
    rawMarks: rawMarks ?? this.rawMarks,
    machineAnswers: machineAnswers ?? this.machineAnswers,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    scannedAt: scannedAt ?? this.scannedAt,
    blankCode: blankCode ?? this.blankCode,
    partMarks: partMarks.present ? partMarks.value : this.partMarks,
    machinePartAnswers: machinePartAnswers.present
        ? machinePartAnswers.value
        : this.machinePartAnswers,
  );
  PendingSheet copyWithCompanion(PendingSheetsCompanion data) {
    return PendingSheet(
      id: data.id.present ? data.id.value : this.id,
      examSetId: data.examSetId.present ? data.examSetId.value : this.examSetId,
      studentCode: data.studentCode.present
          ? data.studentCode.value
          : this.studentCode,
      rawMarks: data.rawMarks.present ? data.rawMarks.value : this.rawMarks,
      machineAnswers: data.machineAnswers.present
          ? data.machineAnswers.value
          : this.machineAnswers,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      scannedAt: data.scannedAt.present ? data.scannedAt.value : this.scannedAt,
      blankCode: data.blankCode.present ? data.blankCode.value : this.blankCode,
      partMarks: data.partMarks.present ? data.partMarks.value : this.partMarks,
      machinePartAnswers: data.machinePartAnswers.present
          ? data.machinePartAnswers.value
          : this.machinePartAnswers,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingSheet(')
          ..write('id: $id, ')
          ..write('examSetId: $examSetId, ')
          ..write('studentCode: $studentCode, ')
          ..write('rawMarks: $rawMarks, ')
          ..write('machineAnswers: $machineAnswers, ')
          ..write('imagePath: $imagePath, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('blankCode: $blankCode, ')
          ..write('partMarks: $partMarks, ')
          ..write('machinePartAnswers: $machinePartAnswers')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    examSetId,
    studentCode,
    rawMarks,
    machineAnswers,
    imagePath,
    scannedAt,
    blankCode,
    partMarks,
    machinePartAnswers,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingSheet &&
          other.id == this.id &&
          other.examSetId == this.examSetId &&
          other.studentCode == this.studentCode &&
          other.rawMarks == this.rawMarks &&
          other.machineAnswers == this.machineAnswers &&
          other.imagePath == this.imagePath &&
          other.scannedAt == this.scannedAt &&
          other.blankCode == this.blankCode &&
          other.partMarks == this.partMarks &&
          other.machinePartAnswers == this.machinePartAnswers);
}

class PendingSheetsCompanion extends UpdateCompanion<PendingSheet> {
  final Value<String> id;
  final Value<String> examSetId;
  final Value<String?> studentCode;
  final Value<List<List<double>>> rawMarks;
  final Value<List<SheetAnswer>> machineAnswers;
  final Value<String?> imagePath;
  final Value<DateTime> scannedAt;
  final Value<bool> blankCode;
  final Value<SheetPartMarks?> partMarks;
  final Value<SheetPartAnswers?> machinePartAnswers;
  final Value<int> rowid;
  const PendingSheetsCompanion({
    this.id = const Value.absent(),
    this.examSetId = const Value.absent(),
    this.studentCode = const Value.absent(),
    this.rawMarks = const Value.absent(),
    this.machineAnswers = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.scannedAt = const Value.absent(),
    this.blankCode = const Value.absent(),
    this.partMarks = const Value.absent(),
    this.machinePartAnswers = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingSheetsCompanion.insert({
    required String id,
    required String examSetId,
    this.studentCode = const Value.absent(),
    required List<List<double>> rawMarks,
    required List<SheetAnswer> machineAnswers,
    this.imagePath = const Value.absent(),
    required DateTime scannedAt,
    required bool blankCode,
    this.partMarks = const Value.absent(),
    this.machinePartAnswers = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       examSetId = Value(examSetId),
       rawMarks = Value(rawMarks),
       machineAnswers = Value(machineAnswers),
       scannedAt = Value(scannedAt),
       blankCode = Value(blankCode);
  static Insertable<PendingSheet> custom({
    Expression<String>? id,
    Expression<String>? examSetId,
    Expression<String>? studentCode,
    Expression<String>? rawMarks,
    Expression<String>? machineAnswers,
    Expression<String>? imagePath,
    Expression<DateTime>? scannedAt,
    Expression<bool>? blankCode,
    Expression<String>? partMarks,
    Expression<String>? machinePartAnswers,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examSetId != null) 'exam_set_id': examSetId,
      if (studentCode != null) 'student_code': studentCode,
      if (rawMarks != null) 'raw_marks': rawMarks,
      if (machineAnswers != null) 'machine_answers': machineAnswers,
      if (imagePath != null) 'image_path': imagePath,
      if (scannedAt != null) 'scanned_at': scannedAt,
      if (blankCode != null) 'blank_code': blankCode,
      if (partMarks != null) 'part_marks': partMarks,
      if (machinePartAnswers != null)
        'machine_part_answers': machinePartAnswers,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingSheetsCompanion copyWith({
    Value<String>? id,
    Value<String>? examSetId,
    Value<String?>? studentCode,
    Value<List<List<double>>>? rawMarks,
    Value<List<SheetAnswer>>? machineAnswers,
    Value<String?>? imagePath,
    Value<DateTime>? scannedAt,
    Value<bool>? blankCode,
    Value<SheetPartMarks?>? partMarks,
    Value<SheetPartAnswers?>? machinePartAnswers,
    Value<int>? rowid,
  }) {
    return PendingSheetsCompanion(
      id: id ?? this.id,
      examSetId: examSetId ?? this.examSetId,
      studentCode: studentCode ?? this.studentCode,
      rawMarks: rawMarks ?? this.rawMarks,
      machineAnswers: machineAnswers ?? this.machineAnswers,
      imagePath: imagePath ?? this.imagePath,
      scannedAt: scannedAt ?? this.scannedAt,
      blankCode: blankCode ?? this.blankCode,
      partMarks: partMarks ?? this.partMarks,
      machinePartAnswers: machinePartAnswers ?? this.machinePartAnswers,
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
    if (studentCode.present) {
      map['student_code'] = Variable<String>(studentCode.value);
    }
    if (rawMarks.present) {
      map['raw_marks'] = Variable<String>(
        $PendingSheetsTable.$converterrawMarks.toSql(rawMarks.value),
      );
    }
    if (machineAnswers.present) {
      map['machine_answers'] = Variable<String>(
        $PendingSheetsTable.$convertermachineAnswers.toSql(
          machineAnswers.value,
        ),
      );
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (scannedAt.present) {
      map['scanned_at'] = Variable<DateTime>(scannedAt.value);
    }
    if (blankCode.present) {
      map['blank_code'] = Variable<bool>(blankCode.value);
    }
    if (partMarks.present) {
      map['part_marks'] = Variable<String>(
        $PendingSheetsTable.$converterpartMarksn.toSql(partMarks.value),
      );
    }
    if (machinePartAnswers.present) {
      map['machine_part_answers'] = Variable<String>(
        $PendingSheetsTable.$convertermachinePartAnswersn.toSql(
          machinePartAnswers.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingSheetsCompanion(')
          ..write('id: $id, ')
          ..write('examSetId: $examSetId, ')
          ..write('studentCode: $studentCode, ')
          ..write('rawMarks: $rawMarks, ')
          ..write('machineAnswers: $machineAnswers, ')
          ..write('imagePath: $imagePath, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('blankCode: $blankCode, ')
          ..write('partMarks: $partMarks, ')
          ..write('machinePartAnswers: $machinePartAnswers, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BankQuestionsTable extends BankQuestions
    with TableInfo<$BankQuestionsTable, BankQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
      ).withConverter<QuestionType>($BankQuestionsTable.$convertertype);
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  shortAnswers = GeneratedColumn<String>(
    'short_answers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($BankQuestionsTable.$convertershortAnswers);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  unfinishedAnswers =
      GeneratedColumn<String>(
        'unfinished_answers',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>(
        $BankQuestionsTable.$converterunfinishedAnswers,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    content,
    imagePath,
    lockOptionOrder,
    contentHash,
    createdAt,
    updatedAt,
    shortAnswers,
    unfinishedAnswers,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_question';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankQuestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BankQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankQuestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: $BankQuestionsTable.$convertertype.fromSql(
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
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      shortAnswers: $BankQuestionsTable.$convertershortAnswers.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}short_answers'],
        )!,
      ),
      unfinishedAnswers: $BankQuestionsTable.$converterunfinishedAnswers
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}unfinished_answers'],
            )!,
          ),
    );
  }

  @override
  $BankQuestionsTable createAlias(String alias) {
    return $BankQuestionsTable(attachedDatabase, alias);
  }

  static TypeConverter<QuestionType, String> $convertertype =
      const QuestionTypeConverter();
  static TypeConverter<List<String>, String> $convertershortAnswers =
      const StringListConverter();
  static TypeConverter<List<String>, String> $converterunfinishedAnswers =
      const StringListConverter();
}

class BankQuestionsCompanion extends UpdateCompanion<BankQuestion> {
  final Value<String> id;
  final Value<QuestionType> type;
  final Value<String> content;
  final Value<String?> imagePath;
  final Value<bool> lockOptionOrder;
  final Value<String> contentHash;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<List<String>> shortAnswers;
  final Value<List<String>> unfinishedAnswers;
  final Value<int> rowid;
  const BankQuestionsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.content = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.lockOptionOrder = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.shortAnswers = const Value.absent(),
    this.unfinishedAnswers = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BankQuestionsCompanion.insert({
    required String id,
    required QuestionType type,
    required String content,
    this.imagePath = const Value.absent(),
    this.lockOptionOrder = const Value.absent(),
    required String contentHash,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.shortAnswers = const Value.absent(),
    this.unfinishedAnswers = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       content = Value(content),
       contentHash = Value(contentHash),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BankQuestion> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? content,
    Expression<String>? imagePath,
    Expression<bool>? lockOptionOrder,
    Expression<String>? contentHash,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? shortAnswers,
    Expression<String>? unfinishedAnswers,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (content != null) 'content': content,
      if (imagePath != null) 'image_path': imagePath,
      if (lockOptionOrder != null) 'lock_option_order': lockOptionOrder,
      if (contentHash != null) 'content_hash': contentHash,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (shortAnswers != null) 'short_answers': shortAnswers,
      if (unfinishedAnswers != null) 'unfinished_answers': unfinishedAnswers,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BankQuestionsCompanion copyWith({
    Value<String>? id,
    Value<QuestionType>? type,
    Value<String>? content,
    Value<String?>? imagePath,
    Value<bool>? lockOptionOrder,
    Value<String>? contentHash,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<List<String>>? shortAnswers,
    Value<List<String>>? unfinishedAnswers,
    Value<int>? rowid,
  }) {
    return BankQuestionsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      imagePath: imagePath ?? this.imagePath,
      lockOptionOrder: lockOptionOrder ?? this.lockOptionOrder,
      contentHash: contentHash ?? this.contentHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      shortAnswers: shortAnswers ?? this.shortAnswers,
      unfinishedAnswers: unfinishedAnswers ?? this.unfinishedAnswers,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $BankQuestionsTable.$convertertype.toSql(type.value),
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
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (shortAnswers.present) {
      map['short_answers'] = Variable<String>(
        $BankQuestionsTable.$convertershortAnswers.toSql(shortAnswers.value),
      );
    }
    if (unfinishedAnswers.present) {
      map['unfinished_answers'] = Variable<String>(
        $BankQuestionsTable.$converterunfinishedAnswers.toSql(
          unfinishedAnswers.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('content: $content, ')
          ..write('imagePath: $imagePath, ')
          ..write('lockOptionOrder: $lockOptionOrder, ')
          ..write('contentHash: $contentHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('shortAnswers: $shortAnswers, ')
          ..write('unfinishedAnswers: $unfinishedAnswers, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BankOptionsTable extends BankOptions
    with TableInfo<$BankOptionsTable, BankOption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankOptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bankQuestionIdMeta = const VerificationMeta(
    'bankQuestionId',
  );
  @override
  late final GeneratedColumn<String> bankQuestionId = GeneratedColumn<String>(
    'bank_question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bank_question (id) ON DELETE CASCADE',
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
  static const VerificationMeta _undecidedMeta = const VerificationMeta(
    'undecided',
  );
  @override
  late final GeneratedColumn<bool> undecided = GeneratedColumn<bool>(
    'undecided',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("undecided" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bankQuestionId,
    originalIndex,
    content,
    imagePath,
    isCorrect,
    undecided,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_option';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankOption> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bank_question_id')) {
      context.handle(
        _bankQuestionIdMeta,
        bankQuestionId.isAcceptableOrUnknown(
          data['bank_question_id']!,
          _bankQuestionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bankQuestionIdMeta);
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
    if (data.containsKey('undecided')) {
      context.handle(
        _undecidedMeta,
        undecided.isAcceptableOrUnknown(data['undecided']!, _undecidedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bankQuestionId, originalIndex},
  ];
  @override
  BankOption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankOption(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bankQuestionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_question_id'],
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
      undecided: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}undecided'],
      )!,
    );
  }

  @override
  $BankOptionsTable createAlias(String alias) {
    return $BankOptionsTable(attachedDatabase, alias);
  }
}

class BankOptionsCompanion extends UpdateCompanion<BankOption> {
  final Value<String> id;
  final Value<String> bankQuestionId;
  final Value<int> originalIndex;
  final Value<String> content;
  final Value<String?> imagePath;
  final Value<bool> isCorrect;
  final Value<bool> undecided;
  final Value<int> rowid;
  const BankOptionsCompanion({
    this.id = const Value.absent(),
    this.bankQuestionId = const Value.absent(),
    this.originalIndex = const Value.absent(),
    this.content = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.undecided = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BankOptionsCompanion.insert({
    required String id,
    required String bankQuestionId,
    required int originalIndex,
    required String content,
    this.imagePath = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.undecided = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bankQuestionId = Value(bankQuestionId),
       originalIndex = Value(originalIndex),
       content = Value(content);
  static Insertable<BankOption> custom({
    Expression<String>? id,
    Expression<String>? bankQuestionId,
    Expression<int>? originalIndex,
    Expression<String>? content,
    Expression<String>? imagePath,
    Expression<bool>? isCorrect,
    Expression<bool>? undecided,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bankQuestionId != null) 'bank_question_id': bankQuestionId,
      if (originalIndex != null) 'original_index': originalIndex,
      if (content != null) 'content': content,
      if (imagePath != null) 'image_path': imagePath,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (undecided != null) 'undecided': undecided,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BankOptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? bankQuestionId,
    Value<int>? originalIndex,
    Value<String>? content,
    Value<String?>? imagePath,
    Value<bool>? isCorrect,
    Value<bool>? undecided,
    Value<int>? rowid,
  }) {
    return BankOptionsCompanion(
      id: id ?? this.id,
      bankQuestionId: bankQuestionId ?? this.bankQuestionId,
      originalIndex: originalIndex ?? this.originalIndex,
      content: content ?? this.content,
      imagePath: imagePath ?? this.imagePath,
      isCorrect: isCorrect ?? this.isCorrect,
      undecided: undecided ?? this.undecided,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bankQuestionId.present) {
      map['bank_question_id'] = Variable<String>(bankQuestionId.value);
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
    if (undecided.present) {
      map['undecided'] = Variable<bool>(undecided.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankOptionsCompanion(')
          ..write('id: $id, ')
          ..write('bankQuestionId: $bankQuestionId, ')
          ..write('originalIndex: $originalIndex, ')
          ..write('content: $content, ')
          ..write('imagePath: $imagePath, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('undecided: $undecided, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BankDraftsTable extends BankDrafts
    with TableInfo<$BankDraftsTable, BankDraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BankDraft, String> draft =
      GeneratedColumn<String>(
        'draft',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BankDraft>($BankDraftsTable.$converterdraft);
  @override
  List<GeneratedColumn> get $columns => [id, draft];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_draft';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankDraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BankDraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankDraftRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      draft: $BankDraftsTable.$converterdraft.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}draft'],
        )!,
      ),
    );
  }

  @override
  $BankDraftsTable createAlias(String alias) {
    return $BankDraftsTable(attachedDatabase, alias);
  }

  static TypeConverter<BankDraft, String> $converterdraft =
      const BankDraftConverter();
}

class BankDraftRow extends DataClass implements Insertable<BankDraftRow> {
  final String id;
  final BankDraft draft;
  const BankDraftRow({required this.id, required this.draft});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['draft'] = Variable<String>(
        $BankDraftsTable.$converterdraft.toSql(draft),
      );
    }
    return map;
  }

  BankDraftsCompanion toCompanion(bool nullToAbsent) {
    return BankDraftsCompanion(id: Value(id), draft: Value(draft));
  }

  factory BankDraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankDraftRow(
      id: serializer.fromJson<String>(json['id']),
      draft: serializer.fromJson<BankDraft>(json['draft']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'draft': serializer.toJson<BankDraft>(draft),
    };
  }

  BankDraftRow copyWith({String? id, BankDraft? draft}) =>
      BankDraftRow(id: id ?? this.id, draft: draft ?? this.draft);
  BankDraftRow copyWithCompanion(BankDraftsCompanion data) {
    return BankDraftRow(
      id: data.id.present ? data.id.value : this.id,
      draft: data.draft.present ? data.draft.value : this.draft,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankDraftRow(')
          ..write('id: $id, ')
          ..write('draft: $draft')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, draft);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankDraftRow &&
          other.id == this.id &&
          other.draft == this.draft);
}

class BankDraftsCompanion extends UpdateCompanion<BankDraftRow> {
  final Value<String> id;
  final Value<BankDraft> draft;
  final Value<int> rowid;
  const BankDraftsCompanion({
    this.id = const Value.absent(),
    this.draft = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BankDraftsCompanion.insert({
    required String id,
    required BankDraft draft,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       draft = Value(draft);
  static Insertable<BankDraftRow> custom({
    Expression<String>? id,
    Expression<String>? draft,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (draft != null) 'draft': draft,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BankDraftsCompanion copyWith({
    Value<String>? id,
    Value<BankDraft>? draft,
    Value<int>? rowid,
  }) {
    return BankDraftsCompanion(
      id: id ?? this.id,
      draft: draft ?? this.draft,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (draft.present) {
      map['draft'] = Variable<String>(
        $BankDraftsTable.$converterdraft.toSql(draft.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankDraftsCompanion(')
          ..write('id: $id, ')
          ..write('draft: $draft, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagGroupsTable extends TagGroups
    with TableInfo<$TagGroupsTable, TagGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TagColor, String> color =
      GeneratedColumn<String>(
        'color',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TagColor>($TagGroupsTable.$convertercolor);
  static const VerificationMeta _singleSelectMeta = const VerificationMeta(
    'singleSelect',
  );
  @override
  late final GeneratedColumn<bool> singleSelect = GeneratedColumn<bool>(
    'single_select',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("single_select" IN (0, 1))',
    ),
  );
  static const VerificationMeta _forQuestionsMeta = const VerificationMeta(
    'forQuestions',
  );
  @override
  late final GeneratedColumn<bool> forQuestions = GeneratedColumn<bool>(
    'for_questions',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("for_questions" IN (0, 1))',
    ),
  );
  static const VerificationMeta _forExamSetsMeta = const VerificationMeta(
    'forExamSets',
  );
  @override
  late final GeneratedColumn<bool> forExamSets = GeneratedColumn<bool>(
    'for_exam_sets',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("for_exam_sets" IN (0, 1))',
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
  List<GeneratedColumn> get $columns => [
    id,
    name,
    color,
    singleSelect,
    forQuestions,
    forExamSets,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag_group';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('single_select')) {
      context.handle(
        _singleSelectMeta,
        singleSelect.isAcceptableOrUnknown(
          data['single_select']!,
          _singleSelectMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_singleSelectMeta);
    }
    if (data.containsKey('for_questions')) {
      context.handle(
        _forQuestionsMeta,
        forQuestions.isAcceptableOrUnknown(
          data['for_questions']!,
          _forQuestionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_forQuestionsMeta);
    }
    if (data.containsKey('for_exam_sets')) {
      context.handle(
        _forExamSetsMeta,
        forExamSets.isAcceptableOrUnknown(
          data['for_exam_sets']!,
          _forExamSetsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_forExamSetsMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: $TagGroupsTable.$convertercolor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}color'],
        )!,
      ),
      singleSelect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}single_select'],
      )!,
      forQuestions: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}for_questions'],
      )!,
      forExamSets: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}for_exam_sets'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $TagGroupsTable createAlias(String alias) {
    return $TagGroupsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TagColor, String, String> $convertercolor =
      const EnumNameConverter<TagColor>(TagColor.values);
}

class TagGroupsCompanion extends UpdateCompanion<TagGroup> {
  final Value<String> id;
  final Value<String> name;
  final Value<TagColor> color;
  final Value<bool> singleSelect;
  final Value<bool> forQuestions;
  final Value<bool> forExamSets;
  final Value<int> position;
  final Value<int> rowid;
  const TagGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.singleSelect = const Value.absent(),
    this.forQuestions = const Value.absent(),
    this.forExamSets = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagGroupsCompanion.insert({
    required String id,
    required String name,
    required TagColor color,
    required bool singleSelect,
    required bool forQuestions,
    required bool forExamSets,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       color = Value(color),
       singleSelect = Value(singleSelect),
       forQuestions = Value(forQuestions),
       forExamSets = Value(forExamSets),
       position = Value(position);
  static Insertable<TagGroup> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? color,
    Expression<bool>? singleSelect,
    Expression<bool>? forQuestions,
    Expression<bool>? forExamSets,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (singleSelect != null) 'single_select': singleSelect,
      if (forQuestions != null) 'for_questions': forQuestions,
      if (forExamSets != null) 'for_exam_sets': forExamSets,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagGroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<TagColor>? color,
    Value<bool>? singleSelect,
    Value<bool>? forQuestions,
    Value<bool>? forExamSets,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return TagGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      singleSelect: singleSelect ?? this.singleSelect,
      forQuestions: forQuestions ?? this.forQuestions,
      forExamSets: forExamSets ?? this.forExamSets,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(
        $TagGroupsTable.$convertercolor.toSql(color.value),
      );
    }
    if (singleSelect.present) {
      map['single_select'] = Variable<bool>(singleSelect.value);
    }
    if (forQuestions.present) {
      map['for_questions'] = Variable<bool>(forQuestions.value);
    }
    if (forExamSets.present) {
      map['for_exam_sets'] = Variable<bool>(forExamSets.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('singleSelect: $singleSelect, ')
          ..write('forQuestions: $forQuestions, ')
          ..write('forExamSets: $forExamSets, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tag_group (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  List<GeneratedColumn> get $columns => [id, groupId, name, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> name;
  final Value<int> position;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    required String groupId,
    required String name,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       name = Value(name),
       position = Value(position);
  static Insertable<Tag> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? name,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? name,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BankQuestionTagsTable extends BankQuestionTags
    with TableInfo<$BankQuestionTagsTable, BankQuestionTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankQuestionTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bankQuestionIdMeta = const VerificationMeta(
    'bankQuestionId',
  );
  @override
  late final GeneratedColumn<String> bankQuestionId = GeneratedColumn<String>(
    'bank_question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bank_question (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tag (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [bankQuestionId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_question_tag';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankQuestionTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bank_question_id')) {
      context.handle(
        _bankQuestionIdMeta,
        bankQuestionId.isAcceptableOrUnknown(
          data['bank_question_id']!,
          _bankQuestionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bankQuestionIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bankQuestionId, tagId};
  @override
  BankQuestionTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankQuestionTag(
      bankQuestionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_question_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $BankQuestionTagsTable createAlias(String alias) {
    return $BankQuestionTagsTable(attachedDatabase, alias);
  }
}

class BankQuestionTag extends DataClass implements Insertable<BankQuestionTag> {
  final String bankQuestionId;
  final String tagId;
  const BankQuestionTag({required this.bankQuestionId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bank_question_id'] = Variable<String>(bankQuestionId);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  BankQuestionTagsCompanion toCompanion(bool nullToAbsent) {
    return BankQuestionTagsCompanion(
      bankQuestionId: Value(bankQuestionId),
      tagId: Value(tagId),
    );
  }

  factory BankQuestionTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankQuestionTag(
      bankQuestionId: serializer.fromJson<String>(json['bankQuestionId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bankQuestionId': serializer.toJson<String>(bankQuestionId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  BankQuestionTag copyWith({String? bankQuestionId, String? tagId}) =>
      BankQuestionTag(
        bankQuestionId: bankQuestionId ?? this.bankQuestionId,
        tagId: tagId ?? this.tagId,
      );
  BankQuestionTag copyWithCompanion(BankQuestionTagsCompanion data) {
    return BankQuestionTag(
      bankQuestionId: data.bankQuestionId.present
          ? data.bankQuestionId.value
          : this.bankQuestionId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankQuestionTag(')
          ..write('bankQuestionId: $bankQuestionId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bankQuestionId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankQuestionTag &&
          other.bankQuestionId == this.bankQuestionId &&
          other.tagId == this.tagId);
}

class BankQuestionTagsCompanion extends UpdateCompanion<BankQuestionTag> {
  final Value<String> bankQuestionId;
  final Value<String> tagId;
  final Value<int> rowid;
  const BankQuestionTagsCompanion({
    this.bankQuestionId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BankQuestionTagsCompanion.insert({
    required String bankQuestionId,
    required String tagId,
    this.rowid = const Value.absent(),
  }) : bankQuestionId = Value(bankQuestionId),
       tagId = Value(tagId);
  static Insertable<BankQuestionTag> custom({
    Expression<String>? bankQuestionId,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bankQuestionId != null) 'bank_question_id': bankQuestionId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BankQuestionTagsCompanion copyWith({
    Value<String>? bankQuestionId,
    Value<String>? tagId,
    Value<int>? rowid,
  }) {
    return BankQuestionTagsCompanion(
      bankQuestionId: bankQuestionId ?? this.bankQuestionId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bankQuestionId.present) {
      map['bank_question_id'] = Variable<String>(bankQuestionId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankQuestionTagsCompanion(')
          ..write('bankQuestionId: $bankQuestionId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamSetTagsTable extends ExamSetTags
    with TableInfo<$ExamSetTagsTable, ExamSetTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamSetTagsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tag (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [examSetId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_set_tag';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamSetTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exam_set_id')) {
      context.handle(
        _examSetIdMeta,
        examSetId.isAcceptableOrUnknown(data['exam_set_id']!, _examSetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examSetIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {examSetId, tagId};
  @override
  ExamSetTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamSetTag(
      examSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_set_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $ExamSetTagsTable createAlias(String alias) {
    return $ExamSetTagsTable(attachedDatabase, alias);
  }
}

class ExamSetTag extends DataClass implements Insertable<ExamSetTag> {
  final String examSetId;
  final String tagId;
  const ExamSetTag({required this.examSetId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exam_set_id'] = Variable<String>(examSetId);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  ExamSetTagsCompanion toCompanion(bool nullToAbsent) {
    return ExamSetTagsCompanion(
      examSetId: Value(examSetId),
      tagId: Value(tagId),
    );
  }

  factory ExamSetTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamSetTag(
      examSetId: serializer.fromJson<String>(json['examSetId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'examSetId': serializer.toJson<String>(examSetId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  ExamSetTag copyWith({String? examSetId, String? tagId}) => ExamSetTag(
    examSetId: examSetId ?? this.examSetId,
    tagId: tagId ?? this.tagId,
  );
  ExamSetTag copyWithCompanion(ExamSetTagsCompanion data) {
    return ExamSetTag(
      examSetId: data.examSetId.present ? data.examSetId.value : this.examSetId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamSetTag(')
          ..write('examSetId: $examSetId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(examSetId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamSetTag &&
          other.examSetId == this.examSetId &&
          other.tagId == this.tagId);
}

class ExamSetTagsCompanion extends UpdateCompanion<ExamSetTag> {
  final Value<String> examSetId;
  final Value<String> tagId;
  final Value<int> rowid;
  const ExamSetTagsCompanion({
    this.examSetId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamSetTagsCompanion.insert({
    required String examSetId,
    required String tagId,
    this.rowid = const Value.absent(),
  }) : examSetId = Value(examSetId),
       tagId = Value(tagId);
  static Insertable<ExamSetTag> custom({
    Expression<String>? examSetId,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (examSetId != null) 'exam_set_id': examSetId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamSetTagsCompanion copyWith({
    Value<String>? examSetId,
    Value<String>? tagId,
    Value<int>? rowid,
  }) {
    return ExamSetTagsCompanion(
      examSetId: examSetId ?? this.examSetId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (examSetId.present) {
      map['exam_set_id'] = Variable<String>(examSetId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamSetTagsCompanion(')
          ..write('examSetId: $examSetId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrintHeadersTable extends PrintHeaders
    with TableInfo<$PrintHeadersTable, PrintHeaderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrintHeadersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _departmentMeta = const VerificationMeta(
    'department',
  );
  @override
  late final GeneratedColumn<String> department = GeneratedColumn<String>(
    'department',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schoolMeta = const VerificationMeta('school');
  @override
  late final GeneratedColumn<String> school = GeneratedColumn<String>(
    'school',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupNameMeta = const VerificationMeta(
    'groupName',
  );
  @override
  late final GeneratedColumn<String> groupName = GeneratedColumn<String>(
    'group_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schoolYearMeta = const VerificationMeta(
    'schoolYear',
  );
  @override
  late final GeneratedColumn<String> schoolYear = GeneratedColumn<String>(
    'school_year',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    department,
    school,
    groupName,
    schoolYear,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'print_header';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrintHeaderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('department')) {
      context.handle(
        _departmentMeta,
        department.isAcceptableOrUnknown(data['department']!, _departmentMeta),
      );
    }
    if (data.containsKey('school')) {
      context.handle(
        _schoolMeta,
        school.isAcceptableOrUnknown(data['school']!, _schoolMeta),
      );
    }
    if (data.containsKey('group_name')) {
      context.handle(
        _groupNameMeta,
        groupName.isAcceptableOrUnknown(data['group_name']!, _groupNameMeta),
      );
    }
    if (data.containsKey('school_year')) {
      context.handle(
        _schoolYearMeta,
        schoolYear.isAcceptableOrUnknown(data['school_year']!, _schoolYearMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrintHeaderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrintHeaderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      department: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department'],
      ),
      school: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school'],
      ),
      groupName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_name'],
      ),
      schoolYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school_year'],
      ),
    );
  }

  @override
  $PrintHeadersTable createAlias(String alias) {
    return $PrintHeadersTable(attachedDatabase, alias);
  }
}

class PrintHeaderRow extends DataClass implements Insertable<PrintHeaderRow> {
  final int id;
  final String? department;
  final String? school;
  final String? groupName;
  final String? schoolYear;
  const PrintHeaderRow({
    required this.id,
    this.department,
    this.school,
    this.groupName,
    this.schoolYear,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || department != null) {
      map['department'] = Variable<String>(department);
    }
    if (!nullToAbsent || school != null) {
      map['school'] = Variable<String>(school);
    }
    if (!nullToAbsent || groupName != null) {
      map['group_name'] = Variable<String>(groupName);
    }
    if (!nullToAbsent || schoolYear != null) {
      map['school_year'] = Variable<String>(schoolYear);
    }
    return map;
  }

  PrintHeadersCompanion toCompanion(bool nullToAbsent) {
    return PrintHeadersCompanion(
      id: Value(id),
      department: department == null && nullToAbsent
          ? const Value.absent()
          : Value(department),
      school: school == null && nullToAbsent
          ? const Value.absent()
          : Value(school),
      groupName: groupName == null && nullToAbsent
          ? const Value.absent()
          : Value(groupName),
      schoolYear: schoolYear == null && nullToAbsent
          ? const Value.absent()
          : Value(schoolYear),
    );
  }

  factory PrintHeaderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrintHeaderRow(
      id: serializer.fromJson<int>(json['id']),
      department: serializer.fromJson<String?>(json['department']),
      school: serializer.fromJson<String?>(json['school']),
      groupName: serializer.fromJson<String?>(json['groupName']),
      schoolYear: serializer.fromJson<String?>(json['schoolYear']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'department': serializer.toJson<String?>(department),
      'school': serializer.toJson<String?>(school),
      'groupName': serializer.toJson<String?>(groupName),
      'schoolYear': serializer.toJson<String?>(schoolYear),
    };
  }

  PrintHeaderRow copyWith({
    int? id,
    Value<String?> department = const Value.absent(),
    Value<String?> school = const Value.absent(),
    Value<String?> groupName = const Value.absent(),
    Value<String?> schoolYear = const Value.absent(),
  }) => PrintHeaderRow(
    id: id ?? this.id,
    department: department.present ? department.value : this.department,
    school: school.present ? school.value : this.school,
    groupName: groupName.present ? groupName.value : this.groupName,
    schoolYear: schoolYear.present ? schoolYear.value : this.schoolYear,
  );
  PrintHeaderRow copyWithCompanion(PrintHeadersCompanion data) {
    return PrintHeaderRow(
      id: data.id.present ? data.id.value : this.id,
      department: data.department.present
          ? data.department.value
          : this.department,
      school: data.school.present ? data.school.value : this.school,
      groupName: data.groupName.present ? data.groupName.value : this.groupName,
      schoolYear: data.schoolYear.present
          ? data.schoolYear.value
          : this.schoolYear,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrintHeaderRow(')
          ..write('id: $id, ')
          ..write('department: $department, ')
          ..write('school: $school, ')
          ..write('groupName: $groupName, ')
          ..write('schoolYear: $schoolYear')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, department, school, groupName, schoolYear);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrintHeaderRow &&
          other.id == this.id &&
          other.department == this.department &&
          other.school == this.school &&
          other.groupName == this.groupName &&
          other.schoolYear == this.schoolYear);
}

class PrintHeadersCompanion extends UpdateCompanion<PrintHeaderRow> {
  final Value<int> id;
  final Value<String?> department;
  final Value<String?> school;
  final Value<String?> groupName;
  final Value<String?> schoolYear;
  const PrintHeadersCompanion({
    this.id = const Value.absent(),
    this.department = const Value.absent(),
    this.school = const Value.absent(),
    this.groupName = const Value.absent(),
    this.schoolYear = const Value.absent(),
  });
  PrintHeadersCompanion.insert({
    this.id = const Value.absent(),
    this.department = const Value.absent(),
    this.school = const Value.absent(),
    this.groupName = const Value.absent(),
    this.schoolYear = const Value.absent(),
  });
  static Insertable<PrintHeaderRow> custom({
    Expression<int>? id,
    Expression<String>? department,
    Expression<String>? school,
    Expression<String>? groupName,
    Expression<String>? schoolYear,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (department != null) 'department': department,
      if (school != null) 'school': school,
      if (groupName != null) 'group_name': groupName,
      if (schoolYear != null) 'school_year': schoolYear,
    });
  }

  PrintHeadersCompanion copyWith({
    Value<int>? id,
    Value<String?>? department,
    Value<String?>? school,
    Value<String?>? groupName,
    Value<String?>? schoolYear,
  }) {
    return PrintHeadersCompanion(
      id: id ?? this.id,
      department: department ?? this.department,
      school: school ?? this.school,
      groupName: groupName ?? this.groupName,
      schoolYear: schoolYear ?? this.schoolYear,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (department.present) {
      map['department'] = Variable<String>(department.value);
    }
    if (school.present) {
      map['school'] = Variable<String>(school.value);
    }
    if (groupName.present) {
      map['group_name'] = Variable<String>(groupName.value);
    }
    if (schoolYear.present) {
      map['school_year'] = Variable<String>(schoolYear.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrintHeadersCompanion(')
          ..write('id: $id, ')
          ..write('department: $department, ')
          ..write('school: $school, ')
          ..write('groupName: $groupName, ')
          ..write('schoolYear: $schoolYear')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradingSoundMeta = const VerificationMeta(
    'gradingSound',
  );
  @override
  late final GeneratedColumn<bool> gradingSound = GeneratedColumn<bool>(
    'grading_sound',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("grading_sound" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _gradingVibrationMeta = const VerificationMeta(
    'gradingVibration',
  );
  @override
  late final GeneratedColumn<bool> gradingVibration = GeneratedColumn<bool>(
    'grading_vibration',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("grading_vibration" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _onboardingDoneMeta = const VerificationMeta(
    'onboardingDone',
  );
  @override
  late final GeneratedColumn<bool> onboardingDone = GeneratedColumn<bool>(
    'onboarding_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _gradingAutoAdvanceMeta =
      const VerificationMeta('gradingAutoAdvance');
  @override
  late final GeneratedColumn<bool> gradingAutoAdvance = GeneratedColumn<bool>(
    'grading_auto_advance',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("grading_auto_advance" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _defaultMaxScoreMeta = const VerificationMeta(
    'defaultMaxScore',
  );
  @override
  late final GeneratedColumn<double> defaultMaxScore = GeneratedColumn<double>(
    'default_max_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _defaultRoundingStepMeta =
      const VerificationMeta('defaultRoundingStep');
  @override
  late final GeneratedColumn<double> defaultRoundingStep =
      GeneratedColumn<double>(
        'default_rounding_step',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.25),
      );
  static const VerificationMeta _defaultVariantCountMeta =
      const VerificationMeta('defaultVariantCount');
  @override
  late final GeneratedColumn<int> defaultVariantCount = GeneratedColumn<int>(
    'default_variant_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _defaultPdfFontSizeMeta =
      const VerificationMeta('defaultPdfFontSize');
  @override
  late final GeneratedColumn<double> defaultPdfFontSize =
      GeneratedColumn<double>(
        'default_pdf_font_size',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(12),
      );
  static const VerificationMeta _crashReportsMeta = const VerificationMeta(
    'crashReports',
  );
  @override
  late final GeneratedColumn<bool> crashReports = GeneratedColumn<bool>(
    'crash_reports',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("crash_reports" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _bankFilterTagIdsMeta = const VerificationMeta(
    'bankFilterTagIds',
  );
  @override
  late final GeneratedColumn<String> bankFilterTagIds = GeneratedColumn<String>(
    'bank_filter_tag_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BankSort, String> bankSort =
      GeneratedColumn<String>(
        'bank_sort',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(BankSort.recentlyEdited.name),
      ).withConverter<BankSort>($AppSettingsTable.$converterbankSort);
  static const VerificationMeta _bankGroupByMeta = const VerificationMeta(
    'bankGroupBy',
  );
  @override
  late final GeneratedColumn<String> bankGroupBy = GeneratedColumn<String>(
    'bank_group_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _examFilterTagIdsMeta = const VerificationMeta(
    'examFilterTagIds',
  );
  @override
  late final GeneratedColumn<String> examFilterTagIds = GeneratedColumn<String>(
    'exam_filter_tag_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExamSort, String> examSort =
      GeneratedColumn<String>(
        'exam_sort',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ExamSort.recentlyEdited.name),
      ).withConverter<ExamSort>($AppSettingsTable.$converterexamSort);
  static const VerificationMeta _examGroupByMeta = const VerificationMeta(
    'examGroupBy',
  );
  @override
  late final GeneratedColumn<String> examGroupBy = GeneratedColumn<String>(
    'exam_group_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gradingSound,
    gradingVibration,
    onboardingDone,
    gradingAutoAdvance,
    defaultMaxScore,
    defaultRoundingStep,
    defaultVariantCount,
    defaultPdfFontSize,
    crashReports,
    bankFilterTagIds,
    bankSort,
    bankGroupBy,
    examFilterTagIds,
    examSort,
    examGroupBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_setting';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('grading_sound')) {
      context.handle(
        _gradingSoundMeta,
        gradingSound.isAcceptableOrUnknown(
          data['grading_sound']!,
          _gradingSoundMeta,
        ),
      );
    }
    if (data.containsKey('grading_vibration')) {
      context.handle(
        _gradingVibrationMeta,
        gradingVibration.isAcceptableOrUnknown(
          data['grading_vibration']!,
          _gradingVibrationMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_done')) {
      context.handle(
        _onboardingDoneMeta,
        onboardingDone.isAcceptableOrUnknown(
          data['onboarding_done']!,
          _onboardingDoneMeta,
        ),
      );
    }
    if (data.containsKey('grading_auto_advance')) {
      context.handle(
        _gradingAutoAdvanceMeta,
        gradingAutoAdvance.isAcceptableOrUnknown(
          data['grading_auto_advance']!,
          _gradingAutoAdvanceMeta,
        ),
      );
    }
    if (data.containsKey('default_max_score')) {
      context.handle(
        _defaultMaxScoreMeta,
        defaultMaxScore.isAcceptableOrUnknown(
          data['default_max_score']!,
          _defaultMaxScoreMeta,
        ),
      );
    }
    if (data.containsKey('default_rounding_step')) {
      context.handle(
        _defaultRoundingStepMeta,
        defaultRoundingStep.isAcceptableOrUnknown(
          data['default_rounding_step']!,
          _defaultRoundingStepMeta,
        ),
      );
    }
    if (data.containsKey('default_variant_count')) {
      context.handle(
        _defaultVariantCountMeta,
        defaultVariantCount.isAcceptableOrUnknown(
          data['default_variant_count']!,
          _defaultVariantCountMeta,
        ),
      );
    }
    if (data.containsKey('default_pdf_font_size')) {
      context.handle(
        _defaultPdfFontSizeMeta,
        defaultPdfFontSize.isAcceptableOrUnknown(
          data['default_pdf_font_size']!,
          _defaultPdfFontSizeMeta,
        ),
      );
    }
    if (data.containsKey('crash_reports')) {
      context.handle(
        _crashReportsMeta,
        crashReports.isAcceptableOrUnknown(
          data['crash_reports']!,
          _crashReportsMeta,
        ),
      );
    }
    if (data.containsKey('bank_filter_tag_ids')) {
      context.handle(
        _bankFilterTagIdsMeta,
        bankFilterTagIds.isAcceptableOrUnknown(
          data['bank_filter_tag_ids']!,
          _bankFilterTagIdsMeta,
        ),
      );
    }
    if (data.containsKey('bank_group_by')) {
      context.handle(
        _bankGroupByMeta,
        bankGroupBy.isAcceptableOrUnknown(
          data['bank_group_by']!,
          _bankGroupByMeta,
        ),
      );
    }
    if (data.containsKey('exam_filter_tag_ids')) {
      context.handle(
        _examFilterTagIdsMeta,
        examFilterTagIds.isAcceptableOrUnknown(
          data['exam_filter_tag_ids']!,
          _examFilterTagIdsMeta,
        ),
      );
    }
    if (data.containsKey('exam_group_by')) {
      context.handle(
        _examGroupByMeta,
        examGroupBy.isAcceptableOrUnknown(
          data['exam_group_by']!,
          _examGroupByMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      gradingSound: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}grading_sound'],
      )!,
      gradingVibration: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}grading_vibration'],
      )!,
      onboardingDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_done'],
      )!,
      gradingAutoAdvance: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}grading_auto_advance'],
      )!,
      defaultMaxScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_max_score'],
      )!,
      defaultRoundingStep: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_rounding_step'],
      )!,
      defaultVariantCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_variant_count'],
      )!,
      defaultPdfFontSize: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_pdf_font_size'],
      )!,
      crashReports: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}crash_reports'],
      )!,
      bankFilterTagIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_filter_tag_ids'],
      )!,
      bankSort: $AppSettingsTable.$converterbankSort.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}bank_sort'],
        )!,
      ),
      bankGroupBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_group_by'],
      ),
      examFilterTagIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_filter_tag_ids'],
      )!,
      examSort: $AppSettingsTable.$converterexamSort.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}exam_sort'],
        )!,
      ),
      examGroupBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_group_by'],
      ),
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BankSort, String, String> $converterbankSort =
      const EnumNameConverter<BankSort>(BankSort.values);
  static JsonTypeConverter2<ExamSort, String, String> $converterexamSort =
      const EnumNameConverter<ExamSort>(ExamSort.values);
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final int id;
  final bool gradingSound;
  final bool gradingVibration;

  /// v10 (US-33): the three intro screens were seen once (finished or
  /// skipped); they no longer open by themselves.
  final bool onboardingDone;

  /// v11 (US-34): "Tự chuyển phiếu tiếp sau 2 giây".
  final bool gradingAutoAdvance;

  /// v11 (US-34): "Mặc định cho bộ đề mới", copied into each new set.
  final double defaultMaxScore;
  final double defaultRoundingStep;
  final int defaultVariantCount;
  final double defaultPdfFontSize;

  /// v12 (US-35): "Gửi báo lỗi tự động"; on until the teacher turns it off.
  final bool crashReports;

  /// v13 (US-48): filter, sort and grouping of the question bank (K01, K02).
  /// Tag ids as a JSON array; the group is a tag group id, null for none.
  final String bankFilterTagIds;
  final BankSort bankSort;
  final String? bankGroupBy;

  /// v14 (US-52): independent of the question bank.
  final String examFilterTagIds;
  final ExamSort examSort;
  final String? examGroupBy;
  const AppSettingRow({
    required this.id,
    required this.gradingSound,
    required this.gradingVibration,
    required this.onboardingDone,
    required this.gradingAutoAdvance,
    required this.defaultMaxScore,
    required this.defaultRoundingStep,
    required this.defaultVariantCount,
    required this.defaultPdfFontSize,
    required this.crashReports,
    required this.bankFilterTagIds,
    required this.bankSort,
    this.bankGroupBy,
    required this.examFilterTagIds,
    required this.examSort,
    this.examGroupBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['grading_sound'] = Variable<bool>(gradingSound);
    map['grading_vibration'] = Variable<bool>(gradingVibration);
    map['onboarding_done'] = Variable<bool>(onboardingDone);
    map['grading_auto_advance'] = Variable<bool>(gradingAutoAdvance);
    map['default_max_score'] = Variable<double>(defaultMaxScore);
    map['default_rounding_step'] = Variable<double>(defaultRoundingStep);
    map['default_variant_count'] = Variable<int>(defaultVariantCount);
    map['default_pdf_font_size'] = Variable<double>(defaultPdfFontSize);
    map['crash_reports'] = Variable<bool>(crashReports);
    map['bank_filter_tag_ids'] = Variable<String>(bankFilterTagIds);
    {
      map['bank_sort'] = Variable<String>(
        $AppSettingsTable.$converterbankSort.toSql(bankSort),
      );
    }
    if (!nullToAbsent || bankGroupBy != null) {
      map['bank_group_by'] = Variable<String>(bankGroupBy);
    }
    map['exam_filter_tag_ids'] = Variable<String>(examFilterTagIds);
    {
      map['exam_sort'] = Variable<String>(
        $AppSettingsTable.$converterexamSort.toSql(examSort),
      );
    }
    if (!nullToAbsent || examGroupBy != null) {
      map['exam_group_by'] = Variable<String>(examGroupBy);
    }
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      gradingSound: Value(gradingSound),
      gradingVibration: Value(gradingVibration),
      onboardingDone: Value(onboardingDone),
      gradingAutoAdvance: Value(gradingAutoAdvance),
      defaultMaxScore: Value(defaultMaxScore),
      defaultRoundingStep: Value(defaultRoundingStep),
      defaultVariantCount: Value(defaultVariantCount),
      defaultPdfFontSize: Value(defaultPdfFontSize),
      crashReports: Value(crashReports),
      bankFilterTagIds: Value(bankFilterTagIds),
      bankSort: Value(bankSort),
      bankGroupBy: bankGroupBy == null && nullToAbsent
          ? const Value.absent()
          : Value(bankGroupBy),
      examFilterTagIds: Value(examFilterTagIds),
      examSort: Value(examSort),
      examGroupBy: examGroupBy == null && nullToAbsent
          ? const Value.absent()
          : Value(examGroupBy),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      id: serializer.fromJson<int>(json['id']),
      gradingSound: serializer.fromJson<bool>(json['gradingSound']),
      gradingVibration: serializer.fromJson<bool>(json['gradingVibration']),
      onboardingDone: serializer.fromJson<bool>(json['onboardingDone']),
      gradingAutoAdvance: serializer.fromJson<bool>(json['gradingAutoAdvance']),
      defaultMaxScore: serializer.fromJson<double>(json['defaultMaxScore']),
      defaultRoundingStep: serializer.fromJson<double>(
        json['defaultRoundingStep'],
      ),
      defaultVariantCount: serializer.fromJson<int>(
        json['defaultVariantCount'],
      ),
      defaultPdfFontSize: serializer.fromJson<double>(
        json['defaultPdfFontSize'],
      ),
      crashReports: serializer.fromJson<bool>(json['crashReports']),
      bankFilterTagIds: serializer.fromJson<String>(json['bankFilterTagIds']),
      bankSort: $AppSettingsTable.$converterbankSort.fromJson(
        serializer.fromJson<String>(json['bankSort']),
      ),
      bankGroupBy: serializer.fromJson<String?>(json['bankGroupBy']),
      examFilterTagIds: serializer.fromJson<String>(json['examFilterTagIds']),
      examSort: $AppSettingsTable.$converterexamSort.fromJson(
        serializer.fromJson<String>(json['examSort']),
      ),
      examGroupBy: serializer.fromJson<String?>(json['examGroupBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'gradingSound': serializer.toJson<bool>(gradingSound),
      'gradingVibration': serializer.toJson<bool>(gradingVibration),
      'onboardingDone': serializer.toJson<bool>(onboardingDone),
      'gradingAutoAdvance': serializer.toJson<bool>(gradingAutoAdvance),
      'defaultMaxScore': serializer.toJson<double>(defaultMaxScore),
      'defaultRoundingStep': serializer.toJson<double>(defaultRoundingStep),
      'defaultVariantCount': serializer.toJson<int>(defaultVariantCount),
      'defaultPdfFontSize': serializer.toJson<double>(defaultPdfFontSize),
      'crashReports': serializer.toJson<bool>(crashReports),
      'bankFilterTagIds': serializer.toJson<String>(bankFilterTagIds),
      'bankSort': serializer.toJson<String>(
        $AppSettingsTable.$converterbankSort.toJson(bankSort),
      ),
      'bankGroupBy': serializer.toJson<String?>(bankGroupBy),
      'examFilterTagIds': serializer.toJson<String>(examFilterTagIds),
      'examSort': serializer.toJson<String>(
        $AppSettingsTable.$converterexamSort.toJson(examSort),
      ),
      'examGroupBy': serializer.toJson<String?>(examGroupBy),
    };
  }

  AppSettingRow copyWith({
    int? id,
    bool? gradingSound,
    bool? gradingVibration,
    bool? onboardingDone,
    bool? gradingAutoAdvance,
    double? defaultMaxScore,
    double? defaultRoundingStep,
    int? defaultVariantCount,
    double? defaultPdfFontSize,
    bool? crashReports,
    String? bankFilterTagIds,
    BankSort? bankSort,
    Value<String?> bankGroupBy = const Value.absent(),
    String? examFilterTagIds,
    ExamSort? examSort,
    Value<String?> examGroupBy = const Value.absent(),
  }) => AppSettingRow(
    id: id ?? this.id,
    gradingSound: gradingSound ?? this.gradingSound,
    gradingVibration: gradingVibration ?? this.gradingVibration,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    gradingAutoAdvance: gradingAutoAdvance ?? this.gradingAutoAdvance,
    defaultMaxScore: defaultMaxScore ?? this.defaultMaxScore,
    defaultRoundingStep: defaultRoundingStep ?? this.defaultRoundingStep,
    defaultVariantCount: defaultVariantCount ?? this.defaultVariantCount,
    defaultPdfFontSize: defaultPdfFontSize ?? this.defaultPdfFontSize,
    crashReports: crashReports ?? this.crashReports,
    bankFilterTagIds: bankFilterTagIds ?? this.bankFilterTagIds,
    bankSort: bankSort ?? this.bankSort,
    bankGroupBy: bankGroupBy.present ? bankGroupBy.value : this.bankGroupBy,
    examFilterTagIds: examFilterTagIds ?? this.examFilterTagIds,
    examSort: examSort ?? this.examSort,
    examGroupBy: examGroupBy.present ? examGroupBy.value : this.examGroupBy,
  );
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      id: data.id.present ? data.id.value : this.id,
      gradingSound: data.gradingSound.present
          ? data.gradingSound.value
          : this.gradingSound,
      gradingVibration: data.gradingVibration.present
          ? data.gradingVibration.value
          : this.gradingVibration,
      onboardingDone: data.onboardingDone.present
          ? data.onboardingDone.value
          : this.onboardingDone,
      gradingAutoAdvance: data.gradingAutoAdvance.present
          ? data.gradingAutoAdvance.value
          : this.gradingAutoAdvance,
      defaultMaxScore: data.defaultMaxScore.present
          ? data.defaultMaxScore.value
          : this.defaultMaxScore,
      defaultRoundingStep: data.defaultRoundingStep.present
          ? data.defaultRoundingStep.value
          : this.defaultRoundingStep,
      defaultVariantCount: data.defaultVariantCount.present
          ? data.defaultVariantCount.value
          : this.defaultVariantCount,
      defaultPdfFontSize: data.defaultPdfFontSize.present
          ? data.defaultPdfFontSize.value
          : this.defaultPdfFontSize,
      crashReports: data.crashReports.present
          ? data.crashReports.value
          : this.crashReports,
      bankFilterTagIds: data.bankFilterTagIds.present
          ? data.bankFilterTagIds.value
          : this.bankFilterTagIds,
      bankSort: data.bankSort.present ? data.bankSort.value : this.bankSort,
      bankGroupBy: data.bankGroupBy.present
          ? data.bankGroupBy.value
          : this.bankGroupBy,
      examFilterTagIds: data.examFilterTagIds.present
          ? data.examFilterTagIds.value
          : this.examFilterTagIds,
      examSort: data.examSort.present ? data.examSort.value : this.examSort,
      examGroupBy: data.examGroupBy.present
          ? data.examGroupBy.value
          : this.examGroupBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('id: $id, ')
          ..write('gradingSound: $gradingSound, ')
          ..write('gradingVibration: $gradingVibration, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('gradingAutoAdvance: $gradingAutoAdvance, ')
          ..write('defaultMaxScore: $defaultMaxScore, ')
          ..write('defaultRoundingStep: $defaultRoundingStep, ')
          ..write('defaultVariantCount: $defaultVariantCount, ')
          ..write('defaultPdfFontSize: $defaultPdfFontSize, ')
          ..write('crashReports: $crashReports, ')
          ..write('bankFilterTagIds: $bankFilterTagIds, ')
          ..write('bankSort: $bankSort, ')
          ..write('bankGroupBy: $bankGroupBy, ')
          ..write('examFilterTagIds: $examFilterTagIds, ')
          ..write('examSort: $examSort, ')
          ..write('examGroupBy: $examGroupBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gradingSound,
    gradingVibration,
    onboardingDone,
    gradingAutoAdvance,
    defaultMaxScore,
    defaultRoundingStep,
    defaultVariantCount,
    defaultPdfFontSize,
    crashReports,
    bankFilterTagIds,
    bankSort,
    bankGroupBy,
    examFilterTagIds,
    examSort,
    examGroupBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.id == this.id &&
          other.gradingSound == this.gradingSound &&
          other.gradingVibration == this.gradingVibration &&
          other.onboardingDone == this.onboardingDone &&
          other.gradingAutoAdvance == this.gradingAutoAdvance &&
          other.defaultMaxScore == this.defaultMaxScore &&
          other.defaultRoundingStep == this.defaultRoundingStep &&
          other.defaultVariantCount == this.defaultVariantCount &&
          other.defaultPdfFontSize == this.defaultPdfFontSize &&
          other.crashReports == this.crashReports &&
          other.bankFilterTagIds == this.bankFilterTagIds &&
          other.bankSort == this.bankSort &&
          other.bankGroupBy == this.bankGroupBy &&
          other.examFilterTagIds == this.examFilterTagIds &&
          other.examSort == this.examSort &&
          other.examGroupBy == this.examGroupBy);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<int> id;
  final Value<bool> gradingSound;
  final Value<bool> gradingVibration;
  final Value<bool> onboardingDone;
  final Value<bool> gradingAutoAdvance;
  final Value<double> defaultMaxScore;
  final Value<double> defaultRoundingStep;
  final Value<int> defaultVariantCount;
  final Value<double> defaultPdfFontSize;
  final Value<bool> crashReports;
  final Value<String> bankFilterTagIds;
  final Value<BankSort> bankSort;
  final Value<String?> bankGroupBy;
  final Value<String> examFilterTagIds;
  final Value<ExamSort> examSort;
  final Value<String?> examGroupBy;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.gradingSound = const Value.absent(),
    this.gradingVibration = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.gradingAutoAdvance = const Value.absent(),
    this.defaultMaxScore = const Value.absent(),
    this.defaultRoundingStep = const Value.absent(),
    this.defaultVariantCount = const Value.absent(),
    this.defaultPdfFontSize = const Value.absent(),
    this.crashReports = const Value.absent(),
    this.bankFilterTagIds = const Value.absent(),
    this.bankSort = const Value.absent(),
    this.bankGroupBy = const Value.absent(),
    this.examFilterTagIds = const Value.absent(),
    this.examSort = const Value.absent(),
    this.examGroupBy = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.gradingSound = const Value.absent(),
    this.gradingVibration = const Value.absent(),
    this.onboardingDone = const Value.absent(),
    this.gradingAutoAdvance = const Value.absent(),
    this.defaultMaxScore = const Value.absent(),
    this.defaultRoundingStep = const Value.absent(),
    this.defaultVariantCount = const Value.absent(),
    this.defaultPdfFontSize = const Value.absent(),
    this.crashReports = const Value.absent(),
    this.bankFilterTagIds = const Value.absent(),
    this.bankSort = const Value.absent(),
    this.bankGroupBy = const Value.absent(),
    this.examFilterTagIds = const Value.absent(),
    this.examSort = const Value.absent(),
    this.examGroupBy = const Value.absent(),
  });
  static Insertable<AppSettingRow> custom({
    Expression<int>? id,
    Expression<bool>? gradingSound,
    Expression<bool>? gradingVibration,
    Expression<bool>? onboardingDone,
    Expression<bool>? gradingAutoAdvance,
    Expression<double>? defaultMaxScore,
    Expression<double>? defaultRoundingStep,
    Expression<int>? defaultVariantCount,
    Expression<double>? defaultPdfFontSize,
    Expression<bool>? crashReports,
    Expression<String>? bankFilterTagIds,
    Expression<String>? bankSort,
    Expression<String>? bankGroupBy,
    Expression<String>? examFilterTagIds,
    Expression<String>? examSort,
    Expression<String>? examGroupBy,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gradingSound != null) 'grading_sound': gradingSound,
      if (gradingVibration != null) 'grading_vibration': gradingVibration,
      if (onboardingDone != null) 'onboarding_done': onboardingDone,
      if (gradingAutoAdvance != null)
        'grading_auto_advance': gradingAutoAdvance,
      if (defaultMaxScore != null) 'default_max_score': defaultMaxScore,
      if (defaultRoundingStep != null)
        'default_rounding_step': defaultRoundingStep,
      if (defaultVariantCount != null)
        'default_variant_count': defaultVariantCount,
      if (defaultPdfFontSize != null)
        'default_pdf_font_size': defaultPdfFontSize,
      if (crashReports != null) 'crash_reports': crashReports,
      if (bankFilterTagIds != null) 'bank_filter_tag_ids': bankFilterTagIds,
      if (bankSort != null) 'bank_sort': bankSort,
      if (bankGroupBy != null) 'bank_group_by': bankGroupBy,
      if (examFilterTagIds != null) 'exam_filter_tag_ids': examFilterTagIds,
      if (examSort != null) 'exam_sort': examSort,
      if (examGroupBy != null) 'exam_group_by': examGroupBy,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<bool>? gradingSound,
    Value<bool>? gradingVibration,
    Value<bool>? onboardingDone,
    Value<bool>? gradingAutoAdvance,
    Value<double>? defaultMaxScore,
    Value<double>? defaultRoundingStep,
    Value<int>? defaultVariantCount,
    Value<double>? defaultPdfFontSize,
    Value<bool>? crashReports,
    Value<String>? bankFilterTagIds,
    Value<BankSort>? bankSort,
    Value<String?>? bankGroupBy,
    Value<String>? examFilterTagIds,
    Value<ExamSort>? examSort,
    Value<String?>? examGroupBy,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      gradingSound: gradingSound ?? this.gradingSound,
      gradingVibration: gradingVibration ?? this.gradingVibration,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      gradingAutoAdvance: gradingAutoAdvance ?? this.gradingAutoAdvance,
      defaultMaxScore: defaultMaxScore ?? this.defaultMaxScore,
      defaultRoundingStep: defaultRoundingStep ?? this.defaultRoundingStep,
      defaultVariantCount: defaultVariantCount ?? this.defaultVariantCount,
      defaultPdfFontSize: defaultPdfFontSize ?? this.defaultPdfFontSize,
      crashReports: crashReports ?? this.crashReports,
      bankFilterTagIds: bankFilterTagIds ?? this.bankFilterTagIds,
      bankSort: bankSort ?? this.bankSort,
      bankGroupBy: bankGroupBy ?? this.bankGroupBy,
      examFilterTagIds: examFilterTagIds ?? this.examFilterTagIds,
      examSort: examSort ?? this.examSort,
      examGroupBy: examGroupBy ?? this.examGroupBy,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (gradingSound.present) {
      map['grading_sound'] = Variable<bool>(gradingSound.value);
    }
    if (gradingVibration.present) {
      map['grading_vibration'] = Variable<bool>(gradingVibration.value);
    }
    if (onboardingDone.present) {
      map['onboarding_done'] = Variable<bool>(onboardingDone.value);
    }
    if (gradingAutoAdvance.present) {
      map['grading_auto_advance'] = Variable<bool>(gradingAutoAdvance.value);
    }
    if (defaultMaxScore.present) {
      map['default_max_score'] = Variable<double>(defaultMaxScore.value);
    }
    if (defaultRoundingStep.present) {
      map['default_rounding_step'] = Variable<double>(
        defaultRoundingStep.value,
      );
    }
    if (defaultVariantCount.present) {
      map['default_variant_count'] = Variable<int>(defaultVariantCount.value);
    }
    if (defaultPdfFontSize.present) {
      map['default_pdf_font_size'] = Variable<double>(defaultPdfFontSize.value);
    }
    if (crashReports.present) {
      map['crash_reports'] = Variable<bool>(crashReports.value);
    }
    if (bankFilterTagIds.present) {
      map['bank_filter_tag_ids'] = Variable<String>(bankFilterTagIds.value);
    }
    if (bankSort.present) {
      map['bank_sort'] = Variable<String>(
        $AppSettingsTable.$converterbankSort.toSql(bankSort.value),
      );
    }
    if (bankGroupBy.present) {
      map['bank_group_by'] = Variable<String>(bankGroupBy.value);
    }
    if (examFilterTagIds.present) {
      map['exam_filter_tag_ids'] = Variable<String>(examFilterTagIds.value);
    }
    if (examSort.present) {
      map['exam_sort'] = Variable<String>(
        $AppSettingsTable.$converterexamSort.toSql(examSort.value),
      );
    }
    if (examGroupBy.present) {
      map['exam_group_by'] = Variable<String>(examGroupBy.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('gradingSound: $gradingSound, ')
          ..write('gradingVibration: $gradingVibration, ')
          ..write('onboardingDone: $onboardingDone, ')
          ..write('gradingAutoAdvance: $gradingAutoAdvance, ')
          ..write('defaultMaxScore: $defaultMaxScore, ')
          ..write('defaultRoundingStep: $defaultRoundingStep, ')
          ..write('defaultVariantCount: $defaultVariantCount, ')
          ..write('defaultPdfFontSize: $defaultPdfFontSize, ')
          ..write('crashReports: $crashReports, ')
          ..write('bankFilterTagIds: $bankFilterTagIds, ')
          ..write('bankSort: $bankSort, ')
          ..write('bankGroupBy: $bankGroupBy, ')
          ..write('examFilterTagIds: $examFilterTagIds, ')
          ..write('examSort: $examSort, ')
          ..write('examGroupBy: $examGroupBy')
          ..write(')'))
        .toString();
  }
}

class $SchoolClassesTable extends SchoolClasses
    with TableInfo<$SchoolClassesTable, SchoolClassesData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchoolClassesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'school_classes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SchoolClassesData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SchoolClassesData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SchoolClassesData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $SchoolClassesTable createAlias(String alias) {
    return $SchoolClassesTable(attachedDatabase, alias);
  }
}

class SchoolClassesData extends DataClass
    implements Insertable<SchoolClassesData> {
  final String id;
  final String name;
  const SchoolClassesData({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  SchoolClassesCompanion toCompanion(bool nullToAbsent) {
    return SchoolClassesCompanion(id: Value(id), name: Value(name));
  }

  factory SchoolClassesData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SchoolClassesData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  SchoolClassesData copyWith({String? id, String? name}) =>
      SchoolClassesData(id: id ?? this.id, name: name ?? this.name);
  SchoolClassesData copyWithCompanion(SchoolClassesCompanion data) {
    return SchoolClassesData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SchoolClassesData(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SchoolClassesData &&
          other.id == this.id &&
          other.name == this.name);
}

class SchoolClassesCompanion extends UpdateCompanion<SchoolClassesData> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> rowid;
  const SchoolClassesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SchoolClassesCompanion.insert({
    required String id,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<SchoolClassesData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SchoolClassesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return SchoolClassesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchoolClassesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PupilsTable extends Pupils with TableInfo<$PupilsTable, Pupil> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PupilsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES school_classes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentCodeMeta = const VerificationMeta(
    'studentCode',
  );
  @override
  late final GeneratedColumn<String> studentCode = GeneratedColumn<String>(
    'student_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [classId, studentCode, fullName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pupils';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pupil> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('student_code')) {
      context.handle(
        _studentCodeMeta,
        studentCode.isAcceptableOrUnknown(
          data['student_code']!,
          _studentCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentCodeMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {classId, studentCode};
  @override
  Pupil map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pupil(
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      studentCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_code'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
    );
  }

  @override
  $PupilsTable createAlias(String alias) {
    return $PupilsTable(attachedDatabase, alias);
  }
}

class Pupil extends DataClass implements Insertable<Pupil> {
  final String classId;
  final String studentCode;
  final String fullName;
  const Pupil({
    required this.classId,
    required this.studentCode,
    required this.fullName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['class_id'] = Variable<String>(classId);
    map['student_code'] = Variable<String>(studentCode);
    map['full_name'] = Variable<String>(fullName);
    return map;
  }

  PupilsCompanion toCompanion(bool nullToAbsent) {
    return PupilsCompanion(
      classId: Value(classId),
      studentCode: Value(studentCode),
      fullName: Value(fullName),
    );
  }

  factory Pupil.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pupil(
      classId: serializer.fromJson<String>(json['classId']),
      studentCode: serializer.fromJson<String>(json['studentCode']),
      fullName: serializer.fromJson<String>(json['fullName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'classId': serializer.toJson<String>(classId),
      'studentCode': serializer.toJson<String>(studentCode),
      'fullName': serializer.toJson<String>(fullName),
    };
  }

  Pupil copyWith({String? classId, String? studentCode, String? fullName}) =>
      Pupil(
        classId: classId ?? this.classId,
        studentCode: studentCode ?? this.studentCode,
        fullName: fullName ?? this.fullName,
      );
  Pupil copyWithCompanion(PupilsCompanion data) {
    return Pupil(
      classId: data.classId.present ? data.classId.value : this.classId,
      studentCode: data.studentCode.present
          ? data.studentCode.value
          : this.studentCode,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pupil(')
          ..write('classId: $classId, ')
          ..write('studentCode: $studentCode, ')
          ..write('fullName: $fullName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(classId, studentCode, fullName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pupil &&
          other.classId == this.classId &&
          other.studentCode == this.studentCode &&
          other.fullName == this.fullName);
}

class PupilsCompanion extends UpdateCompanion<Pupil> {
  final Value<String> classId;
  final Value<String> studentCode;
  final Value<String> fullName;
  final Value<int> rowid;
  const PupilsCompanion({
    this.classId = const Value.absent(),
    this.studentCode = const Value.absent(),
    this.fullName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PupilsCompanion.insert({
    required String classId,
    required String studentCode,
    required String fullName,
    this.rowid = const Value.absent(),
  }) : classId = Value(classId),
       studentCode = Value(studentCode),
       fullName = Value(fullName);
  static Insertable<Pupil> custom({
    Expression<String>? classId,
    Expression<String>? studentCode,
    Expression<String>? fullName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (classId != null) 'class_id': classId,
      if (studentCode != null) 'student_code': studentCode,
      if (fullName != null) 'full_name': fullName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PupilsCompanion copyWith({
    Value<String>? classId,
    Value<String>? studentCode,
    Value<String>? fullName,
    Value<int>? rowid,
  }) {
    return PupilsCompanion(
      classId: classId ?? this.classId,
      studentCode: studentCode ?? this.studentCode,
      fullName: fullName ?? this.fullName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (studentCode.present) {
      map['student_code'] = Variable<String>(studentCode.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PupilsCompanion(')
          ..write('classId: $classId, ')
          ..write('studentCode: $studentCode, ')
          ..write('fullName: $fullName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamClassesTable extends ExamClasses
    with TableInfo<$ExamClassesTable, ExamClassesData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamClassesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES school_classes (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [examSetId, classId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_classes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamClassesData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exam_set_id')) {
      context.handle(
        _examSetIdMeta,
        examSetId.isAcceptableOrUnknown(data['exam_set_id']!, _examSetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examSetIdMeta);
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {examSetId, classId};
  @override
  ExamClassesData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamClassesData(
      examSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_set_id'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
    );
  }

  @override
  $ExamClassesTable createAlias(String alias) {
    return $ExamClassesTable(attachedDatabase, alias);
  }
}

class ExamClassesData extends DataClass implements Insertable<ExamClassesData> {
  final String examSetId;
  final String classId;
  const ExamClassesData({required this.examSetId, required this.classId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exam_set_id'] = Variable<String>(examSetId);
    map['class_id'] = Variable<String>(classId);
    return map;
  }

  ExamClassesCompanion toCompanion(bool nullToAbsent) {
    return ExamClassesCompanion(
      examSetId: Value(examSetId),
      classId: Value(classId),
    );
  }

  factory ExamClassesData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamClassesData(
      examSetId: serializer.fromJson<String>(json['examSetId']),
      classId: serializer.fromJson<String>(json['classId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'examSetId': serializer.toJson<String>(examSetId),
      'classId': serializer.toJson<String>(classId),
    };
  }

  ExamClassesData copyWith({String? examSetId, String? classId}) =>
      ExamClassesData(
        examSetId: examSetId ?? this.examSetId,
        classId: classId ?? this.classId,
      );
  ExamClassesData copyWithCompanion(ExamClassesCompanion data) {
    return ExamClassesData(
      examSetId: data.examSetId.present ? data.examSetId.value : this.examSetId,
      classId: data.classId.present ? data.classId.value : this.classId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamClassesData(')
          ..write('examSetId: $examSetId, ')
          ..write('classId: $classId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(examSetId, classId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamClassesData &&
          other.examSetId == this.examSetId &&
          other.classId == this.classId);
}

class ExamClassesCompanion extends UpdateCompanion<ExamClassesData> {
  final Value<String> examSetId;
  final Value<String> classId;
  final Value<int> rowid;
  const ExamClassesCompanion({
    this.examSetId = const Value.absent(),
    this.classId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamClassesCompanion.insert({
    required String examSetId,
    required String classId,
    this.rowid = const Value.absent(),
  }) : examSetId = Value(examSetId),
       classId = Value(classId);
  static Insertable<ExamClassesData> custom({
    Expression<String>? examSetId,
    Expression<String>? classId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (examSetId != null) 'exam_set_id': examSetId,
      if (classId != null) 'class_id': classId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamClassesCompanion copyWith({
    Value<String>? examSetId,
    Value<String>? classId,
    Value<int>? rowid,
  }) {
    return ExamClassesCompanion(
      examSetId: examSetId ?? this.examSetId,
      classId: classId ?? this.classId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (examSetId.present) {
      map['exam_set_id'] = Variable<String>(examSetId.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamClassesCompanion(')
          ..write('examSetId: $examSetId, ')
          ..write('classId: $classId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnswerChangesTable extends AnswerChanges
    with TableInfo<$AnswerChangesTable, AnswerChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnswerChangesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fromAnswerMeta = const VerificationMeta(
    'fromAnswer',
  );
  @override
  late final GeneratedColumn<int> fromAnswer = GeneratedColumn<int>(
    'from_answer',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toAnswerMeta = const VerificationMeta(
    'toAnswer',
  );
  @override
  late final GeneratedColumn<int> toAnswer = GeneratedColumn<int>(
    'to_answer',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<DateTime> changedAt = GeneratedColumn<DateTime>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regradedCountMeta = const VerificationMeta(
    'regradedCount',
  );
  @override
  late final GeneratedColumn<int> regradedCount = GeneratedColumn<int>(
    'regraded_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedScoreCountMeta = const VerificationMeta(
    'changedScoreCount',
  );
  @override
  late final GeneratedColumn<int> changedScoreCount = GeneratedColumn<int>(
    'changed_score_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examSetId,
    questionId,
    position,
    fromAnswer,
    toAnswer,
    changedAt,
    regradedCount,
    changedScoreCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'answer_change';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnswerChange> instance, {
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
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('from_answer')) {
      context.handle(
        _fromAnswerMeta,
        fromAnswer.isAcceptableOrUnknown(data['from_answer']!, _fromAnswerMeta),
      );
    } else if (isInserting) {
      context.missing(_fromAnswerMeta);
    }
    if (data.containsKey('to_answer')) {
      context.handle(
        _toAnswerMeta,
        toAnswer.isAcceptableOrUnknown(data['to_answer']!, _toAnswerMeta),
      );
    } else if (isInserting) {
      context.missing(_toAnswerMeta);
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_changedAtMeta);
    }
    if (data.containsKey('regraded_count')) {
      context.handle(
        _regradedCountMeta,
        regradedCount.isAcceptableOrUnknown(
          data['regraded_count']!,
          _regradedCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_regradedCountMeta);
    }
    if (data.containsKey('changed_score_count')) {
      context.handle(
        _changedScoreCountMeta,
        changedScoreCount.isAcceptableOrUnknown(
          data['changed_score_count']!,
          _changedScoreCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_changedScoreCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnswerChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnswerChange(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      examSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_set_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      fromAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_answer'],
      )!,
      toAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_answer'],
      )!,
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}changed_at'],
      )!,
      regradedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}regraded_count'],
      )!,
      changedScoreCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}changed_score_count'],
      )!,
    );
  }

  @override
  $AnswerChangesTable createAlias(String alias) {
    return $AnswerChangesTable(attachedDatabase, alias);
  }
}

class AnswerChangesCompanion extends UpdateCompanion<AnswerChange> {
  final Value<String> id;
  final Value<String> examSetId;
  final Value<String> questionId;
  final Value<int> position;
  final Value<int> fromAnswer;
  final Value<int> toAnswer;
  final Value<DateTime> changedAt;
  final Value<int> regradedCount;
  final Value<int> changedScoreCount;
  final Value<int> rowid;
  const AnswerChangesCompanion({
    this.id = const Value.absent(),
    this.examSetId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.position = const Value.absent(),
    this.fromAnswer = const Value.absent(),
    this.toAnswer = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.regradedCount = const Value.absent(),
    this.changedScoreCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnswerChangesCompanion.insert({
    required String id,
    required String examSetId,
    required String questionId,
    required int position,
    required int fromAnswer,
    required int toAnswer,
    required DateTime changedAt,
    required int regradedCount,
    required int changedScoreCount,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       examSetId = Value(examSetId),
       questionId = Value(questionId),
       position = Value(position),
       fromAnswer = Value(fromAnswer),
       toAnswer = Value(toAnswer),
       changedAt = Value(changedAt),
       regradedCount = Value(regradedCount),
       changedScoreCount = Value(changedScoreCount);
  static Insertable<AnswerChange> custom({
    Expression<String>? id,
    Expression<String>? examSetId,
    Expression<String>? questionId,
    Expression<int>? position,
    Expression<int>? fromAnswer,
    Expression<int>? toAnswer,
    Expression<DateTime>? changedAt,
    Expression<int>? regradedCount,
    Expression<int>? changedScoreCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examSetId != null) 'exam_set_id': examSetId,
      if (questionId != null) 'question_id': questionId,
      if (position != null) 'position': position,
      if (fromAnswer != null) 'from_answer': fromAnswer,
      if (toAnswer != null) 'to_answer': toAnswer,
      if (changedAt != null) 'changed_at': changedAt,
      if (regradedCount != null) 'regraded_count': regradedCount,
      if (changedScoreCount != null) 'changed_score_count': changedScoreCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnswerChangesCompanion copyWith({
    Value<String>? id,
    Value<String>? examSetId,
    Value<String>? questionId,
    Value<int>? position,
    Value<int>? fromAnswer,
    Value<int>? toAnswer,
    Value<DateTime>? changedAt,
    Value<int>? regradedCount,
    Value<int>? changedScoreCount,
    Value<int>? rowid,
  }) {
    return AnswerChangesCompanion(
      id: id ?? this.id,
      examSetId: examSetId ?? this.examSetId,
      questionId: questionId ?? this.questionId,
      position: position ?? this.position,
      fromAnswer: fromAnswer ?? this.fromAnswer,
      toAnswer: toAnswer ?? this.toAnswer,
      changedAt: changedAt ?? this.changedAt,
      regradedCount: regradedCount ?? this.regradedCount,
      changedScoreCount: changedScoreCount ?? this.changedScoreCount,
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
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (fromAnswer.present) {
      map['from_answer'] = Variable<int>(fromAnswer.value);
    }
    if (toAnswer.present) {
      map['to_answer'] = Variable<int>(toAnswer.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<DateTime>(changedAt.value);
    }
    if (regradedCount.present) {
      map['regraded_count'] = Variable<int>(regradedCount.value);
    }
    if (changedScoreCount.present) {
      map['changed_score_count'] = Variable<int>(changedScoreCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnswerChangesCompanion(')
          ..write('id: $id, ')
          ..write('examSetId: $examSetId, ')
          ..write('questionId: $questionId, ')
          ..write('position: $position, ')
          ..write('fromAnswer: $fromAnswer, ')
          ..write('toAnswer: $toAnswer, ')
          ..write('changedAt: $changedAt, ')
          ..write('regradedCount: $regradedCount, ')
          ..write('changedScoreCount: $changedScoreCount, ')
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
  late final $PendingSheetsTable pendingSheets = $PendingSheetsTable(this);
  late final $BankQuestionsTable bankQuestions = $BankQuestionsTable(this);
  late final $BankOptionsTable bankOptions = $BankOptionsTable(this);
  late final $BankDraftsTable bankDrafts = $BankDraftsTable(this);
  late final $TagGroupsTable tagGroups = $TagGroupsTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $BankQuestionTagsTable bankQuestionTags = $BankQuestionTagsTable(
    this,
  );
  late final $ExamSetTagsTable examSetTags = $ExamSetTagsTable(this);
  late final $PrintHeadersTable printHeaders = $PrintHeadersTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $SchoolClassesTable schoolClasses = $SchoolClassesTable(this);
  late final $PupilsTable pupils = $PupilsTable(this);
  late final $ExamClassesTable examClasses = $ExamClassesTable(this);
  late final $AnswerChangesTable answerChanges = $AnswerChangesTable(this);
  late final Index examSetCreatedAt = Index(
    'exam_set_created_at',
    'CREATE INDEX exam_set_created_at ON exam_set (created_at)',
  );
  late final Index examSetUpdatedAt = Index(
    'exam_set_updated_at',
    'CREATE INDEX exam_set_updated_at ON exam_set (updated_at)',
  );
  late final Index questionExamSet = Index(
    'question_exam_set',
    'CREATE INDEX question_exam_set ON question (exam_set_id, position)',
  );
  late final Index questionSourceBank = Index(
    'question_source_bank',
    'CREATE INDEX question_source_bank ON question (source_bank_id)',
  );
  late final Index submissionVariant = Index(
    'submission_variant',
    'CREATE INDEX submission_variant ON submission (variant_id)',
  );
  late final Index bankQuestionContentHash = Index(
    'bank_question_content_hash',
    'CREATE INDEX bank_question_content_hash ON bank_question (content_hash)',
  );
  late final Index tagGroupPosition = Index(
    'tag_group_position',
    'CREATE INDEX tag_group_position ON tag (group_id, position)',
  );
  late final Index bankQuestionTagTag = Index(
    'bank_question_tag_tag',
    'CREATE INDEX bank_question_tag_tag ON bank_question_tag (tag_id, bank_question_id)',
  );
  late final Index examSetTagTag = Index(
    'exam_set_tag_tag',
    'CREATE INDEX exam_set_tag_tag ON exam_set_tag (tag_id, exam_set_id)',
  );
  late final Index answerChangeExamSet = Index(
    'answer_change_exam_set',
    'CREATE INDEX answer_change_exam_set ON answer_change (exam_set_id, changed_at)',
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
    pendingSheets,
    bankQuestions,
    bankOptions,
    bankDrafts,
    tagGroups,
    tags,
    bankQuestionTags,
    examSetTags,
    printHeaders,
    appSettings,
    schoolClasses,
    pupils,
    examClasses,
    answerChanges,
    examSetCreatedAt,
    examSetUpdatedAt,
    questionExamSet,
    questionSourceBank,
    submissionVariant,
    bankQuestionContentHash,
    tagGroupPosition,
    bankQuestionTagTag,
    examSetTagTag,
    answerChangeExamSet,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exam_set',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pending_sheets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bank_question',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bank_option', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tag_group',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tag', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bank_question',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bank_question_tag', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tag',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bank_question_tag', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exam_set',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_set_tag', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tag',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_set_tag', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'school_classes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pupils', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exam_set',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_classes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'school_classes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_classes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exam_set',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('answer_change', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'question',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('answer_change', kind: UpdateKind.delete)],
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
  Value<int?> questionCount,
  required DateTime updatedAt,
  Value<String?> examPeriod,
  Value<DateTime?> publishedAt,
  Value<bool> isSample,
  Value<int?> variantCount,
  Value<double?> pdfFontSize,
  Value<ExamSetKind> kind,
  Value<PartPoints?> partPoints,
  Value<SheetPartCounts?> partCounts,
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
  Value<int?> questionCount,
  Value<DateTime> updatedAt,
  Value<String?> examPeriod,
  Value<DateTime?> publishedAt,
  Value<bool> isSample,
  Value<int?> variantCount,
  Value<double?> pdfFontSize,
  Value<ExamSetKind> kind,
  Value<PartPoints?> partPoints,
  Value<SheetPartCounts?> partCounts,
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

  static MultiTypedResultKey<$PendingSheetsTable, List<PendingSheet>>
  _pendingSheetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pendingSheets,
    aliasName: 'exam_set__id__pending_sheets__exam_set_id',
  );

  $$PendingSheetsTableProcessedTableManager get pendingSheetsRefs {
    final manager = $$PendingSheetsTableTableManager(
      $_db,
      $_db.pendingSheets,
    ).filter((f) => f.examSetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pendingSheetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamSetTagsTable, List<ExamSetTag>>
  _examSetTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examSetTags,
    aliasName: 'exam_set__id__exam_set_tag__exam_set_id',
  );

  $$ExamSetTagsTableProcessedTableManager get examSetTagsRefs {
    final manager = $$ExamSetTagsTableTableManager(
      $_db,
      $_db.examSetTags,
    ).filter((f) => f.examSetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_examSetTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamClassesTable, List<ExamClassesData>>
  _examClassesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examClasses,
    aliasName: 'exam_set__id__exam_classes__exam_set_id',
  );

  $$ExamClassesTableProcessedTableManager get examClassesRefs {
    final manager = $$ExamClassesTableTableManager(
      $_db,
      $_db.examClasses,
    ).filter((f) => f.examSetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_examClassesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnswerChangesTable, List<AnswerChange>>
  _answerChangesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.answerChanges,
    aliasName: 'exam_set__id__answer_change__exam_set_id',
  );

  $$AnswerChangesTableProcessedTableManager get answerChangesRefs {
    final manager = $$AnswerChangesTableTableManager(
      $_db,
      $_db.answerChanges,
    ).filter((f) => f.examSetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_answerChangesRefsTable($_db));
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

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examPeriod => $composableBuilder(
    column: $table.examPeriod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSample => $composableBuilder(
    column: $table.isSample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get variantCount => $composableBuilder(
    column: $table.variantCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pdfFontSize => $composableBuilder(
    column: $table.pdfFontSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExamSetKind, ExamSetKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<PartPoints?, PartPoints, String>
  get partPoints => $composableBuilder(
    column: $table.partPoints,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<SheetPartCounts?, SheetPartCounts, String>
  get partCounts => $composableBuilder(
    column: $table.partCounts,
    builder: (column) => ColumnWithTypeConverterFilters(column),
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

  Expression<bool> pendingSheetsRefs(
    Expression<bool> Function($$PendingSheetsTableFilterComposer f) f,
  ) {
    final $$PendingSheetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingSheets,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PendingSheetsTableFilterComposer(
            $db: $db,
            $table: $db.pendingSheets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> examSetTagsRefs(
    Expression<bool> Function($$ExamSetTagsTableFilterComposer f) f,
  ) {
    final $$ExamSetTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examSetTags,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetTagsTableFilterComposer(
            $db: $db,
            $table: $db.examSetTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> examClassesRefs(
    Expression<bool> Function($$ExamClassesTableFilterComposer f) f,
  ) {
    final $$ExamClassesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examClasses,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamClassesTableFilterComposer(
            $db: $db,
            $table: $db.examClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> answerChangesRefs(
    Expression<bool> Function($$AnswerChangesTableFilterComposer f) f,
  ) {
    final $$AnswerChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answerChanges,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswerChangesTableFilterComposer(
            $db: $db,
            $table: $db.answerChanges,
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

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examPeriod => $composableBuilder(
    column: $table.examPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSample => $composableBuilder(
    column: $table.isSample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get variantCount => $composableBuilder(
    column: $table.variantCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pdfFontSize => $composableBuilder(
    column: $table.pdfFontSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partPoints => $composableBuilder(
    column: $table.partPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partCounts => $composableBuilder(
    column: $table.partCounts,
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

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get examPeriod => $composableBuilder(
    column: $table.examPeriod,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSample =>
      $composableBuilder(column: $table.isSample, builder: (column) => column);

  GeneratedColumn<int> get variantCount => $composableBuilder(
    column: $table.variantCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pdfFontSize => $composableBuilder(
    column: $table.pdfFontSize,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ExamSetKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PartPoints?, String> get partPoints =>
      $composableBuilder(
        column: $table.partPoints,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<SheetPartCounts?, String> get partCounts =>
      $composableBuilder(
        column: $table.partCounts,
        builder: (column) => column,
      );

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

  Expression<T> pendingSheetsRefs<T extends Object>(
    Expression<T> Function($$PendingSheetsTableAnnotationComposer a) f,
  ) {
    final $$PendingSheetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingSheets,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PendingSheetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pendingSheets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> examSetTagsRefs<T extends Object>(
    Expression<T> Function($$ExamSetTagsTableAnnotationComposer a) f,
  ) {
    final $$ExamSetTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examSetTags,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.examSetTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> examClassesRefs<T extends Object>(
    Expression<T> Function($$ExamClassesTableAnnotationComposer a) f,
  ) {
    final $$ExamClassesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examClasses,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamClassesTableAnnotationComposer(
            $db: $db,
            $table: $db.examClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> answerChangesRefs<T extends Object>(
    Expression<T> Function($$AnswerChangesTableAnnotationComposer a) f,
  ) {
    final $$AnswerChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answerChanges,
      getReferencedColumn: (t) => t.examSetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswerChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.answerChanges,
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
          PrefetchHooks Function({
            bool questionsRefs,
            bool variantsRefs,
            bool pendingSheetsRefs,
            bool examSetTagsRefs,
            bool examClassesRefs,
            bool answerChangesRefs,
          })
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
                Value<int?> questionCount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> examPeriod = const Value.absent(),
                Value<DateTime?> publishedAt = const Value.absent(),
                Value<bool> isSample = const Value.absent(),
                Value<int?> variantCount = const Value.absent(),
                Value<double?> pdfFontSize = const Value.absent(),
                Value<ExamSetKind> kind = const Value.absent(),
                Value<PartPoints?> partPoints = const Value.absent(),
                Value<SheetPartCounts?> partCounts = const Value.absent(),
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
                questionCount: questionCount,
                updatedAt: updatedAt,
                examPeriod: examPeriod,
                publishedAt: publishedAt,
                isSample: isSample,
                variantCount: variantCount,
                pdfFontSize: pdfFontSize,
                kind: kind,
                partPoints: partPoints,
                partCounts: partCounts,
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
                Value<int?> questionCount = const Value.absent(),
                required DateTime updatedAt,
                Value<String?> examPeriod = const Value.absent(),
                Value<DateTime?> publishedAt = const Value.absent(),
                Value<bool> isSample = const Value.absent(),
                Value<int?> variantCount = const Value.absent(),
                Value<double?> pdfFontSize = const Value.absent(),
                Value<ExamSetKind> kind = const Value.absent(),
                Value<PartPoints?> partPoints = const Value.absent(),
                Value<SheetPartCounts?> partCounts = const Value.absent(),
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
                questionCount: questionCount,
                updatedAt: updatedAt,
                examPeriod: examPeriod,
                publishedAt: publishedAt,
                isSample: isSample,
                variantCount: variantCount,
                pdfFontSize: pdfFontSize,
                kind: kind,
                partPoints: partPoints,
                partCounts: partCounts,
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
              ({
                questionsRefs = false,
                variantsRefs = false,
                pendingSheetsRefs = false,
                examSetTagsRefs = false,
                examClassesRefs = false,
                answerChangesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (questionsRefs) db.questions,
                    if (variantsRefs) db.variants,
                    if (pendingSheetsRefs) db.pendingSheets,
                    if (examSetTagsRefs) db.examSetTags,
                    if (examClassesRefs) db.examClasses,
                    if (answerChangesRefs) db.answerChanges,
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
                      if (pendingSheetsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExamSet,
                          $ExamSetsTable,
                          PendingSheet,
                          $PendingSheetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamSetsTableReferences
                              ._pendingSheetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamSetsTableReferences(
                                db,
                                table,
                                p0,
                              ).pendingSheetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_set_id',
                          typedResults: items,
                        ),
                      if (examSetTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExamSet,
                          $ExamSetsTable,
                          ExamSetTag,
                          $ExamSetTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamSetsTableReferences
                              ._examSetTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamSetsTableReferences(
                                db,
                                table,
                                p0,
                              ).examSetTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_set_id',
                          typedResults: items,
                        ),
                      if (examClassesRefs)
                        await $_getPrefetchedDataByColumns<
                          ExamSet,
                          $ExamSetsTable,
                          ExamClassesData,
                          $ExamClassesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamSetsTableReferences
                              ._examClassesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamSetsTableReferences(
                                db,
                                table,
                                p0,
                              ).examClassesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_set_id',
                          typedResults: items,
                        ),
                      if (answerChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          ExamSet,
                          $ExamSetsTable,
                          AnswerChange,
                          $AnswerChangesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamSetsTableReferences
                              ._answerChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamSetsTableReferences(
                                db,
                                table,
                                p0,
                              ).answerChangesRefs,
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
      PrefetchHooks Function({
        bool questionsRefs,
        bool variantsRefs,
        bool pendingSheetsRefs,
        bool examSetTagsRefs,
        bool examClassesRefs,
        bool answerChangesRefs,
      })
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
  Value<String?> passage,
  Value<bool> shuffleWithinGroup,
  Value<String?> sourceBankId,
  Value<bool> keepPosition,
  Value<bool> optionLockHintDone,
  Value<bool> scoreAll,
  Value<List<String>> shortAnswers,
  Value<List<String>> unfinishedAnswers,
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
  Value<String?> passage,
  Value<bool> shuffleWithinGroup,
  Value<String?> sourceBankId,
  Value<bool> keepPosition,
  Value<bool> optionLockHintDone,
  Value<bool> scoreAll,
  Value<List<String>> shortAnswers,
  Value<List<String>> unfinishedAnswers,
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

  static MultiTypedResultKey<$AnswerChangesTable, List<AnswerChange>>
  _answerChangesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.answerChanges,
    aliasName: 'question__id__answer_change__question_id',
  );

  $$AnswerChangesTableProcessedTableManager get answerChangesRefs {
    final manager = $$AnswerChangesTableTableManager(
      $_db,
      $_db.answerChanges,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_answerChangesRefsTable($_db));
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

  ColumnFilters<String> get passage => $composableBuilder(
    column: $table.passage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get shuffleWithinGroup => $composableBuilder(
    column: $table.shuffleWithinGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceBankId => $composableBuilder(
    column: $table.sourceBankId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keepPosition => $composableBuilder(
    column: $table.keepPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get optionLockHintDone => $composableBuilder(
    column: $table.optionLockHintDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scoreAll => $composableBuilder(
    column: $table.scoreAll,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get shortAnswers => $composableBuilder(
    column: $table.shortAnswers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get unfinishedAnswers => $composableBuilder(
    column: $table.unfinishedAnswers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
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

  Expression<bool> answerChangesRefs(
    Expression<bool> Function($$AnswerChangesTableFilterComposer f) f,
  ) {
    final $$AnswerChangesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answerChanges,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswerChangesTableFilterComposer(
            $db: $db,
            $table: $db.answerChanges,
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

  ColumnOrderings<String> get passage => $composableBuilder(
    column: $table.passage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get shuffleWithinGroup => $composableBuilder(
    column: $table.shuffleWithinGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceBankId => $composableBuilder(
    column: $table.sourceBankId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keepPosition => $composableBuilder(
    column: $table.keepPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get optionLockHintDone => $composableBuilder(
    column: $table.optionLockHintDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scoreAll => $composableBuilder(
    column: $table.scoreAll,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortAnswers => $composableBuilder(
    column: $table.shortAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unfinishedAnswers => $composableBuilder(
    column: $table.unfinishedAnswers,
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

  GeneratedColumn<String> get passage =>
      $composableBuilder(column: $table.passage, builder: (column) => column);

  GeneratedColumn<bool> get shuffleWithinGroup => $composableBuilder(
    column: $table.shuffleWithinGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceBankId => $composableBuilder(
    column: $table.sourceBankId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get keepPosition => $composableBuilder(
    column: $table.keepPosition,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get optionLockHintDone => $composableBuilder(
    column: $table.optionLockHintDone,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scoreAll =>
      $composableBuilder(column: $table.scoreAll, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get shortAnswers =>
      $composableBuilder(
        column: $table.shortAnswers,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String>
  get unfinishedAnswers => $composableBuilder(
    column: $table.unfinishedAnswers,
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

  Expression<T> answerChangesRefs<T extends Object>(
    Expression<T> Function($$AnswerChangesTableAnnotationComposer a) f,
  ) {
    final $$AnswerChangesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answerChanges,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswerChangesTableAnnotationComposer(
            $db: $db,
            $table: $db.answerChanges,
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
          PrefetchHooks Function({
            bool examSetId,
            bool answerOptionsRefs,
            bool answerChangesRefs,
          })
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
                Value<String?> passage = const Value.absent(),
                Value<bool> shuffleWithinGroup = const Value.absent(),
                Value<String?> sourceBankId = const Value.absent(),
                Value<bool> keepPosition = const Value.absent(),
                Value<bool> optionLockHintDone = const Value.absent(),
                Value<bool> scoreAll = const Value.absent(),
                Value<List<String>> shortAnswers = const Value.absent(),
                Value<List<String>> unfinishedAnswers = const Value.absent(),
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
                passage: passage,
                shuffleWithinGroup: shuffleWithinGroup,
                sourceBankId: sourceBankId,
                keepPosition: keepPosition,
                optionLockHintDone: optionLockHintDone,
                scoreAll: scoreAll,
                shortAnswers: shortAnswers,
                unfinishedAnswers: unfinishedAnswers,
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
                Value<String?> passage = const Value.absent(),
                Value<bool> shuffleWithinGroup = const Value.absent(),
                Value<String?> sourceBankId = const Value.absent(),
                Value<bool> keepPosition = const Value.absent(),
                Value<bool> optionLockHintDone = const Value.absent(),
                Value<bool> scoreAll = const Value.absent(),
                Value<List<String>> shortAnswers = const Value.absent(),
                Value<List<String>> unfinishedAnswers = const Value.absent(),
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
                passage: passage,
                shuffleWithinGroup: shuffleWithinGroup,
                sourceBankId: sourceBankId,
                keepPosition: keepPosition,
                optionLockHintDone: optionLockHintDone,
                scoreAll: scoreAll,
                shortAnswers: shortAnswers,
                unfinishedAnswers: unfinishedAnswers,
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
              ({
                examSetId = false,
                answerOptionsRefs = false,
                answerChangesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (answerOptionsRefs) db.answerOptions,
                    if (answerChangesRefs) db.answerChanges,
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
                      if (answerChangesRefs)
                        await $_getPrefetchedDataByColumns<
                          Question,
                          $QuestionsTable,
                          AnswerChange,
                          $AnswerChangesTable
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsTableReferences
                              ._answerChangesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).answerChangesRefs,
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
      PrefetchHooks Function({
        bool examSetId,
        bool answerOptionsRefs,
        bool answerChangesRefs,
      })
    >;
typedef $$AnswerOptionsTableCreateCompanionBuilder =
    AnswerOptionsCompanion Function({
      required String id,
      required String questionId,
      required int originalIndex,
      required String content,
      Value<String?> imagePath,
      Value<bool> isCorrect,
      Value<bool> undecided,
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
      Value<bool> undecided,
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

  ColumnFilters<bool> get undecided => $composableBuilder(
    column: $table.undecided,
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

  ColumnOrderings<bool> get undecided => $composableBuilder(
    column: $table.undecided,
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

  GeneratedColumn<bool> get undecided =>
      $composableBuilder(column: $table.undecided, builder: (column) => column);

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
                Value<bool> undecided = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnswerOptionsCompanion(
                id: id,
                questionId: questionId,
                originalIndex: originalIndex,
                content: content,
                imagePath: imagePath,
                isCorrect: isCorrect,
                undecided: undecided,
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
                Value<bool> undecided = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnswerOptionsCompanion.insert(
                id: id,
                questionId: questionId,
                originalIndex: originalIndex,
                content: content,
                imagePath: imagePath,
                isCorrect: isCorrect,
                undecided: undecided,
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
  Value<TrueFalsePart?> trueFalse,
  Value<ShortAnswerPart?> shortAnswer,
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
  Value<TrueFalsePart?> trueFalse,
  Value<ShortAnswerPart?> shortAnswer,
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

  ColumnWithTypeConverterFilters<TrueFalsePart?, TrueFalsePart, String>
  get trueFalse => $composableBuilder(
    column: $table.trueFalse,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ShortAnswerPart?, ShortAnswerPart, String>
  get shortAnswer => $composableBuilder(
    column: $table.shortAnswer,
    builder: (column) => ColumnWithTypeConverterFilters(column),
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

  ColumnOrderings<String> get trueFalse => $composableBuilder(
    column: $table.trueFalse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortAnswer => $composableBuilder(
    column: $table.shortAnswer,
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

  GeneratedColumnWithTypeConverter<TrueFalsePart?, String> get trueFalse =>
      $composableBuilder(column: $table.trueFalse, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ShortAnswerPart?, String> get shortAnswer =>
      $composableBuilder(
        column: $table.shortAnswer,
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
                Value<TrueFalsePart?> trueFalse = const Value.absent(),
                Value<ShortAnswerPart?> shortAnswer = const Value.absent(),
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
                trueFalse: trueFalse,
                shortAnswer: shortAnswer,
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
                Value<TrueFalsePart?> trueFalse = const Value.absent(),
                Value<ShortAnswerPart?> shortAnswer = const Value.absent(),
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
                trueFalse: trueFalse,
                shortAnswer: shortAnswer,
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
      Value<List<SheetAnswer>?> machineAnswers,
      Value<String?> machineStudentCode,
      Value<SubmissionStatus?> machineStatus,
      Value<List<SheetAnswer>?> manualAnswers,
      Value<SheetPartMarks?> partMarks,
      Value<SheetPartAnswers?> machinePartAnswers,
      Value<SheetPartAnswers?> manualPartAnswers,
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
      Value<List<SheetAnswer>?> machineAnswers,
      Value<String?> machineStudentCode,
      Value<SubmissionStatus?> machineStatus,
      Value<List<SheetAnswer>?> manualAnswers,
      Value<SheetPartMarks?> partMarks,
      Value<SheetPartAnswers?> machinePartAnswers,
      Value<SheetPartAnswers?> manualPartAnswers,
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

  ColumnWithTypeConverterFilters<List<SheetAnswer>?, List<SheetAnswer>, String>
  get machineAnswers => $composableBuilder(
    column: $table.machineAnswers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get machineStudentCode => $composableBuilder(
    column: $table.machineStudentCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SubmissionStatus?, SubmissionStatus, String>
  get machineStatus => $composableBuilder(
    column: $table.machineStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<SheetAnswer>?, List<SheetAnswer>, String>
  get manualAnswers => $composableBuilder(
    column: $table.manualAnswers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<SheetPartMarks?, SheetPartMarks, String>
  get partMarks => $composableBuilder(
    column: $table.partMarks,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<SheetPartAnswers?, SheetPartAnswers, String>
  get machinePartAnswers => $composableBuilder(
    column: $table.machinePartAnswers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<SheetPartAnswers?, SheetPartAnswers, String>
  get manualPartAnswers => $composableBuilder(
    column: $table.manualPartAnswers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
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

  ColumnOrderings<String> get machineAnswers => $composableBuilder(
    column: $table.machineAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get machineStudentCode => $composableBuilder(
    column: $table.machineStudentCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get machineStatus => $composableBuilder(
    column: $table.machineStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manualAnswers => $composableBuilder(
    column: $table.manualAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partMarks => $composableBuilder(
    column: $table.partMarks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get machinePartAnswers => $composableBuilder(
    column: $table.machinePartAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manualPartAnswers => $composableBuilder(
    column: $table.manualPartAnswers,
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

  GeneratedColumnWithTypeConverter<List<SheetAnswer>?, String>
  get machineAnswers => $composableBuilder(
    column: $table.machineAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get machineStudentCode => $composableBuilder(
    column: $table.machineStudentCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SubmissionStatus?, String>
  get machineStatus => $composableBuilder(
    column: $table.machineStatus,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<SheetAnswer>?, String>
  get manualAnswers => $composableBuilder(
    column: $table.manualAnswers,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SheetPartMarks?, String> get partMarks =>
      $composableBuilder(column: $table.partMarks, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SheetPartAnswers?, String>
  get machinePartAnswers => $composableBuilder(
    column: $table.machinePartAnswers,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SheetPartAnswers?, String>
  get manualPartAnswers => $composableBuilder(
    column: $table.manualPartAnswers,
    builder: (column) => column,
  );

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
                Value<List<SheetAnswer>?> machineAnswers = const Value.absent(),
                Value<String?> machineStudentCode = const Value.absent(),
                Value<SubmissionStatus?> machineStatus = const Value.absent(),
                Value<List<SheetAnswer>?> manualAnswers = const Value.absent(),
                Value<SheetPartMarks?> partMarks = const Value.absent(),
                Value<SheetPartAnswers?> machinePartAnswers =
                    const Value.absent(),
                Value<SheetPartAnswers?> manualPartAnswers =
                    const Value.absent(),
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
                machineAnswers: machineAnswers,
                machineStudentCode: machineStudentCode,
                machineStatus: machineStatus,
                manualAnswers: manualAnswers,
                partMarks: partMarks,
                machinePartAnswers: machinePartAnswers,
                manualPartAnswers: manualPartAnswers,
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
                Value<List<SheetAnswer>?> machineAnswers = const Value.absent(),
                Value<String?> machineStudentCode = const Value.absent(),
                Value<SubmissionStatus?> machineStatus = const Value.absent(),
                Value<List<SheetAnswer>?> manualAnswers = const Value.absent(),
                Value<SheetPartMarks?> partMarks = const Value.absent(),
                Value<SheetPartAnswers?> machinePartAnswers =
                    const Value.absent(),
                Value<SheetPartAnswers?> manualPartAnswers =
                    const Value.absent(),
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
                machineAnswers: machineAnswers,
                machineStudentCode: machineStudentCode,
                machineStatus: machineStatus,
                manualAnswers: manualAnswers,
                partMarks: partMarks,
                machinePartAnswers: machinePartAnswers,
                manualPartAnswers: manualPartAnswers,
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
typedef $$PendingSheetsTableCreateCompanionBuilder =
    PendingSheetsCompanion Function({
      required String id,
      required String examSetId,
      Value<String?> studentCode,
      required List<List<double>> rawMarks,
      required List<SheetAnswer> machineAnswers,
      Value<String?> imagePath,
      required DateTime scannedAt,
      required bool blankCode,
      Value<SheetPartMarks?> partMarks,
      Value<SheetPartAnswers?> machinePartAnswers,
      Value<int> rowid,
    });
typedef $$PendingSheetsTableUpdateCompanionBuilder =
    PendingSheetsCompanion Function({
      Value<String> id,
      Value<String> examSetId,
      Value<String?> studentCode,
      Value<List<List<double>>> rawMarks,
      Value<List<SheetAnswer>> machineAnswers,
      Value<String?> imagePath,
      Value<DateTime> scannedAt,
      Value<bool> blankCode,
      Value<SheetPartMarks?> partMarks,
      Value<SheetPartAnswers?> machinePartAnswers,
      Value<int> rowid,
    });

final class $$PendingSheetsTableReferences
    extends BaseReferences<_$AppDatabase, $PendingSheetsTable, PendingSheet> {
  $$PendingSheetsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExamSetsTable _examSetIdTable(_$AppDatabase db) =>
      db.examSets.createAlias('pending_sheets__exam_set_id__exam_set__id');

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
}

class $$PendingSheetsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingSheetsTable> {
  $$PendingSheetsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<List<SheetAnswer>, List<SheetAnswer>, String>
  get machineAnswers => $composableBuilder(
    column: $table.machineAnswers,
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

  ColumnFilters<bool> get blankCode => $composableBuilder(
    column: $table.blankCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SheetPartMarks?, SheetPartMarks, String>
  get partMarks => $composableBuilder(
    column: $table.partMarks,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<SheetPartAnswers?, SheetPartAnswers, String>
  get machinePartAnswers => $composableBuilder(
    column: $table.machinePartAnswers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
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
}

class $$PendingSheetsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingSheetsTable> {
  $$PendingSheetsTableOrderingComposer({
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

  ColumnOrderings<String> get machineAnswers => $composableBuilder(
    column: $table.machineAnswers,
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

  ColumnOrderings<bool> get blankCode => $composableBuilder(
    column: $table.blankCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partMarks => $composableBuilder(
    column: $table.partMarks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get machinePartAnswers => $composableBuilder(
    column: $table.machinePartAnswers,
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

class $$PendingSheetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingSheetsTable> {
  $$PendingSheetsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<List<SheetAnswer>, String>
  get machineAnswers => $composableBuilder(
    column: $table.machineAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<DateTime> get scannedAt =>
      $composableBuilder(column: $table.scannedAt, builder: (column) => column);

  GeneratedColumn<bool> get blankCode =>
      $composableBuilder(column: $table.blankCode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SheetPartMarks?, String> get partMarks =>
      $composableBuilder(column: $table.partMarks, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SheetPartAnswers?, String>
  get machinePartAnswers => $composableBuilder(
    column: $table.machinePartAnswers,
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
}

class $$PendingSheetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingSheetsTable,
          PendingSheet,
          $$PendingSheetsTableFilterComposer,
          $$PendingSheetsTableOrderingComposer,
          $$PendingSheetsTableAnnotationComposer,
          $$PendingSheetsTableCreateCompanionBuilder,
          $$PendingSheetsTableUpdateCompanionBuilder,
          (PendingSheet, $$PendingSheetsTableReferences),
          PendingSheet,
          PrefetchHooks Function({bool examSetId})
        > {
  $$PendingSheetsTableTableManager(_$AppDatabase db, $PendingSheetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingSheetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingSheetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingSheetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> examSetId = const Value.absent(),
                Value<String?> studentCode = const Value.absent(),
                Value<List<List<double>>> rawMarks = const Value.absent(),
                Value<List<SheetAnswer>> machineAnswers = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<DateTime> scannedAt = const Value.absent(),
                Value<bool> blankCode = const Value.absent(),
                Value<SheetPartMarks?> partMarks = const Value.absent(),
                Value<SheetPartAnswers?> machinePartAnswers =
                    const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingSheetsCompanion(
                id: id,
                examSetId: examSetId,
                studentCode: studentCode,
                rawMarks: rawMarks,
                machineAnswers: machineAnswers,
                imagePath: imagePath,
                scannedAt: scannedAt,
                blankCode: blankCode,
                partMarks: partMarks,
                machinePartAnswers: machinePartAnswers,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String examSetId,
                Value<String?> studentCode = const Value.absent(),
                required List<List<double>> rawMarks,
                required List<SheetAnswer> machineAnswers,
                Value<String?> imagePath = const Value.absent(),
                required DateTime scannedAt,
                required bool blankCode,
                Value<SheetPartMarks?> partMarks = const Value.absent(),
                Value<SheetPartAnswers?> machinePartAnswers =
                    const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingSheetsCompanion.insert(
                id: id,
                examSetId: examSetId,
                studentCode: studentCode,
                rawMarks: rawMarks,
                machineAnswers: machineAnswers,
                imagePath: imagePath,
                scannedAt: scannedAt,
                blankCode: blankCode,
                partMarks: partMarks,
                machinePartAnswers: machinePartAnswers,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingSheetsTable, PendingSheet>(table),
                  $$PendingSheetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({examSetId = false}) {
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
                    if (examSetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examSetId,
                        referencedTable: $$PendingSheetsTableReferences
                            ._examSetIdTable(db),
                        referencedColumn: $$PendingSheetsTableReferences
                            ._examSetIdTable(db)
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

typedef $$PendingSheetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingSheetsTable,
      PendingSheet,
      $$PendingSheetsTableFilterComposer,
      $$PendingSheetsTableOrderingComposer,
      $$PendingSheetsTableAnnotationComposer,
      $$PendingSheetsTableCreateCompanionBuilder,
      $$PendingSheetsTableUpdateCompanionBuilder,
      (PendingSheet, $$PendingSheetsTableReferences),
      PendingSheet,
      PrefetchHooks Function({bool examSetId})
    >;
typedef $$BankQuestionsTableCreateCompanionBuilder =
    BankQuestionsCompanion Function({
      required String id,
      required QuestionType type,
      required String content,
      Value<String?> imagePath,
      Value<bool> lockOptionOrder,
      required String contentHash,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<List<String>> shortAnswers,
      Value<List<String>> unfinishedAnswers,
      Value<int> rowid,
    });
typedef $$BankQuestionsTableUpdateCompanionBuilder =
    BankQuestionsCompanion Function({
      Value<String> id,
      Value<QuestionType> type,
      Value<String> content,
      Value<String?> imagePath,
      Value<bool> lockOptionOrder,
      Value<String> contentHash,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<List<String>> shortAnswers,
      Value<List<String>> unfinishedAnswers,
      Value<int> rowid,
    });

final class $$BankQuestionsTableReferences
    extends BaseReferences<_$AppDatabase, $BankQuestionsTable, BankQuestion> {
  $$BankQuestionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$BankOptionsTable, List<BankOption>>
  _bankOptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bankOptions,
    aliasName: 'bank_question__id__bank_option__bank_question_id',
  );

  $$BankOptionsTableProcessedTableManager get bankOptionsRefs {
    final manager = $$BankOptionsTableTableManager(
      $_db,
      $_db.bankOptions,
    ).filter((f) => f.bankQuestionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bankOptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BankQuestionTagsTable, List<BankQuestionTag>>
  _bankQuestionTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bankQuestionTags,
    aliasName: 'bank_question__id__bank_question_tag__bank_question_id',
  );

  $$BankQuestionTagsTableProcessedTableManager get bankQuestionTagsRefs {
    final manager = $$BankQuestionTagsTableTableManager(
      $_db,
      $_db.bankQuestionTags,
    ).filter((f) => f.bankQuestionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bankQuestionTagsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BankQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $BankQuestionsTable> {
  $$BankQuestionsTableFilterComposer({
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

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get shortAnswers => $composableBuilder(
    column: $table.shortAnswers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get unfinishedAnswers => $composableBuilder(
    column: $table.unfinishedAnswers,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> bankOptionsRefs(
    Expression<bool> Function($$BankOptionsTableFilterComposer f) f,
  ) {
    final $$BankOptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bankOptions,
      getReferencedColumn: (t) => t.bankQuestionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankOptionsTableFilterComposer(
            $db: $db,
            $table: $db.bankOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bankQuestionTagsRefs(
    Expression<bool> Function($$BankQuestionTagsTableFilterComposer f) f,
  ) {
    final $$BankQuestionTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bankQuestionTags,
      getReferencedColumn: (t) => t.bankQuestionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionTagsTableFilterComposer(
            $db: $db,
            $table: $db.bankQuestionTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BankQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $BankQuestionsTable> {
  $$BankQuestionsTableOrderingComposer({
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

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortAnswers => $composableBuilder(
    column: $table.shortAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unfinishedAnswers => $composableBuilder(
    column: $table.unfinishedAnswers,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BankQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankQuestionsTable> {
  $$BankQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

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

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get shortAnswers =>
      $composableBuilder(
        column: $table.shortAnswers,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String>
  get unfinishedAnswers => $composableBuilder(
    column: $table.unfinishedAnswers,
    builder: (column) => column,
  );

  Expression<T> bankOptionsRefs<T extends Object>(
    Expression<T> Function($$BankOptionsTableAnnotationComposer a) f,
  ) {
    final $$BankOptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bankOptions,
      getReferencedColumn: (t) => t.bankQuestionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankOptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bankQuestionTagsRefs<T extends Object>(
    Expression<T> Function($$BankQuestionTagsTableAnnotationComposer a) f,
  ) {
    final $$BankQuestionTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bankQuestionTags,
      getReferencedColumn: (t) => t.bankQuestionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankQuestionTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BankQuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankQuestionsTable,
          BankQuestion,
          $$BankQuestionsTableFilterComposer,
          $$BankQuestionsTableOrderingComposer,
          $$BankQuestionsTableAnnotationComposer,
          $$BankQuestionsTableCreateCompanionBuilder,
          $$BankQuestionsTableUpdateCompanionBuilder,
          (BankQuestion, $$BankQuestionsTableReferences),
          BankQuestion,
          PrefetchHooks Function({
            bool bankOptionsRefs,
            bool bankQuestionTagsRefs,
          })
        > {
  $$BankQuestionsTableTableManager(_$AppDatabase db, $BankQuestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<QuestionType> type = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> lockOptionOrder = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<List<String>> shortAnswers = const Value.absent(),
                Value<List<String>> unfinishedAnswers = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BankQuestionsCompanion(
                id: id,
                type: type,
                content: content,
                imagePath: imagePath,
                lockOptionOrder: lockOptionOrder,
                contentHash: contentHash,
                createdAt: createdAt,
                updatedAt: updatedAt,
                shortAnswers: shortAnswers,
                unfinishedAnswers: unfinishedAnswers,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required QuestionType type,
                required String content,
                Value<String?> imagePath = const Value.absent(),
                Value<bool> lockOptionOrder = const Value.absent(),
                required String contentHash,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<List<String>> shortAnswers = const Value.absent(),
                Value<List<String>> unfinishedAnswers = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BankQuestionsCompanion.insert(
                id: id,
                type: type,
                content: content,
                imagePath: imagePath,
                lockOptionOrder: lockOptionOrder,
                contentHash: contentHash,
                createdAt: createdAt,
                updatedAt: updatedAt,
                shortAnswers: shortAnswers,
                unfinishedAnswers: unfinishedAnswers,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BankQuestionsTable, BankQuestion>(table),
                  $$BankQuestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({bankOptionsRefs = false, bankQuestionTagsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bankOptionsRefs) db.bankOptions,
                    if (bankQuestionTagsRefs) db.bankQuestionTags,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bankOptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          BankQuestion,
                          $BankQuestionsTable,
                          BankOption,
                          $BankOptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BankQuestionsTableReferences
                              ._bankOptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BankQuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).bankOptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bank_question_id',
                          typedResults: items,
                        ),
                      if (bankQuestionTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          BankQuestion,
                          $BankQuestionsTable,
                          BankQuestionTag,
                          $BankQuestionTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BankQuestionsTableReferences
                              ._bankQuestionTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BankQuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).bankQuestionTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bank_question_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BankQuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankQuestionsTable,
      BankQuestion,
      $$BankQuestionsTableFilterComposer,
      $$BankQuestionsTableOrderingComposer,
      $$BankQuestionsTableAnnotationComposer,
      $$BankQuestionsTableCreateCompanionBuilder,
      $$BankQuestionsTableUpdateCompanionBuilder,
      (BankQuestion, $$BankQuestionsTableReferences),
      BankQuestion,
      PrefetchHooks Function({bool bankOptionsRefs, bool bankQuestionTagsRefs})
    >;
typedef $$BankOptionsTableCreateCompanionBuilder =
    BankOptionsCompanion Function({
      required String id,
      required String bankQuestionId,
      required int originalIndex,
      required String content,
      Value<String?> imagePath,
      Value<bool> isCorrect,
      Value<bool> undecided,
      Value<int> rowid,
    });
typedef $$BankOptionsTableUpdateCompanionBuilder =
    BankOptionsCompanion Function({
      Value<String> id,
      Value<String> bankQuestionId,
      Value<int> originalIndex,
      Value<String> content,
      Value<String?> imagePath,
      Value<bool> isCorrect,
      Value<bool> undecided,
      Value<int> rowid,
    });

final class $$BankOptionsTableReferences
    extends BaseReferences<_$AppDatabase, $BankOptionsTable, BankOption> {
  $$BankOptionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BankQuestionsTable _bankQuestionIdTable(_$AppDatabase db) => db
      .bankQuestions
      .createAlias('bank_option__bank_question_id__bank_question__id');

  $$BankQuestionsTableProcessedTableManager get bankQuestionId {
    final $_column = $_itemColumn<String>('bank_question_id')!;

    final manager = $$BankQuestionsTableTableManager(
      $_db,
      $_db.bankQuestions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bankQuestionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BankOptionsTableFilterComposer
    extends Composer<_$AppDatabase, $BankOptionsTable> {
  $$BankOptionsTableFilterComposer({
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

  ColumnFilters<bool> get undecided => $composableBuilder(
    column: $table.undecided,
    builder: (column) => ColumnFilters(column),
  );

  $$BankQuestionsTableFilterComposer get bankQuestionId {
    final $$BankQuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bankQuestionId,
      referencedTable: $db.bankQuestions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionsTableFilterComposer(
            $db: $db,
            $table: $db.bankQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankOptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $BankOptionsTable> {
  $$BankOptionsTableOrderingComposer({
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

  ColumnOrderings<bool> get undecided => $composableBuilder(
    column: $table.undecided,
    builder: (column) => ColumnOrderings(column),
  );

  $$BankQuestionsTableOrderingComposer get bankQuestionId {
    final $$BankQuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bankQuestionId,
      referencedTable: $db.bankQuestions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.bankQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankOptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankOptionsTable> {
  $$BankOptionsTableAnnotationComposer({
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

  GeneratedColumn<bool> get undecided =>
      $composableBuilder(column: $table.undecided, builder: (column) => column);

  $$BankQuestionsTableAnnotationComposer get bankQuestionId {
    final $$BankQuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bankQuestionId,
      referencedTable: $db.bankQuestions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankOptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankOptionsTable,
          BankOption,
          $$BankOptionsTableFilterComposer,
          $$BankOptionsTableOrderingComposer,
          $$BankOptionsTableAnnotationComposer,
          $$BankOptionsTableCreateCompanionBuilder,
          $$BankOptionsTableUpdateCompanionBuilder,
          (BankOption, $$BankOptionsTableReferences),
          BankOption,
          PrefetchHooks Function({bool bankQuestionId})
        > {
  $$BankOptionsTableTableManager(_$AppDatabase db, $BankOptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bankQuestionId = const Value.absent(),
                Value<int> originalIndex = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<bool> undecided = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BankOptionsCompanion(
                id: id,
                bankQuestionId: bankQuestionId,
                originalIndex: originalIndex,
                content: content,
                imagePath: imagePath,
                isCorrect: isCorrect,
                undecided: undecided,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bankQuestionId,
                required int originalIndex,
                required String content,
                Value<String?> imagePath = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<bool> undecided = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BankOptionsCompanion.insert(
                id: id,
                bankQuestionId: bankQuestionId,
                originalIndex: originalIndex,
                content: content,
                imagePath: imagePath,
                isCorrect: isCorrect,
                undecided: undecided,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BankOptionsTable, BankOption>(table),
                  $$BankOptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bankQuestionId = false}) {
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
                    if (bankQuestionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bankQuestionId,
                        referencedTable: $$BankOptionsTableReferences
                            ._bankQuestionIdTable(db),
                        referencedColumn: $$BankOptionsTableReferences
                            ._bankQuestionIdTable(db)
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

typedef $$BankOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankOptionsTable,
      BankOption,
      $$BankOptionsTableFilterComposer,
      $$BankOptionsTableOrderingComposer,
      $$BankOptionsTableAnnotationComposer,
      $$BankOptionsTableCreateCompanionBuilder,
      $$BankOptionsTableUpdateCompanionBuilder,
      (BankOption, $$BankOptionsTableReferences),
      BankOption,
      PrefetchHooks Function({bool bankQuestionId})
    >;
typedef $$BankDraftsTableCreateCompanionBuilder = BankDraftsCompanion Function({
  required String id,
  required BankDraft draft,
  Value<int> rowid,
});
typedef $$BankDraftsTableUpdateCompanionBuilder = BankDraftsCompanion Function({
  Value<String> id,
  Value<BankDraft> draft,
  Value<int> rowid,
});

class $$BankDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $BankDraftsTable> {
  $$BankDraftsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<BankDraft, BankDraft, String> get draft =>
      $composableBuilder(
        column: $table.draft,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$BankDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $BankDraftsTable> {
  $$BankDraftsTableOrderingComposer({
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

  ColumnOrderings<String> get draft => $composableBuilder(
    column: $table.draft,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BankDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankDraftsTable> {
  $$BankDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BankDraft, String> get draft =>
      $composableBuilder(column: $table.draft, builder: (column) => column);
}

class $$BankDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankDraftsTable,
          BankDraftRow,
          $$BankDraftsTableFilterComposer,
          $$BankDraftsTableOrderingComposer,
          $$BankDraftsTableAnnotationComposer,
          $$BankDraftsTableCreateCompanionBuilder,
          $$BankDraftsTableUpdateCompanionBuilder,
          (
            BankDraftRow,
            BaseReferences<_$AppDatabase, $BankDraftsTable, BankDraftRow>,
          ),
          BankDraftRow,
          PrefetchHooks Function()
        > {
  $$BankDraftsTableTableManager(_$AppDatabase db, $BankDraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<BankDraft> draft = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BankDraftsCompanion(id: id, draft: draft, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required BankDraft draft,
            Value<int> rowid = const Value.absent(),
          }) => BankDraftsCompanion.insert(id: id, draft: draft, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BankDraftsTable, BankDraftRow>(table),
                  BaseReferences<_$AppDatabase, $BankDraftsTable, BankDraftRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BankDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankDraftsTable,
      BankDraftRow,
      $$BankDraftsTableFilterComposer,
      $$BankDraftsTableOrderingComposer,
      $$BankDraftsTableAnnotationComposer,
      $$BankDraftsTableCreateCompanionBuilder,
      $$BankDraftsTableUpdateCompanionBuilder,
      (
        BankDraftRow,
        BaseReferences<_$AppDatabase, $BankDraftsTable, BankDraftRow>,
      ),
      BankDraftRow,
      PrefetchHooks Function()
    >;
typedef $$TagGroupsTableCreateCompanionBuilder = TagGroupsCompanion Function({
  required String id,
  required String name,
  required TagColor color,
  required bool singleSelect,
  required bool forQuestions,
  required bool forExamSets,
  required int position,
  Value<int> rowid,
});
typedef $$TagGroupsTableUpdateCompanionBuilder = TagGroupsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<TagColor> color,
  Value<bool> singleSelect,
  Value<bool> forQuestions,
  Value<bool> forExamSets,
  Value<int> position,
  Value<int> rowid,
});

final class $$TagGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $TagGroupsTable, TagGroup> {
  $$TagGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TagsTable, List<Tag>> _tagsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tags,
    aliasName: 'tag_group__id__tag__group_id',
  );

  $$TagsTableProcessedTableManager get tagsRefs {
    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $TagGroupsTable> {
  $$TagGroupsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TagColor, TagColor, String> get color =>
      $composableBuilder(
        column: $table.color,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get singleSelect => $composableBuilder(
    column: $table.singleSelect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get forQuestions => $composableBuilder(
    column: $table.forQuestions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get forExamSets => $composableBuilder(
    column: $table.forExamSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tagsRefs(
    Expression<bool> Function($$TagsTableFilterComposer f) f,
  ) {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $TagGroupsTable> {
  $$TagGroupsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get singleSelect => $composableBuilder(
    column: $table.singleSelect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get forQuestions => $composableBuilder(
    column: $table.forQuestions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get forExamSets => $composableBuilder(
    column: $table.forExamSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagGroupsTable> {
  $$TagGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TagColor, String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<bool> get singleSelect => $composableBuilder(
    column: $table.singleSelect,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get forQuestions => $composableBuilder(
    column: $table.forQuestions,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get forExamSets => $composableBuilder(
    column: $table.forExamSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  Expression<T> tagsRefs<T extends Object>(
    Expression<T> Function($$TagsTableAnnotationComposer a) f,
  ) {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagGroupsTable,
          TagGroup,
          $$TagGroupsTableFilterComposer,
          $$TagGroupsTableOrderingComposer,
          $$TagGroupsTableAnnotationComposer,
          $$TagGroupsTableCreateCompanionBuilder,
          $$TagGroupsTableUpdateCompanionBuilder,
          (TagGroup, $$TagGroupsTableReferences),
          TagGroup,
          PrefetchHooks Function({bool tagsRefs})
        > {
  $$TagGroupsTableTableManager(_$AppDatabase db, $TagGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<TagColor> color = const Value.absent(),
                Value<bool> singleSelect = const Value.absent(),
                Value<bool> forQuestions = const Value.absent(),
                Value<bool> forExamSets = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagGroupsCompanion(
                id: id,
                name: name,
                color: color,
                singleSelect: singleSelect,
                forQuestions: forQuestions,
                forExamSets: forExamSets,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required TagColor color,
                required bool singleSelect,
                required bool forQuestions,
                required bool forExamSets,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => TagGroupsCompanion.insert(
                id: id,
                name: name,
                color: color,
                singleSelect: singleSelect,
                forQuestions: forQuestions,
                forExamSets: forExamSets,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagGroupsTable, TagGroup>(table),
                  $$TagGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tagsRefs) db.tags],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tagsRefs)
                    await $_getPrefetchedDataByColumns<
                      TagGroup,
                      $TagGroupsTable,
                      Tag,
                      $TagsTable
                    >(
                      currentTable: table,
                      referencedTable: $$TagGroupsTableReferences
                          ._tagsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TagGroupsTableReferences(db, table, p0).tagsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TagGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagGroupsTable,
      TagGroup,
      $$TagGroupsTableFilterComposer,
      $$TagGroupsTableOrderingComposer,
      $$TagGroupsTableAnnotationComposer,
      $$TagGroupsTableCreateCompanionBuilder,
      $$TagGroupsTableUpdateCompanionBuilder,
      (TagGroup, $$TagGroupsTableReferences),
      TagGroup,
      PrefetchHooks Function({bool tagsRefs})
    >;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  required String id,
  required String groupId,
  required String name,
  required int position,
  Value<int> rowid,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<String> id,
  Value<String> groupId,
  Value<String> name,
  Value<int> position,
  Value<int> rowid,
});

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, Tag> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TagGroupsTable _groupIdTable(_$AppDatabase db) =>
      db.tagGroups.createAlias('tag__group_id__tag_group__id');

  $$TagGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<String>('group_id')!;

    final manager = $$TagGroupsTableTableManager(
      $_db,
      $_db.tagGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$BankQuestionTagsTable, List<BankQuestionTag>>
  _bankQuestionTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bankQuestionTags,
    aliasName: 'tag__id__bank_question_tag__tag_id',
  );

  $$BankQuestionTagsTableProcessedTableManager get bankQuestionTagsRefs {
    final manager = $$BankQuestionTagsTableTableManager(
      $_db,
      $_db.bankQuestionTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bankQuestionTagsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamSetTagsTable, List<ExamSetTag>>
  _examSetTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examSetTags,
    aliasName: 'tag__id__exam_set_tag__tag_id',
  );

  $$ExamSetTagsTableProcessedTableManager get examSetTagsRefs {
    final manager = $$ExamSetTagsTableTableManager(
      $_db,
      $_db.examSetTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_examSetTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$TagGroupsTableFilterComposer get groupId {
    final $$TagGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.tagGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagGroupsTableFilterComposer(
            $db: $db,
            $table: $db.tagGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> bankQuestionTagsRefs(
    Expression<bool> Function($$BankQuestionTagsTableFilterComposer f) f,
  ) {
    final $$BankQuestionTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bankQuestionTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionTagsTableFilterComposer(
            $db: $db,
            $table: $db.bankQuestionTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> examSetTagsRefs(
    Expression<bool> Function($$ExamSetTagsTableFilterComposer f) f,
  ) {
    final $$ExamSetTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examSetTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetTagsTableFilterComposer(
            $db: $db,
            $table: $db.examSetTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$TagGroupsTableOrderingComposer get groupId {
    final $$TagGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.tagGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.tagGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$TagGroupsTableAnnotationComposer get groupId {
    final $$TagGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.tagGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.tagGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> bankQuestionTagsRefs<T extends Object>(
    Expression<T> Function($$BankQuestionTagsTableAnnotationComposer a) f,
  ) {
    final $$BankQuestionTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bankQuestionTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankQuestionTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> examSetTagsRefs<T extends Object>(
    Expression<T> Function($$ExamSetTagsTableAnnotationComposer a) f,
  ) {
    final $$ExamSetTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examSetTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamSetTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.examSetTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, $$TagsTableReferences),
          Tag,
          PrefetchHooks Function({
            bool groupId,
            bool bankQuestionTagsRefs,
            bool examSetTagsRefs,
          })
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                groupId: groupId,
                name: name,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String name,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                groupId: groupId,
                name: name,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, Tag>(table),
                  $$TagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                groupId = false,
                bankQuestionTagsRefs = false,
                examSetTagsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bankQuestionTagsRefs) db.bankQuestionTags,
                    if (examSetTagsRefs) db.examSetTags,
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
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$TagsTableReferences
                                ._groupIdTable(db),
                            referencedColumn: $$TagsTableReferences
                                ._groupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bankQuestionTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          Tag,
                          $TagsTable,
                          BankQuestionTag,
                          $BankQuestionTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TagsTableReferences
                              ._bankQuestionTagsRefsTable(db),
                          managerFromTypedResult: (p0) => $$TagsTableReferences(
                            db,
                            table,
                            p0,
                          ).bankQuestionTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tag_id',
                          typedResults: items,
                        ),
                      if (examSetTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          Tag,
                          $TagsTable,
                          ExamSetTag,
                          $ExamSetTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TagsTableReferences
                              ._examSetTagsRefsTable(db),
                          managerFromTypedResult: (p0) => $$TagsTableReferences(
                            db,
                            table,
                            p0,
                          ).examSetTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tag_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, $$TagsTableReferences),
      Tag,
      PrefetchHooks Function({
        bool groupId,
        bool bankQuestionTagsRefs,
        bool examSetTagsRefs,
      })
    >;
typedef $$BankQuestionTagsTableCreateCompanionBuilder =
    BankQuestionTagsCompanion Function({
      required String bankQuestionId,
      required String tagId,
      Value<int> rowid,
    });
typedef $$BankQuestionTagsTableUpdateCompanionBuilder =
    BankQuestionTagsCompanion Function({
      Value<String> bankQuestionId,
      Value<String> tagId,
      Value<int> rowid,
    });

final class $$BankQuestionTagsTableReferences
    extends
        BaseReferences<_$AppDatabase, $BankQuestionTagsTable, BankQuestionTag> {
  $$BankQuestionTagsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BankQuestionsTable _bankQuestionIdTable(_$AppDatabase db) => db
      .bankQuestions
      .createAlias('bank_question_tag__bank_question_id__bank_question__id');

  $$BankQuestionsTableProcessedTableManager get bankQuestionId {
    final $_column = $_itemColumn<String>('bank_question_id')!;

    final manager = $$BankQuestionsTableTableManager(
      $_db,
      $_db.bankQuestions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bankQuestionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTable _tagIdTable(_$AppDatabase db) =>
      db.tags.createAlias('bank_question_tag__tag_id__tag__id');

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<String>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BankQuestionTagsTableFilterComposer
    extends Composer<_$AppDatabase, $BankQuestionTagsTable> {
  $$BankQuestionTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$BankQuestionsTableFilterComposer get bankQuestionId {
    final $$BankQuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bankQuestionId,
      referencedTable: $db.bankQuestions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionsTableFilterComposer(
            $db: $db,
            $table: $db.bankQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankQuestionTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $BankQuestionTagsTable> {
  $$BankQuestionTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$BankQuestionsTableOrderingComposer get bankQuestionId {
    final $$BankQuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bankQuestionId,
      referencedTable: $db.bankQuestions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.bankQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankQuestionTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankQuestionTagsTable> {
  $$BankQuestionTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$BankQuestionsTableAnnotationComposer get bankQuestionId {
    final $$BankQuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bankQuestionId,
      referencedTable: $db.bankQuestions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BankQuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bankQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BankQuestionTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankQuestionTagsTable,
          BankQuestionTag,
          $$BankQuestionTagsTableFilterComposer,
          $$BankQuestionTagsTableOrderingComposer,
          $$BankQuestionTagsTableAnnotationComposer,
          $$BankQuestionTagsTableCreateCompanionBuilder,
          $$BankQuestionTagsTableUpdateCompanionBuilder,
          (BankQuestionTag, $$BankQuestionTagsTableReferences),
          BankQuestionTag,
          PrefetchHooks Function({bool bankQuestionId, bool tagId})
        > {
  $$BankQuestionTagsTableTableManager(
    _$AppDatabase db,
    $BankQuestionTagsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankQuestionTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankQuestionTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankQuestionTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bankQuestionId = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BankQuestionTagsCompanion(
                bankQuestionId: bankQuestionId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bankQuestionId,
                required String tagId,
                Value<int> rowid = const Value.absent(),
              }) => BankQuestionTagsCompanion.insert(
                bankQuestionId: bankQuestionId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BankQuestionTagsTable, BankQuestionTag>(table),
                  $$BankQuestionTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bankQuestionId = false, tagId = false}) {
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
                    if (bankQuestionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bankQuestionId,
                        referencedTable: $$BankQuestionTagsTableReferences
                            ._bankQuestionIdTable(db),
                        referencedColumn: $$BankQuestionTagsTableReferences
                            ._bankQuestionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$BankQuestionTagsTableReferences
                            ._tagIdTable(db),
                        referencedColumn: $$BankQuestionTagsTableReferences
                            ._tagIdTable(db)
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

typedef $$BankQuestionTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankQuestionTagsTable,
      BankQuestionTag,
      $$BankQuestionTagsTableFilterComposer,
      $$BankQuestionTagsTableOrderingComposer,
      $$BankQuestionTagsTableAnnotationComposer,
      $$BankQuestionTagsTableCreateCompanionBuilder,
      $$BankQuestionTagsTableUpdateCompanionBuilder,
      (BankQuestionTag, $$BankQuestionTagsTableReferences),
      BankQuestionTag,
      PrefetchHooks Function({bool bankQuestionId, bool tagId})
    >;
typedef $$ExamSetTagsTableCreateCompanionBuilder =
    ExamSetTagsCompanion Function({
      required String examSetId,
      required String tagId,
      Value<int> rowid,
    });
typedef $$ExamSetTagsTableUpdateCompanionBuilder =
    ExamSetTagsCompanion Function({
      Value<String> examSetId,
      Value<String> tagId,
      Value<int> rowid,
    });

final class $$ExamSetTagsTableReferences
    extends BaseReferences<_$AppDatabase, $ExamSetTagsTable, ExamSetTag> {
  $$ExamSetTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamSetsTable _examSetIdTable(_$AppDatabase db) =>
      db.examSets.createAlias('exam_set_tag__exam_set_id__exam_set__id');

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

  static $TagsTable _tagIdTable(_$AppDatabase db) =>
      db.tags.createAlias('exam_set_tag__tag_id__tag__id');

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<String>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExamSetTagsTableFilterComposer
    extends Composer<_$AppDatabase, $ExamSetTagsTable> {
  $$ExamSetTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamSetTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamSetTagsTable> {
  $$ExamSetTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamSetTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamSetTagsTable> {
  $$ExamSetTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamSetTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamSetTagsTable,
          ExamSetTag,
          $$ExamSetTagsTableFilterComposer,
          $$ExamSetTagsTableOrderingComposer,
          $$ExamSetTagsTableAnnotationComposer,
          $$ExamSetTagsTableCreateCompanionBuilder,
          $$ExamSetTagsTableUpdateCompanionBuilder,
          (ExamSetTag, $$ExamSetTagsTableReferences),
          ExamSetTag,
          PrefetchHooks Function({bool examSetId, bool tagId})
        > {
  $$ExamSetTagsTableTableManager(_$AppDatabase db, $ExamSetTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamSetTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamSetTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamSetTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> examSetId = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamSetTagsCompanion(
                examSetId: examSetId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String examSetId,
                required String tagId,
                Value<int> rowid = const Value.absent(),
              }) => ExamSetTagsCompanion.insert(
                examSetId: examSetId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamSetTagsTable, ExamSetTag>(table),
                  $$ExamSetTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({examSetId = false, tagId = false}) {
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
                    if (examSetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examSetId,
                        referencedTable: $$ExamSetTagsTableReferences
                            ._examSetIdTable(db),
                        referencedColumn: $$ExamSetTagsTableReferences
                            ._examSetIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$ExamSetTagsTableReferences
                            ._tagIdTable(db),
                        referencedColumn: $$ExamSetTagsTableReferences
                            ._tagIdTable(db)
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

typedef $$ExamSetTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamSetTagsTable,
      ExamSetTag,
      $$ExamSetTagsTableFilterComposer,
      $$ExamSetTagsTableOrderingComposer,
      $$ExamSetTagsTableAnnotationComposer,
      $$ExamSetTagsTableCreateCompanionBuilder,
      $$ExamSetTagsTableUpdateCompanionBuilder,
      (ExamSetTag, $$ExamSetTagsTableReferences),
      ExamSetTag,
      PrefetchHooks Function({bool examSetId, bool tagId})
    >;
typedef $$PrintHeadersTableCreateCompanionBuilder =
    PrintHeadersCompanion Function({
      Value<int> id,
      Value<String?> department,
      Value<String?> school,
      Value<String?> groupName,
      Value<String?> schoolYear,
    });
typedef $$PrintHeadersTableUpdateCompanionBuilder =
    PrintHeadersCompanion Function({
      Value<int> id,
      Value<String?> department,
      Value<String?> school,
      Value<String?> groupName,
      Value<String?> schoolYear,
    });

class $$PrintHeadersTableFilterComposer
    extends Composer<_$AppDatabase, $PrintHeadersTable> {
  $$PrintHeadersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get school => $composableBuilder(
    column: $table.school,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schoolYear => $composableBuilder(
    column: $table.schoolYear,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrintHeadersTableOrderingComposer
    extends Composer<_$AppDatabase, $PrintHeadersTable> {
  $$PrintHeadersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get school => $composableBuilder(
    column: $table.school,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schoolYear => $composableBuilder(
    column: $table.schoolYear,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrintHeadersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrintHeadersTable> {
  $$PrintHeadersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => column,
  );

  GeneratedColumn<String> get school =>
      $composableBuilder(column: $table.school, builder: (column) => column);

  GeneratedColumn<String> get groupName =>
      $composableBuilder(column: $table.groupName, builder: (column) => column);

  GeneratedColumn<String> get schoolYear => $composableBuilder(
    column: $table.schoolYear,
    builder: (column) => column,
  );
}

class $$PrintHeadersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrintHeadersTable,
          PrintHeaderRow,
          $$PrintHeadersTableFilterComposer,
          $$PrintHeadersTableOrderingComposer,
          $$PrintHeadersTableAnnotationComposer,
          $$PrintHeadersTableCreateCompanionBuilder,
          $$PrintHeadersTableUpdateCompanionBuilder,
          (
            PrintHeaderRow,
            BaseReferences<_$AppDatabase, $PrintHeadersTable, PrintHeaderRow>,
          ),
          PrintHeaderRow,
          PrefetchHooks Function()
        > {
  $$PrintHeadersTableTableManager(_$AppDatabase db, $PrintHeadersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrintHeadersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrintHeadersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrintHeadersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<String?> school = const Value.absent(),
                Value<String?> groupName = const Value.absent(),
                Value<String?> schoolYear = const Value.absent(),
              }) => PrintHeadersCompanion(
                id: id,
                department: department,
                school: school,
                groupName: groupName,
                schoolYear: schoolYear,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<String?> school = const Value.absent(),
                Value<String?> groupName = const Value.absent(),
                Value<String?> schoolYear = const Value.absent(),
              }) => PrintHeadersCompanion.insert(
                id: id,
                department: department,
                school: school,
                groupName: groupName,
                schoolYear: schoolYear,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrintHeadersTable, PrintHeaderRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PrintHeadersTable,
                    PrintHeaderRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrintHeadersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrintHeadersTable,
      PrintHeaderRow,
      $$PrintHeadersTableFilterComposer,
      $$PrintHeadersTableOrderingComposer,
      $$PrintHeadersTableAnnotationComposer,
      $$PrintHeadersTableCreateCompanionBuilder,
      $$PrintHeadersTableUpdateCompanionBuilder,
      (
        PrintHeaderRow,
        BaseReferences<_$AppDatabase, $PrintHeadersTable, PrintHeaderRow>,
      ),
      PrintHeaderRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> gradingSound,
      Value<bool> gradingVibration,
      Value<bool> onboardingDone,
      Value<bool> gradingAutoAdvance,
      Value<double> defaultMaxScore,
      Value<double> defaultRoundingStep,
      Value<int> defaultVariantCount,
      Value<double> defaultPdfFontSize,
      Value<bool> crashReports,
      Value<String> bankFilterTagIds,
      Value<BankSort> bankSort,
      Value<String?> bankGroupBy,
      Value<String> examFilterTagIds,
      Value<ExamSort> examSort,
      Value<String?> examGroupBy,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> gradingSound,
      Value<bool> gradingVibration,
      Value<bool> onboardingDone,
      Value<bool> gradingAutoAdvance,
      Value<double> defaultMaxScore,
      Value<double> defaultRoundingStep,
      Value<int> defaultVariantCount,
      Value<double> defaultPdfFontSize,
      Value<bool> crashReports,
      Value<String> bankFilterTagIds,
      Value<BankSort> bankSort,
      Value<String?> bankGroupBy,
      Value<String> examFilterTagIds,
      Value<ExamSort> examSort,
      Value<String?> examGroupBy,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gradingSound => $composableBuilder(
    column: $table.gradingSound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gradingVibration => $composableBuilder(
    column: $table.gradingVibration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gradingAutoAdvance => $composableBuilder(
    column: $table.gradingAutoAdvance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultMaxScore => $composableBuilder(
    column: $table.defaultMaxScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultRoundingStep => $composableBuilder(
    column: $table.defaultRoundingStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultVariantCount => $composableBuilder(
    column: $table.defaultVariantCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultPdfFontSize => $composableBuilder(
    column: $table.defaultPdfFontSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get crashReports => $composableBuilder(
    column: $table.crashReports,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bankFilterTagIds => $composableBuilder(
    column: $table.bankFilterTagIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BankSort, BankSort, String> get bankSort =>
      $composableBuilder(
        column: $table.bankSort,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get bankGroupBy => $composableBuilder(
    column: $table.bankGroupBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examFilterTagIds => $composableBuilder(
    column: $table.examFilterTagIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExamSort, ExamSort, String> get examSort =>
      $composableBuilder(
        column: $table.examSort,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get examGroupBy => $composableBuilder(
    column: $table.examGroupBy,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gradingSound => $composableBuilder(
    column: $table.gradingSound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gradingVibration => $composableBuilder(
    column: $table.gradingVibration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gradingAutoAdvance => $composableBuilder(
    column: $table.gradingAutoAdvance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultMaxScore => $composableBuilder(
    column: $table.defaultMaxScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultRoundingStep => $composableBuilder(
    column: $table.defaultRoundingStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultVariantCount => $composableBuilder(
    column: $table.defaultVariantCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultPdfFontSize => $composableBuilder(
    column: $table.defaultPdfFontSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get crashReports => $composableBuilder(
    column: $table.crashReports,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankFilterTagIds => $composableBuilder(
    column: $table.bankFilterTagIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankSort => $composableBuilder(
    column: $table.bankSort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankGroupBy => $composableBuilder(
    column: $table.bankGroupBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examFilterTagIds => $composableBuilder(
    column: $table.examFilterTagIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examSort => $composableBuilder(
    column: $table.examSort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examGroupBy => $composableBuilder(
    column: $table.examGroupBy,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get gradingSound => $composableBuilder(
    column: $table.gradingSound,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get gradingVibration => $composableBuilder(
    column: $table.gradingVibration,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingDone => $composableBuilder(
    column: $table.onboardingDone,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get gradingAutoAdvance => $composableBuilder(
    column: $table.gradingAutoAdvance,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultMaxScore => $composableBuilder(
    column: $table.defaultMaxScore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultRoundingStep => $composableBuilder(
    column: $table.defaultRoundingStep,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultVariantCount => $composableBuilder(
    column: $table.defaultVariantCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultPdfFontSize => $composableBuilder(
    column: $table.defaultPdfFontSize,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get crashReports => $composableBuilder(
    column: $table.crashReports,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bankFilterTagIds => $composableBuilder(
    column: $table.bankFilterTagIds,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<BankSort, String> get bankSort =>
      $composableBuilder(column: $table.bankSort, builder: (column) => column);

  GeneratedColumn<String> get bankGroupBy => $composableBuilder(
    column: $table.bankGroupBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get examFilterTagIds => $composableBuilder(
    column: $table.examFilterTagIds,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ExamSort, String> get examSort =>
      $composableBuilder(column: $table.examSort, builder: (column) => column);

  GeneratedColumn<String> get examGroupBy => $composableBuilder(
    column: $table.examGroupBy,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> gradingSound = const Value.absent(),
                Value<bool> gradingVibration = const Value.absent(),
                Value<bool> onboardingDone = const Value.absent(),
                Value<bool> gradingAutoAdvance = const Value.absent(),
                Value<double> defaultMaxScore = const Value.absent(),
                Value<double> defaultRoundingStep = const Value.absent(),
                Value<int> defaultVariantCount = const Value.absent(),
                Value<double> defaultPdfFontSize = const Value.absent(),
                Value<bool> crashReports = const Value.absent(),
                Value<String> bankFilterTagIds = const Value.absent(),
                Value<BankSort> bankSort = const Value.absent(),
                Value<String?> bankGroupBy = const Value.absent(),
                Value<String> examFilterTagIds = const Value.absent(),
                Value<ExamSort> examSort = const Value.absent(),
                Value<String?> examGroupBy = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                gradingSound: gradingSound,
                gradingVibration: gradingVibration,
                onboardingDone: onboardingDone,
                gradingAutoAdvance: gradingAutoAdvance,
                defaultMaxScore: defaultMaxScore,
                defaultRoundingStep: defaultRoundingStep,
                defaultVariantCount: defaultVariantCount,
                defaultPdfFontSize: defaultPdfFontSize,
                crashReports: crashReports,
                bankFilterTagIds: bankFilterTagIds,
                bankSort: bankSort,
                bankGroupBy: bankGroupBy,
                examFilterTagIds: examFilterTagIds,
                examSort: examSort,
                examGroupBy: examGroupBy,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> gradingSound = const Value.absent(),
                Value<bool> gradingVibration = const Value.absent(),
                Value<bool> onboardingDone = const Value.absent(),
                Value<bool> gradingAutoAdvance = const Value.absent(),
                Value<double> defaultMaxScore = const Value.absent(),
                Value<double> defaultRoundingStep = const Value.absent(),
                Value<int> defaultVariantCount = const Value.absent(),
                Value<double> defaultPdfFontSize = const Value.absent(),
                Value<bool> crashReports = const Value.absent(),
                Value<String> bankFilterTagIds = const Value.absent(),
                Value<BankSort> bankSort = const Value.absent(),
                Value<String?> bankGroupBy = const Value.absent(),
                Value<String> examFilterTagIds = const Value.absent(),
                Value<ExamSort> examSort = const Value.absent(),
                Value<String?> examGroupBy = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                gradingSound: gradingSound,
                gradingVibration: gradingVibration,
                onboardingDone: onboardingDone,
                gradingAutoAdvance: gradingAutoAdvance,
                defaultMaxScore: defaultMaxScore,
                defaultRoundingStep: defaultRoundingStep,
                defaultVariantCount: defaultVariantCount,
                defaultPdfFontSize: defaultPdfFontSize,
                crashReports: crashReports,
                bankFilterTagIds: bankFilterTagIds,
                bankSort: bankSort,
                bankGroupBy: bankGroupBy,
                examFilterTagIds: examFilterTagIds,
                examSort: examSort,
                examGroupBy: examGroupBy,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $$SchoolClassesTableCreateCompanionBuilder =
    SchoolClassesCompanion Function({
      required String id,
      required String name,
      Value<int> rowid,
    });
typedef $$SchoolClassesTableUpdateCompanionBuilder =
    SchoolClassesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> rowid,
    });

final class $$SchoolClassesTableReferences
    extends
        BaseReferences<_$AppDatabase, $SchoolClassesTable, SchoolClassesData> {
  $$SchoolClassesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PupilsTable, List<Pupil>> _pupilsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pupils,
    aliasName: 'school_classes__id__pupils__class_id',
  );

  $$PupilsTableProcessedTableManager get pupilsRefs {
    final manager = $$PupilsTableTableManager(
      $_db,
      $_db.pupils,
    ).filter((f) => f.classId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pupilsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamClassesTable, List<ExamClassesData>>
  _examClassesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examClasses,
    aliasName: 'school_classes__id__exam_classes__class_id',
  );

  $$ExamClassesTableProcessedTableManager get examClassesRefs {
    final manager = $$ExamClassesTableTableManager(
      $_db,
      $_db.examClasses,
    ).filter((f) => f.classId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_examClassesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SchoolClassesTableFilterComposer
    extends Composer<_$AppDatabase, $SchoolClassesTable> {
  $$SchoolClassesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pupilsRefs(
    Expression<bool> Function($$PupilsTableFilterComposer f) f,
  ) {
    final $$PupilsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pupils,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PupilsTableFilterComposer(
            $db: $db,
            $table: $db.pupils,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> examClassesRefs(
    Expression<bool> Function($$ExamClassesTableFilterComposer f) f,
  ) {
    final $$ExamClassesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examClasses,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamClassesTableFilterComposer(
            $db: $db,
            $table: $db.examClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SchoolClassesTableOrderingComposer
    extends Composer<_$AppDatabase, $SchoolClassesTable> {
  $$SchoolClassesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SchoolClassesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SchoolClassesTable> {
  $$SchoolClassesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> pupilsRefs<T extends Object>(
    Expression<T> Function($$PupilsTableAnnotationComposer a) f,
  ) {
    final $$PupilsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pupils,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PupilsTableAnnotationComposer(
            $db: $db,
            $table: $db.pupils,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> examClassesRefs<T extends Object>(
    Expression<T> Function($$ExamClassesTableAnnotationComposer a) f,
  ) {
    final $$ExamClassesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examClasses,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamClassesTableAnnotationComposer(
            $db: $db,
            $table: $db.examClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SchoolClassesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SchoolClassesTable,
          SchoolClassesData,
          $$SchoolClassesTableFilterComposer,
          $$SchoolClassesTableOrderingComposer,
          $$SchoolClassesTableAnnotationComposer,
          $$SchoolClassesTableCreateCompanionBuilder,
          $$SchoolClassesTableUpdateCompanionBuilder,
          (SchoolClassesData, $$SchoolClassesTableReferences),
          SchoolClassesData,
          PrefetchHooks Function({bool pupilsRefs, bool examClassesRefs})
        > {
  $$SchoolClassesTableTableManager(_$AppDatabase db, $SchoolClassesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchoolClassesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SchoolClassesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SchoolClassesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SchoolClassesCompanion(id: id, name: name, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<int> rowid = const Value.absent(),
          }) => SchoolClassesCompanion.insert(id: id, name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SchoolClassesTable, SchoolClassesData>(table),
                  $$SchoolClassesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({pupilsRefs = false, examClassesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pupilsRefs) db.pupils,
                    if (examClassesRefs) db.examClasses,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pupilsRefs)
                        await $_getPrefetchedDataByColumns<
                          SchoolClassesData,
                          $SchoolClassesTable,
                          Pupil,
                          $PupilsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SchoolClassesTableReferences
                              ._pupilsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchoolClassesTableReferences(
                                db,
                                table,
                                p0,
                              ).pupilsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (examClassesRefs)
                        await $_getPrefetchedDataByColumns<
                          SchoolClassesData,
                          $SchoolClassesTable,
                          ExamClassesData,
                          $ExamClassesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SchoolClassesTableReferences
                              ._examClassesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchoolClassesTableReferences(
                                db,
                                table,
                                p0,
                              ).examClassesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SchoolClassesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SchoolClassesTable,
      SchoolClassesData,
      $$SchoolClassesTableFilterComposer,
      $$SchoolClassesTableOrderingComposer,
      $$SchoolClassesTableAnnotationComposer,
      $$SchoolClassesTableCreateCompanionBuilder,
      $$SchoolClassesTableUpdateCompanionBuilder,
      (SchoolClassesData, $$SchoolClassesTableReferences),
      SchoolClassesData,
      PrefetchHooks Function({bool pupilsRefs, bool examClassesRefs})
    >;
typedef $$PupilsTableCreateCompanionBuilder = PupilsCompanion Function({
  required String classId,
  required String studentCode,
  required String fullName,
  Value<int> rowid,
});
typedef $$PupilsTableUpdateCompanionBuilder = PupilsCompanion Function({
  Value<String> classId,
  Value<String> studentCode,
  Value<String> fullName,
  Value<int> rowid,
});

final class $$PupilsTableReferences
    extends BaseReferences<_$AppDatabase, $PupilsTable, Pupil> {
  $$PupilsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SchoolClassesTable _classIdTable(_$AppDatabase db) =>
      db.schoolClasses.createAlias('pupils__class_id__school_classes__id');

  $$SchoolClassesTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

    final manager = $$SchoolClassesTableTableManager(
      $_db,
      $_db.schoolClasses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PupilsTableFilterComposer
    extends Composer<_$AppDatabase, $PupilsTable> {
  $$PupilsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get studentCode => $composableBuilder(
    column: $table.studentCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  $$SchoolClassesTableFilterComposer get classId {
    final $$SchoolClassesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableFilterComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PupilsTableOrderingComposer
    extends Composer<_$AppDatabase, $PupilsTable> {
  $$PupilsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get studentCode => $composableBuilder(
    column: $table.studentCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchoolClassesTableOrderingComposer get classId {
    final $$SchoolClassesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableOrderingComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PupilsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PupilsTable> {
  $$PupilsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get studentCode => $composableBuilder(
    column: $table.studentCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  $$SchoolClassesTableAnnotationComposer get classId {
    final $$SchoolClassesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableAnnotationComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PupilsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PupilsTable,
          Pupil,
          $$PupilsTableFilterComposer,
          $$PupilsTableOrderingComposer,
          $$PupilsTableAnnotationComposer,
          $$PupilsTableCreateCompanionBuilder,
          $$PupilsTableUpdateCompanionBuilder,
          (Pupil, $$PupilsTableReferences),
          Pupil,
          PrefetchHooks Function({bool classId})
        > {
  $$PupilsTableTableManager(_$AppDatabase db, $PupilsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PupilsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PupilsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PupilsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> classId = const Value.absent(),
                Value<String> studentCode = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PupilsCompanion(
                classId: classId,
                studentCode: studentCode,
                fullName: fullName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String classId,
                required String studentCode,
                required String fullName,
                Value<int> rowid = const Value.absent(),
              }) => PupilsCompanion.insert(
                classId: classId,
                studentCode: studentCode,
                fullName: fullName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PupilsTable, Pupil>(table),
                  $$PupilsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({classId = false}) {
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
                    if (classId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.classId,
                        referencedTable: $$PupilsTableReferences._classIdTable(
                          db,
                        ),
                        referencedColumn: $$PupilsTableReferences
                            ._classIdTable(db)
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

typedef $$PupilsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PupilsTable,
      Pupil,
      $$PupilsTableFilterComposer,
      $$PupilsTableOrderingComposer,
      $$PupilsTableAnnotationComposer,
      $$PupilsTableCreateCompanionBuilder,
      $$PupilsTableUpdateCompanionBuilder,
      (Pupil, $$PupilsTableReferences),
      Pupil,
      PrefetchHooks Function({bool classId})
    >;
typedef $$ExamClassesTableCreateCompanionBuilder =
    ExamClassesCompanion Function({
      required String examSetId,
      required String classId,
      Value<int> rowid,
    });
typedef $$ExamClassesTableUpdateCompanionBuilder =
    ExamClassesCompanion Function({
      Value<String> examSetId,
      Value<String> classId,
      Value<int> rowid,
    });

final class $$ExamClassesTableReferences
    extends BaseReferences<_$AppDatabase, $ExamClassesTable, ExamClassesData> {
  $$ExamClassesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamSetsTable _examSetIdTable(_$AppDatabase db) =>
      db.examSets.createAlias('exam_classes__exam_set_id__exam_set__id');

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

  static $SchoolClassesTable _classIdTable(_$AppDatabase db) => db.schoolClasses
      .createAlias('exam_classes__class_id__school_classes__id');

  $$SchoolClassesTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

    final manager = $$SchoolClassesTableTableManager(
      $_db,
      $_db.schoolClasses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExamClassesTableFilterComposer
    extends Composer<_$AppDatabase, $ExamClassesTable> {
  $$ExamClassesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

  $$SchoolClassesTableFilterComposer get classId {
    final $$SchoolClassesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableFilterComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamClassesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamClassesTable> {
  $$ExamClassesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

  $$SchoolClassesTableOrderingComposer get classId {
    final $$SchoolClassesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableOrderingComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamClassesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamClassesTable> {
  $$ExamClassesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

  $$SchoolClassesTableAnnotationComposer get classId {
    final $$SchoolClassesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableAnnotationComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamClassesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamClassesTable,
          ExamClassesData,
          $$ExamClassesTableFilterComposer,
          $$ExamClassesTableOrderingComposer,
          $$ExamClassesTableAnnotationComposer,
          $$ExamClassesTableCreateCompanionBuilder,
          $$ExamClassesTableUpdateCompanionBuilder,
          (ExamClassesData, $$ExamClassesTableReferences),
          ExamClassesData,
          PrefetchHooks Function({bool examSetId, bool classId})
        > {
  $$ExamClassesTableTableManager(_$AppDatabase db, $ExamClassesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamClassesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamClassesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamClassesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> examSetId = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamClassesCompanion(
                examSetId: examSetId,
                classId: classId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String examSetId,
                required String classId,
                Value<int> rowid = const Value.absent(),
              }) => ExamClassesCompanion.insert(
                examSetId: examSetId,
                classId: classId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamClassesTable, ExamClassesData>(table),
                  $$ExamClassesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({examSetId = false, classId = false}) {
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
                    if (examSetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examSetId,
                        referencedTable: $$ExamClassesTableReferences
                            ._examSetIdTable(db),
                        referencedColumn: $$ExamClassesTableReferences
                            ._examSetIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (classId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.classId,
                        referencedTable: $$ExamClassesTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$ExamClassesTableReferences
                            ._classIdTable(db)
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

typedef $$ExamClassesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamClassesTable,
      ExamClassesData,
      $$ExamClassesTableFilterComposer,
      $$ExamClassesTableOrderingComposer,
      $$ExamClassesTableAnnotationComposer,
      $$ExamClassesTableCreateCompanionBuilder,
      $$ExamClassesTableUpdateCompanionBuilder,
      (ExamClassesData, $$ExamClassesTableReferences),
      ExamClassesData,
      PrefetchHooks Function({bool examSetId, bool classId})
    >;
typedef $$AnswerChangesTableCreateCompanionBuilder =
    AnswerChangesCompanion Function({
      required String id,
      required String examSetId,
      required String questionId,
      required int position,
      required int fromAnswer,
      required int toAnswer,
      required DateTime changedAt,
      required int regradedCount,
      required int changedScoreCount,
      Value<int> rowid,
    });
typedef $$AnswerChangesTableUpdateCompanionBuilder =
    AnswerChangesCompanion Function({
      Value<String> id,
      Value<String> examSetId,
      Value<String> questionId,
      Value<int> position,
      Value<int> fromAnswer,
      Value<int> toAnswer,
      Value<DateTime> changedAt,
      Value<int> regradedCount,
      Value<int> changedScoreCount,
      Value<int> rowid,
    });

final class $$AnswerChangesTableReferences
    extends BaseReferences<_$AppDatabase, $AnswerChangesTable, AnswerChange> {
  $$AnswerChangesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExamSetsTable _examSetIdTable(_$AppDatabase db) =>
      db.examSets.createAlias('answer_change__exam_set_id__exam_set__id');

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

  static $QuestionsTable _questionIdTable(_$AppDatabase db) =>
      db.questions.createAlias('answer_change__question_id__question__id');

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

class $$AnswerChangesTableFilterComposer
    extends Composer<_$AppDatabase, $AnswerChangesTable> {
  $$AnswerChangesTableFilterComposer({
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

  ColumnFilters<int> get fromAnswer => $composableBuilder(
    column: $table.fromAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toAnswer => $composableBuilder(
    column: $table.toAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get regradedCount => $composableBuilder(
    column: $table.regradedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changedScoreCount => $composableBuilder(
    column: $table.changedScoreCount,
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

class $$AnswerChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $AnswerChangesTable> {
  $$AnswerChangesTableOrderingComposer({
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

  ColumnOrderings<int> get fromAnswer => $composableBuilder(
    column: $table.fromAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toAnswer => $composableBuilder(
    column: $table.toAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get regradedCount => $composableBuilder(
    column: $table.regradedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedScoreCount => $composableBuilder(
    column: $table.changedScoreCount,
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

class $$AnswerChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnswerChangesTable> {
  $$AnswerChangesTableAnnotationComposer({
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

  GeneratedColumn<int> get fromAnswer => $composableBuilder(
    column: $table.fromAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<int> get toAnswer =>
      $composableBuilder(column: $table.toAnswer, builder: (column) => column);

  GeneratedColumn<DateTime> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);

  GeneratedColumn<int> get regradedCount => $composableBuilder(
    column: $table.regradedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get changedScoreCount => $composableBuilder(
    column: $table.changedScoreCount,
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

class $$AnswerChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnswerChangesTable,
          AnswerChange,
          $$AnswerChangesTableFilterComposer,
          $$AnswerChangesTableOrderingComposer,
          $$AnswerChangesTableAnnotationComposer,
          $$AnswerChangesTableCreateCompanionBuilder,
          $$AnswerChangesTableUpdateCompanionBuilder,
          (AnswerChange, $$AnswerChangesTableReferences),
          AnswerChange,
          PrefetchHooks Function({bool examSetId, bool questionId})
        > {
  $$AnswerChangesTableTableManager(_$AppDatabase db, $AnswerChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnswerChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnswerChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnswerChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> examSetId = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> fromAnswer = const Value.absent(),
                Value<int> toAnswer = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
                Value<int> regradedCount = const Value.absent(),
                Value<int> changedScoreCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnswerChangesCompanion(
                id: id,
                examSetId: examSetId,
                questionId: questionId,
                position: position,
                fromAnswer: fromAnswer,
                toAnswer: toAnswer,
                changedAt: changedAt,
                regradedCount: regradedCount,
                changedScoreCount: changedScoreCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String examSetId,
                required String questionId,
                required int position,
                required int fromAnswer,
                required int toAnswer,
                required DateTime changedAt,
                required int regradedCount,
                required int changedScoreCount,
                Value<int> rowid = const Value.absent(),
              }) => AnswerChangesCompanion.insert(
                id: id,
                examSetId: examSetId,
                questionId: questionId,
                position: position,
                fromAnswer: fromAnswer,
                toAnswer: toAnswer,
                changedAt: changedAt,
                regradedCount: regradedCount,
                changedScoreCount: changedScoreCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnswerChangesTable, AnswerChange>(table),
                  $$AnswerChangesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({examSetId = false, questionId = false}) {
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
                    if (examSetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examSetId,
                        referencedTable: $$AnswerChangesTableReferences
                            ._examSetIdTable(db),
                        referencedColumn: $$AnswerChangesTableReferences
                            ._examSetIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (questionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questionId,
                        referencedTable: $$AnswerChangesTableReferences
                            ._questionIdTable(db),
                        referencedColumn: $$AnswerChangesTableReferences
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

typedef $$AnswerChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnswerChangesTable,
      AnswerChange,
      $$AnswerChangesTableFilterComposer,
      $$AnswerChangesTableOrderingComposer,
      $$AnswerChangesTableAnnotationComposer,
      $$AnswerChangesTableCreateCompanionBuilder,
      $$AnswerChangesTableUpdateCompanionBuilder,
      (AnswerChange, $$AnswerChangesTableReferences),
      AnswerChange,
      PrefetchHooks Function({bool examSetId, bool questionId})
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
  $$PendingSheetsTableTableManager get pendingSheets =>
      $$PendingSheetsTableTableManager(_db, _db.pendingSheets);
  $$BankQuestionsTableTableManager get bankQuestions =>
      $$BankQuestionsTableTableManager(_db, _db.bankQuestions);
  $$BankOptionsTableTableManager get bankOptions =>
      $$BankOptionsTableTableManager(_db, _db.bankOptions);
  $$BankDraftsTableTableManager get bankDrafts =>
      $$BankDraftsTableTableManager(_db, _db.bankDrafts);
  $$TagGroupsTableTableManager get tagGroups =>
      $$TagGroupsTableTableManager(_db, _db.tagGroups);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$BankQuestionTagsTableTableManager get bankQuestionTags =>
      $$BankQuestionTagsTableTableManager(_db, _db.bankQuestionTags);
  $$ExamSetTagsTableTableManager get examSetTags =>
      $$ExamSetTagsTableTableManager(_db, _db.examSetTags);
  $$PrintHeadersTableTableManager get printHeaders =>
      $$PrintHeadersTableTableManager(_db, _db.printHeaders);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$SchoolClassesTableTableManager get schoolClasses =>
      $$SchoolClassesTableTableManager(_db, _db.schoolClasses);
  $$PupilsTableTableManager get pupils =>
      $$PupilsTableTableManager(_db, _db.pupils);
  $$ExamClassesTableTableManager get examClasses =>
      $$ExamClassesTableTableManager(_db, _db.examClasses);
  $$AnswerChangesTableTableManager get answerChanges =>
      $$AnswerChangesTableTableManager(_db, _db.answerChanges);
}
