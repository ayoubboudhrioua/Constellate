// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ConceptsTable extends Concepts
    with TableInfo<$ConceptsTable, ConceptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConceptsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _definitionMeta = const VerificationMeta(
    'definition',
  );
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
    'definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    normalizedName,
    definition,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'concepts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConceptRow> instance, {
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
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('definition')) {
      context.handle(
        _definitionMeta,
        definition.isAcceptableOrUnknown(data['definition']!, _definitionMeta),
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
  ConceptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConceptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      definition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ConceptsTable createAlias(String alias) {
    return $ConceptsTable(attachedDatabase, alias);
  }
}

class ConceptRow extends DataClass implements Insertable<ConceptRow> {
  final String id;

  /// As typed, e.g. « OSPF ».
  final String name;

  /// Trimmed + lowercase name. UNIQUE: the database itself refuses a duplicate concept.
  final String normalizedName;
  final String definition;
  final DateTime createdAt;
  const ConceptRow({
    required this.id,
    required this.name,
    required this.normalizedName,
    required this.definition,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    map['definition'] = Variable<String>(definition);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ConceptsCompanion toCompanion(bool nullToAbsent) {
    return ConceptsCompanion(
      id: Value(id),
      name: Value(name),
      normalizedName: Value(normalizedName),
      definition: Value(definition),
      createdAt: Value(createdAt),
    );
  }

  factory ConceptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConceptRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      definition: serializer.fromJson<String>(json['definition']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'definition': serializer.toJson<String>(definition),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ConceptRow copyWith({
    String? id,
    String? name,
    String? normalizedName,
    String? definition,
    DateTime? createdAt,
  }) => ConceptRow(
    id: id ?? this.id,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    definition: definition ?? this.definition,
    createdAt: createdAt ?? this.createdAt,
  );
  ConceptRow copyWithCompanion(ConceptsCompanion data) {
    return ConceptRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      definition: data.definition.present
          ? data.definition.value
          : this.definition,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConceptRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('definition: $definition, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, normalizedName, definition, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConceptRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.definition == this.definition &&
          other.createdAt == this.createdAt);
}

class ConceptsCompanion extends UpdateCompanion<ConceptRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<String> definition;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ConceptsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.definition = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConceptsCompanion.insert({
    required String id,
    required String name,
    required String normalizedName,
    this.definition = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       normalizedName = Value(normalizedName),
       createdAt = Value(createdAt);
  static Insertable<ConceptRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<String>? definition,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (definition != null) 'definition': definition,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConceptsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<String>? definition,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ConceptsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      definition: definition ?? this.definition,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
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
    return (StringBuffer('ConceptsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('definition: $definition, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewItemsTable extends ReviewItems
    with TableInfo<$ReviewItemsTable, ReviewItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES concepts (id)',
    ),
  );
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
    'prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, conceptId, prompt, answer];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptIdMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(
        _promptMeta,
        prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta),
      );
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
      prompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
    );
  }

  @override
  $ReviewItemsTable createAlias(String alias) {
    return $ReviewItemsTable(attachedDatabase, alias);
  }
}

class ReviewItemRow extends DataClass implements Insertable<ReviewItemRow> {
  final String id;

  /// One review card per concept in the MVP.
  final String conceptId;

  /// Front of the card (the concept name).
  final String prompt;

  /// Back of the card (the definition).
  final String answer;
  const ReviewItemRow({
    required this.id,
    required this.conceptId,
    required this.prompt,
    required this.answer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['concept_id'] = Variable<String>(conceptId);
    map['prompt'] = Variable<String>(prompt);
    map['answer'] = Variable<String>(answer);
    return map;
  }

  ReviewItemsCompanion toCompanion(bool nullToAbsent) {
    return ReviewItemsCompanion(
      id: Value(id),
      conceptId: Value(conceptId),
      prompt: Value(prompt),
      answer: Value(answer),
    );
  }

  factory ReviewItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewItemRow(
      id: serializer.fromJson<String>(json['id']),
      conceptId: serializer.fromJson<String>(json['conceptId']),
      prompt: serializer.fromJson<String>(json['prompt']),
      answer: serializer.fromJson<String>(json['answer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conceptId': serializer.toJson<String>(conceptId),
      'prompt': serializer.toJson<String>(prompt),
      'answer': serializer.toJson<String>(answer),
    };
  }

  ReviewItemRow copyWith({
    String? id,
    String? conceptId,
    String? prompt,
    String? answer,
  }) => ReviewItemRow(
    id: id ?? this.id,
    conceptId: conceptId ?? this.conceptId,
    prompt: prompt ?? this.prompt,
    answer: answer ?? this.answer,
  );
  ReviewItemRow copyWithCompanion(ReviewItemsCompanion data) {
    return ReviewItemRow(
      id: data.id.present ? data.id.value : this.id,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      answer: data.answer.present ? data.answer.value : this.answer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewItemRow(')
          ..write('id: $id, ')
          ..write('conceptId: $conceptId, ')
          ..write('prompt: $prompt, ')
          ..write('answer: $answer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, conceptId, prompt, answer);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewItemRow &&
          other.id == this.id &&
          other.conceptId == this.conceptId &&
          other.prompt == this.prompt &&
          other.answer == this.answer);
}

class ReviewItemsCompanion extends UpdateCompanion<ReviewItemRow> {
  final Value<String> id;
  final Value<String> conceptId;
  final Value<String> prompt;
  final Value<String> answer;
  final Value<int> rowid;
  const ReviewItemsCompanion({
    this.id = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.prompt = const Value.absent(),
    this.answer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewItemsCompanion.insert({
    required String id,
    required String conceptId,
    required String prompt,
    required String answer,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conceptId = Value(conceptId),
       prompt = Value(prompt),
       answer = Value(answer);
  static Insertable<ReviewItemRow> custom({
    Expression<String>? id,
    Expression<String>? conceptId,
    Expression<String>? prompt,
    Expression<String>? answer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conceptId != null) 'concept_id': conceptId,
      if (prompt != null) 'prompt': prompt,
      if (answer != null) 'answer': answer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? conceptId,
    Value<String>? prompt,
    Value<String>? answer,
    Value<int>? rowid,
  }) {
    return ReviewItemsCompanion(
      id: id ?? this.id,
      conceptId: conceptId ?? this.conceptId,
      prompt: prompt ?? this.prompt,
      answer: answer ?? this.answer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewItemsCompanion(')
          ..write('id: $id, ')
          ..write('conceptId: $conceptId, ')
          ..write('prompt: $prompt, ')
          ..write('answer: $answer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewEventsTable extends ReviewEvents
    with TableInfo<$ReviewEventsTable, ReviewEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewItemIdMeta = const VerificationMeta(
    'reviewItemId',
  );
  @override
  late final GeneratedColumn<String> reviewItemId = GeneratedColumn<String>(
    'review_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES review_items (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Grade, String> grade =
      GeneratedColumn<String>(
        'grade',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Grade>($ReviewEventsTable.$convertergrade);
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, reviewItemId, grade, reviewedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('review_item_id')) {
      context.handle(
        _reviewItemIdMeta,
        reviewItemId.isAcceptableOrUnknown(
          data['review_item_id']!,
          _reviewItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reviewItemIdMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      reviewItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_item_id'],
      )!,
      grade: $ReviewEventsTable.$convertergrade.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}grade'],
        )!,
      ),
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
    );
  }

  @override
  $ReviewEventsTable createAlias(String alias) {
    return $ReviewEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Grade, String, String> $convertergrade =
      const EnumNameConverter<Grade>(Grade.values);
}

class ReviewEventRow extends DataClass implements Insertable<ReviewEventRow> {
  final String id;
  final String reviewItemId;
  final Grade grade;
  final DateTime reviewedAt;
  const ReviewEventRow({
    required this.id,
    required this.reviewItemId,
    required this.grade,
    required this.reviewedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['review_item_id'] = Variable<String>(reviewItemId);
    {
      map['grade'] = Variable<String>(
        $ReviewEventsTable.$convertergrade.toSql(grade),
      );
    }
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    return map;
  }

  ReviewEventsCompanion toCompanion(bool nullToAbsent) {
    return ReviewEventsCompanion(
      id: Value(id),
      reviewItemId: Value(reviewItemId),
      grade: Value(grade),
      reviewedAt: Value(reviewedAt),
    );
  }

  factory ReviewEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewEventRow(
      id: serializer.fromJson<String>(json['id']),
      reviewItemId: serializer.fromJson<String>(json['reviewItemId']),
      grade: $ReviewEventsTable.$convertergrade.fromJson(
        serializer.fromJson<String>(json['grade']),
      ),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'reviewItemId': serializer.toJson<String>(reviewItemId),
      'grade': serializer.toJson<String>(
        $ReviewEventsTable.$convertergrade.toJson(grade),
      ),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
    };
  }

  ReviewEventRow copyWith({
    String? id,
    String? reviewItemId,
    Grade? grade,
    DateTime? reviewedAt,
  }) => ReviewEventRow(
    id: id ?? this.id,
    reviewItemId: reviewItemId ?? this.reviewItemId,
    grade: grade ?? this.grade,
    reviewedAt: reviewedAt ?? this.reviewedAt,
  );
  ReviewEventRow copyWithCompanion(ReviewEventsCompanion data) {
    return ReviewEventRow(
      id: data.id.present ? data.id.value : this.id,
      reviewItemId: data.reviewItemId.present
          ? data.reviewItemId.value
          : this.reviewItemId,
      grade: data.grade.present ? data.grade.value : this.grade,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewEventRow(')
          ..write('id: $id, ')
          ..write('reviewItemId: $reviewItemId, ')
          ..write('grade: $grade, ')
          ..write('reviewedAt: $reviewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, reviewItemId, grade, reviewedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewEventRow &&
          other.id == this.id &&
          other.reviewItemId == this.reviewItemId &&
          other.grade == this.grade &&
          other.reviewedAt == this.reviewedAt);
}

class ReviewEventsCompanion extends UpdateCompanion<ReviewEventRow> {
  final Value<String> id;
  final Value<String> reviewItemId;
  final Value<Grade> grade;
  final Value<DateTime> reviewedAt;
  final Value<int> rowid;
  const ReviewEventsCompanion({
    this.id = const Value.absent(),
    this.reviewItemId = const Value.absent(),
    this.grade = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewEventsCompanion.insert({
    required String id,
    required String reviewItemId,
    required Grade grade,
    required DateTime reviewedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reviewItemId = Value(reviewItemId),
       grade = Value(grade),
       reviewedAt = Value(reviewedAt);
  static Insertable<ReviewEventRow> custom({
    Expression<String>? id,
    Expression<String>? reviewItemId,
    Expression<String>? grade,
    Expression<DateTime>? reviewedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reviewItemId != null) 'review_item_id': reviewItemId,
      if (grade != null) 'grade': grade,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? reviewItemId,
    Value<Grade>? grade,
    Value<DateTime>? reviewedAt,
    Value<int>? rowid,
  }) {
    return ReviewEventsCompanion(
      id: id ?? this.id,
      reviewItemId: reviewItemId ?? this.reviewItemId,
      grade: grade ?? this.grade,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (reviewItemId.present) {
      map['review_item_id'] = Variable<String>(reviewItemId.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(
        $ReviewEventsTable.$convertergrade.toSql(grade.value),
      );
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewEventsCompanion(')
          ..write('id: $id, ')
          ..write('reviewItemId: $reviewItemId, ')
          ..write('grade: $grade, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CoursesTable extends Courses with TableInfo<$CoursesTable, CourseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoursesTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _examDateMeta = const VerificationMeta(
    'examDate',
  );
  @override
  late final GeneratedColumn<DateTime> examDate = GeneratedColumn<DateTime>(
    'exam_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    colorIndex,
    createdAt,
    archived,
    examDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'courses';
  @override
  VerificationContext validateIntegrity(
    Insertable<CourseRow> instance, {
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
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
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
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('exam_date')) {
      context.handle(
        _examDateMeta,
        examDate.isAcceptableOrUnknown(data['exam_date']!, _examDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CourseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      examDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}exam_date'],
      ),
    );
  }

  @override
  $CoursesTable createAlias(String alias) {
    return $CoursesTable(attachedDatabase, alias);
  }
}

class CourseRow extends DataClass implements Insertable<CourseRow> {
  final String id;
  final String name;
  final int colorIndex;
  final DateTime createdAt;
  final bool archived;

  /// « Mode examen » (schema 3): the exam's day, at local midnight; null = no exam.
  final DateTime? examDate;
  const CourseRow({
    required this.id,
    required this.name,
    required this.colorIndex,
    required this.createdAt,
    required this.archived,
    this.examDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color_index'] = Variable<int>(colorIndex);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['archived'] = Variable<bool>(archived);
    if (!nullToAbsent || examDate != null) {
      map['exam_date'] = Variable<DateTime>(examDate);
    }
    return map;
  }

  CoursesCompanion toCompanion(bool nullToAbsent) {
    return CoursesCompanion(
      id: Value(id),
      name: Value(name),
      colorIndex: Value(colorIndex),
      createdAt: Value(createdAt),
      archived: Value(archived),
      examDate: examDate == null && nullToAbsent
          ? const Value.absent()
          : Value(examDate),
    );
  }

  factory CourseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourseRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      archived: serializer.fromJson<bool>(json['archived']),
      examDate: serializer.fromJson<DateTime?>(json['examDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'archived': serializer.toJson<bool>(archived),
      'examDate': serializer.toJson<DateTime?>(examDate),
    };
  }

  CourseRow copyWith({
    String? id,
    String? name,
    int? colorIndex,
    DateTime? createdAt,
    bool? archived,
    Value<DateTime?> examDate = const Value.absent(),
  }) => CourseRow(
    id: id ?? this.id,
    name: name ?? this.name,
    colorIndex: colorIndex ?? this.colorIndex,
    createdAt: createdAt ?? this.createdAt,
    archived: archived ?? this.archived,
    examDate: examDate.present ? examDate.value : this.examDate,
  );
  CourseRow copyWithCompanion(CoursesCompanion data) {
    return CourseRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archived: data.archived.present ? data.archived.value : this.archived,
      examDate: data.examDate.present ? data.examDate.value : this.examDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourseRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived, ')
          ..write('examDate: $examDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, colorIndex, createdAt, archived, examDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourseRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorIndex == this.colorIndex &&
          other.createdAt == this.createdAt &&
          other.archived == this.archived &&
          other.examDate == this.examDate);
}

class CoursesCompanion extends UpdateCompanion<CourseRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> colorIndex;
  final Value<DateTime> createdAt;
  final Value<bool> archived;
  final Value<DateTime?> examDate;
  final Value<int> rowid;
  const CoursesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archived = const Value.absent(),
    this.examDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CoursesCompanion.insert({
    required String id,
    required String name,
    this.colorIndex = const Value.absent(),
    required DateTime createdAt,
    this.archived = const Value.absent(),
    this.examDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<CourseRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? colorIndex,
    Expression<DateTime>? createdAt,
    Expression<bool>? archived,
    Expression<DateTime>? examDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorIndex != null) 'color_index': colorIndex,
      if (createdAt != null) 'created_at': createdAt,
      if (archived != null) 'archived': archived,
      if (examDate != null) 'exam_date': examDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CoursesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? colorIndex,
    Value<DateTime>? createdAt,
    Value<bool>? archived,
    Value<DateTime?>? examDate,
    Value<int>? rowid,
  }) {
    return CoursesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorIndex: colorIndex ?? this.colorIndex,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
      examDate: examDate ?? this.examDate,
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
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (examDate.present) {
      map['exam_date'] = Variable<DateTime>(examDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoursesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived, ')
          ..write('examDate: $examDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CourseConceptsTable extends CourseConcepts
    with TableInfo<$CourseConceptsTable, CourseConceptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CourseConceptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES courses (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES concepts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _importanceMeta = const VerificationMeta(
    'importance',
  );
  @override
  late final GeneratedColumn<double> importance = GeneratedColumn<double>(
    'importance',
    aliasedName,
    false,
    check: () => ComparableExpr(importance).isBetweenValues(0.0, 1.0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.5),
  );
  @override
  List<GeneratedColumn> get $columns => [courseId, conceptId, importance];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'course_concepts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CourseConceptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptIdMeta);
    }
    if (data.containsKey('importance')) {
      context.handle(
        _importanceMeta,
        importance.isAcceptableOrUnknown(data['importance']!, _importanceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {courseId, conceptId};
  @override
  CourseConceptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourseConceptRow(
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
      importance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}importance'],
      )!,
    );
  }

  @override
  $CourseConceptsTable createAlias(String alias) {
    return $CourseConceptsTable(attachedDatabase, alias);
  }
}

class CourseConceptRow extends DataClass
    implements Insertable<CourseConceptRow> {
  final String courseId;
  final String conceptId;

  /// How central the concept is to this course, 0–1 (factor I of the priority).
  final double importance;
  const CourseConceptRow({
    required this.courseId,
    required this.conceptId,
    required this.importance,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['course_id'] = Variable<String>(courseId);
    map['concept_id'] = Variable<String>(conceptId);
    map['importance'] = Variable<double>(importance);
    return map;
  }

  CourseConceptsCompanion toCompanion(bool nullToAbsent) {
    return CourseConceptsCompanion(
      courseId: Value(courseId),
      conceptId: Value(conceptId),
      importance: Value(importance),
    );
  }

  factory CourseConceptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourseConceptRow(
      courseId: serializer.fromJson<String>(json['courseId']),
      conceptId: serializer.fromJson<String>(json['conceptId']),
      importance: serializer.fromJson<double>(json['importance']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'courseId': serializer.toJson<String>(courseId),
      'conceptId': serializer.toJson<String>(conceptId),
      'importance': serializer.toJson<double>(importance),
    };
  }

  CourseConceptRow copyWith({
    String? courseId,
    String? conceptId,
    double? importance,
  }) => CourseConceptRow(
    courseId: courseId ?? this.courseId,
    conceptId: conceptId ?? this.conceptId,
    importance: importance ?? this.importance,
  );
  CourseConceptRow copyWithCompanion(CourseConceptsCompanion data) {
    return CourseConceptRow(
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      importance: data.importance.present
          ? data.importance.value
          : this.importance,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourseConceptRow(')
          ..write('courseId: $courseId, ')
          ..write('conceptId: $conceptId, ')
          ..write('importance: $importance')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(courseId, conceptId, importance);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourseConceptRow &&
          other.courseId == this.courseId &&
          other.conceptId == this.conceptId &&
          other.importance == this.importance);
}

class CourseConceptsCompanion extends UpdateCompanion<CourseConceptRow> {
  final Value<String> courseId;
  final Value<String> conceptId;
  final Value<double> importance;
  final Value<int> rowid;
  const CourseConceptsCompanion({
    this.courseId = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.importance = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CourseConceptsCompanion.insert({
    required String courseId,
    required String conceptId,
    this.importance = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : courseId = Value(courseId),
       conceptId = Value(conceptId);
  static Insertable<CourseConceptRow> custom({
    Expression<String>? courseId,
    Expression<String>? conceptId,
    Expression<double>? importance,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (courseId != null) 'course_id': courseId,
      if (conceptId != null) 'concept_id': conceptId,
      if (importance != null) 'importance': importance,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CourseConceptsCompanion copyWith({
    Value<String>? courseId,
    Value<String>? conceptId,
    Value<double>? importance,
    Value<int>? rowid,
  }) {
    return CourseConceptsCompanion(
      courseId: courseId ?? this.courseId,
      conceptId: conceptId ?? this.conceptId,
      importance: importance ?? this.importance,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (importance.present) {
      map['importance'] = Variable<double>(importance.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CourseConceptsCompanion(')
          ..write('courseId: $courseId, ')
          ..write('conceptId: $conceptId, ')
          ..write('importance: $importance, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SourcesTable extends Sources with TableInfo<$SourcesTable, SourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourcesTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<SourceType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SourceType>($SourcesTable.$convertertype);
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    localPath,
    rawText,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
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
  SourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: $SourcesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SourcesTable createAlias(String alias) {
    return $SourcesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SourceType, String, String> $convertertype =
      const EnumNameConverter<SourceType>(SourceType.values);
}

class SourceRow extends DataClass implements Insertable<SourceRow> {
  final String id;
  final SourceType type;
  final String? localPath;
  final String? rawText;
  final DateTime createdAt;
  const SourceRow({
    required this.id,
    required this.type,
    this.localPath,
    this.rawText,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['type'] = Variable<String>($SourcesTable.$convertertype.toSql(type));
    }
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    if (!nullToAbsent || rawText != null) {
      map['raw_text'] = Variable<String>(rawText);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SourcesCompanion toCompanion(bool nullToAbsent) {
    return SourcesCompanion(
      id: Value(id),
      type: Value(type),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      rawText: rawText == null && nullToAbsent
          ? const Value.absent()
          : Value(rawText),
      createdAt: Value(createdAt),
    );
  }

  factory SourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceRow(
      id: serializer.fromJson<String>(json['id']),
      type: $SourcesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      localPath: serializer.fromJson<String?>(json['localPath']),
      rawText: serializer.fromJson<String?>(json['rawText']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(
        $SourcesTable.$convertertype.toJson(type),
      ),
      'localPath': serializer.toJson<String?>(localPath),
      'rawText': serializer.toJson<String?>(rawText),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SourceRow copyWith({
    String? id,
    SourceType? type,
    Value<String?> localPath = const Value.absent(),
    Value<String?> rawText = const Value.absent(),
    DateTime? createdAt,
  }) => SourceRow(
    id: id ?? this.id,
    type: type ?? this.type,
    localPath: localPath.present ? localPath.value : this.localPath,
    rawText: rawText.present ? rawText.value : this.rawText,
    createdAt: createdAt ?? this.createdAt,
  );
  SourceRow copyWithCompanion(SourcesCompanion data) {
    return SourceRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('localPath: $localPath, ')
          ..write('rawText: $rawText, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, localPath, rawText, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.localPath == this.localPath &&
          other.rawText == this.rawText &&
          other.createdAt == this.createdAt);
}

class SourcesCompanion extends UpdateCompanion<SourceRow> {
  final Value<String> id;
  final Value<SourceType> type;
  final Value<String?> localPath;
  final Value<String?> rawText;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SourcesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.localPath = const Value.absent(),
    this.rawText = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourcesCompanion.insert({
    required String id,
    required SourceType type,
    this.localPath = const Value.absent(),
    this.rawText = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       createdAt = Value(createdAt);
  static Insertable<SourceRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? localPath,
    Expression<String>? rawText,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (localPath != null) 'local_path': localPath,
      if (rawText != null) 'raw_text': rawText,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourcesCompanion copyWith({
    Value<String>? id,
    Value<SourceType>? type,
    Value<String?>? localPath,
    Value<String?>? rawText,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SourcesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      localPath: localPath ?? this.localPath,
      rawText: rawText ?? this.rawText,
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
    if (type.present) {
      map['type'] = Variable<String>(
        $SourcesTable.$convertertype.toSql(type.value),
      );
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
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
    return (StringBuffer('SourcesCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('localPath: $localPath, ')
          ..write('rawText: $rawText, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EvidenceLinksTable extends EvidenceLinks
    with TableInfo<$EvidenceLinksTable, EvidenceLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EvidenceLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES concepts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id)',
    ),
  );
  static const VerificationMeta _excerptMeta = const VerificationMeta(
    'excerpt',
  );
  @override
  late final GeneratedColumn<String> excerpt = GeneratedColumn<String>(
    'excerpt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, conceptId, sourceId, excerpt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'evidence_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<EvidenceLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('excerpt')) {
      context.handle(
        _excerptMeta,
        excerpt.isAcceptableOrUnknown(data['excerpt']!, _excerptMeta),
      );
    } else if (isInserting) {
      context.missing(_excerptMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EvidenceLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EvidenceLinkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      excerpt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}excerpt'],
      )!,
    );
  }

  @override
  $EvidenceLinksTable createAlias(String alias) {
    return $EvidenceLinksTable(attachedDatabase, alias);
  }
}

class EvidenceLinkRow extends DataClass implements Insertable<EvidenceLinkRow> {
  final String id;
  final String conceptId;
  final String sourceId;
  final String excerpt;
  const EvidenceLinkRow({
    required this.id,
    required this.conceptId,
    required this.sourceId,
    required this.excerpt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['concept_id'] = Variable<String>(conceptId);
    map['source_id'] = Variable<String>(sourceId);
    map['excerpt'] = Variable<String>(excerpt);
    return map;
  }

  EvidenceLinksCompanion toCompanion(bool nullToAbsent) {
    return EvidenceLinksCompanion(
      id: Value(id),
      conceptId: Value(conceptId),
      sourceId: Value(sourceId),
      excerpt: Value(excerpt),
    );
  }

  factory EvidenceLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EvidenceLinkRow(
      id: serializer.fromJson<String>(json['id']),
      conceptId: serializer.fromJson<String>(json['conceptId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      excerpt: serializer.fromJson<String>(json['excerpt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conceptId': serializer.toJson<String>(conceptId),
      'sourceId': serializer.toJson<String>(sourceId),
      'excerpt': serializer.toJson<String>(excerpt),
    };
  }

  EvidenceLinkRow copyWith({
    String? id,
    String? conceptId,
    String? sourceId,
    String? excerpt,
  }) => EvidenceLinkRow(
    id: id ?? this.id,
    conceptId: conceptId ?? this.conceptId,
    sourceId: sourceId ?? this.sourceId,
    excerpt: excerpt ?? this.excerpt,
  );
  EvidenceLinkRow copyWithCompanion(EvidenceLinksCompanion data) {
    return EvidenceLinkRow(
      id: data.id.present ? data.id.value : this.id,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      excerpt: data.excerpt.present ? data.excerpt.value : this.excerpt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceLinkRow(')
          ..write('id: $id, ')
          ..write('conceptId: $conceptId, ')
          ..write('sourceId: $sourceId, ')
          ..write('excerpt: $excerpt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, conceptId, sourceId, excerpt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EvidenceLinkRow &&
          other.id == this.id &&
          other.conceptId == this.conceptId &&
          other.sourceId == this.sourceId &&
          other.excerpt == this.excerpt);
}

class EvidenceLinksCompanion extends UpdateCompanion<EvidenceLinkRow> {
  final Value<String> id;
  final Value<String> conceptId;
  final Value<String> sourceId;
  final Value<String> excerpt;
  final Value<int> rowid;
  const EvidenceLinksCompanion({
    this.id = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.excerpt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EvidenceLinksCompanion.insert({
    required String id,
    required String conceptId,
    required String sourceId,
    required String excerpt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conceptId = Value(conceptId),
       sourceId = Value(sourceId),
       excerpt = Value(excerpt);
  static Insertable<EvidenceLinkRow> custom({
    Expression<String>? id,
    Expression<String>? conceptId,
    Expression<String>? sourceId,
    Expression<String>? excerpt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conceptId != null) 'concept_id': conceptId,
      if (sourceId != null) 'source_id': sourceId,
      if (excerpt != null) 'excerpt': excerpt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EvidenceLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? conceptId,
    Value<String>? sourceId,
    Value<String>? excerpt,
    Value<int>? rowid,
  }) {
    return EvidenceLinksCompanion(
      id: id ?? this.id,
      conceptId: conceptId ?? this.conceptId,
      sourceId: sourceId ?? this.sourceId,
      excerpt: excerpt ?? this.excerpt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (excerpt.present) {
      map['excerpt'] = Variable<String>(excerpt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceLinksCompanion(')
          ..write('id: $id, ')
          ..write('conceptId: $conceptId, ')
          ..write('sourceId: $sourceId, ')
          ..write('excerpt: $excerpt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConceptEdgesTable extends ConceptEdges
    with TableInfo<$ConceptEdgesTable, ConceptEdgeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConceptEdgesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromConceptIdMeta = const VerificationMeta(
    'fromConceptId',
  );
  @override
  late final GeneratedColumn<String> fromConceptId = GeneratedColumn<String>(
    'from_concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES concepts (id)',
    ),
  );
  static const VerificationMeta _toConceptIdMeta = const VerificationMeta(
    'toConceptId',
  );
  @override
  late final GeneratedColumn<String> toConceptId = GeneratedColumn<String>(
    'to_concept_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES concepts (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EdgeType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EdgeType>($ConceptEdgesTable.$convertertype);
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
    fromConceptId,
    toConceptId,
    type,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'concept_edges';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConceptEdgeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('from_concept_id')) {
      context.handle(
        _fromConceptIdMeta,
        fromConceptId.isAcceptableOrUnknown(
          data['from_concept_id']!,
          _fromConceptIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromConceptIdMeta);
    }
    if (data.containsKey('to_concept_id')) {
      context.handle(
        _toConceptIdMeta,
        toConceptId.isAcceptableOrUnknown(
          data['to_concept_id']!,
          _toConceptIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toConceptIdMeta);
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {fromConceptId, toConceptId, type},
  ];
  @override
  ConceptEdgeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConceptEdgeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fromConceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_concept_id'],
      )!,
      toConceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_concept_id'],
      )!,
      type: $ConceptEdgesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ConceptEdgesTable createAlias(String alias) {
    return $ConceptEdgesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EdgeType, String, String> $convertertype =
      const EnumNameConverter<EdgeType>(EdgeType.values);
}

class ConceptEdgeRow extends DataClass implements Insertable<ConceptEdgeRow> {
  final String id;
  final String fromConceptId;
  final String toConceptId;
  final EdgeType type;
  final DateTime createdAt;
  const ConceptEdgeRow({
    required this.id,
    required this.fromConceptId,
    required this.toConceptId,
    required this.type,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['from_concept_id'] = Variable<String>(fromConceptId);
    map['to_concept_id'] = Variable<String>(toConceptId);
    {
      map['type'] = Variable<String>(
        $ConceptEdgesTable.$convertertype.toSql(type),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ConceptEdgesCompanion toCompanion(bool nullToAbsent) {
    return ConceptEdgesCompanion(
      id: Value(id),
      fromConceptId: Value(fromConceptId),
      toConceptId: Value(toConceptId),
      type: Value(type),
      createdAt: Value(createdAt),
    );
  }

  factory ConceptEdgeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConceptEdgeRow(
      id: serializer.fromJson<String>(json['id']),
      fromConceptId: serializer.fromJson<String>(json['fromConceptId']),
      toConceptId: serializer.fromJson<String>(json['toConceptId']),
      type: $ConceptEdgesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fromConceptId': serializer.toJson<String>(fromConceptId),
      'toConceptId': serializer.toJson<String>(toConceptId),
      'type': serializer.toJson<String>(
        $ConceptEdgesTable.$convertertype.toJson(type),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ConceptEdgeRow copyWith({
    String? id,
    String? fromConceptId,
    String? toConceptId,
    EdgeType? type,
    DateTime? createdAt,
  }) => ConceptEdgeRow(
    id: id ?? this.id,
    fromConceptId: fromConceptId ?? this.fromConceptId,
    toConceptId: toConceptId ?? this.toConceptId,
    type: type ?? this.type,
    createdAt: createdAt ?? this.createdAt,
  );
  ConceptEdgeRow copyWithCompanion(ConceptEdgesCompanion data) {
    return ConceptEdgeRow(
      id: data.id.present ? data.id.value : this.id,
      fromConceptId: data.fromConceptId.present
          ? data.fromConceptId.value
          : this.fromConceptId,
      toConceptId: data.toConceptId.present
          ? data.toConceptId.value
          : this.toConceptId,
      type: data.type.present ? data.type.value : this.type,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConceptEdgeRow(')
          ..write('id: $id, ')
          ..write('fromConceptId: $fromConceptId, ')
          ..write('toConceptId: $toConceptId, ')
          ..write('type: $type, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, fromConceptId, toConceptId, type, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConceptEdgeRow &&
          other.id == this.id &&
          other.fromConceptId == this.fromConceptId &&
          other.toConceptId == this.toConceptId &&
          other.type == this.type &&
          other.createdAt == this.createdAt);
}

class ConceptEdgesCompanion extends UpdateCompanion<ConceptEdgeRow> {
  final Value<String> id;
  final Value<String> fromConceptId;
  final Value<String> toConceptId;
  final Value<EdgeType> type;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ConceptEdgesCompanion({
    this.id = const Value.absent(),
    this.fromConceptId = const Value.absent(),
    this.toConceptId = const Value.absent(),
    this.type = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConceptEdgesCompanion.insert({
    required String id,
    required String fromConceptId,
    required String toConceptId,
    required EdgeType type,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fromConceptId = Value(fromConceptId),
       toConceptId = Value(toConceptId),
       type = Value(type),
       createdAt = Value(createdAt);
  static Insertable<ConceptEdgeRow> custom({
    Expression<String>? id,
    Expression<String>? fromConceptId,
    Expression<String>? toConceptId,
    Expression<String>? type,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromConceptId != null) 'from_concept_id': fromConceptId,
      if (toConceptId != null) 'to_concept_id': toConceptId,
      if (type != null) 'type': type,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConceptEdgesCompanion copyWith({
    Value<String>? id,
    Value<String>? fromConceptId,
    Value<String>? toConceptId,
    Value<EdgeType>? type,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ConceptEdgesCompanion(
      id: id ?? this.id,
      fromConceptId: fromConceptId ?? this.fromConceptId,
      toConceptId: toConceptId ?? this.toConceptId,
      type: type ?? this.type,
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
    if (fromConceptId.present) {
      map['from_concept_id'] = Variable<String>(fromConceptId.value);
    }
    if (toConceptId.present) {
      map['to_concept_id'] = Variable<String>(toConceptId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $ConceptEdgesTable.$convertertype.toSql(type.value),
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
    return (StringBuffer('ConceptEdgesCompanion(')
          ..write('id: $id, ')
          ..write('fromConceptId: $fromConceptId, ')
          ..write('toConceptId: $toConceptId, ')
          ..write('type: $type, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleStatesTable extends ScheduleStates
    with TableInfo<$ScheduleStatesTable, ScheduleStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _reviewItemIdMeta = const VerificationMeta(
    'reviewItemId',
  );
  @override
  late final GeneratedColumn<String> reviewItemId = GeneratedColumn<String>(
    'review_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES review_items (id)',
    ),
  );
  static const VerificationMeta _boxMeta = const VerificationMeta('box');
  @override
  late final GeneratedColumn<int> box = GeneratedColumn<int>(
    'box',
    aliasedName,
    false,
    check: () => ComparableExpr(box).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _algoVersionMeta = const VerificationMeta(
    'algoVersion',
  );
  @override
  late final GeneratedColumn<String> algoVersion = GeneratedColumn<String>(
    'algo_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flaggedMeta = const VerificationMeta(
    'flagged',
  );
  @override
  late final GeneratedColumn<bool> flagged = GeneratedColumn<bool>(
    'flagged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("flagged" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    reviewItemId,
    box,
    dueAt,
    lastReviewedAt,
    lapses,
    algoVersion,
    flagged,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('review_item_id')) {
      context.handle(
        _reviewItemIdMeta,
        reviewItemId.isAcceptableOrUnknown(
          data['review_item_id']!,
          _reviewItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reviewItemIdMeta);
    }
    if (data.containsKey('box')) {
      context.handle(
        _boxMeta,
        box.isAcceptableOrUnknown(data['box']!, _boxMeta),
      );
    } else if (isInserting) {
      context.missing(_boxMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('algo_version')) {
      context.handle(
        _algoVersionMeta,
        algoVersion.isAcceptableOrUnknown(
          data['algo_version']!,
          _algoVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_algoVersionMeta);
    }
    if (data.containsKey('flagged')) {
      context.handle(
        _flaggedMeta,
        flagged.isAcceptableOrUnknown(data['flagged']!, _flaggedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {reviewItemId};
  @override
  ScheduleStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleStateRow(
      reviewItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_item_id'],
      )!,
      box: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}box'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      algoVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}algo_version'],
      )!,
      flagged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}flagged'],
      )!,
    );
  }

  @override
  $ScheduleStatesTable createAlias(String alias) {
    return $ScheduleStatesTable(attachedDatabase, alias);
  }
}

class ScheduleStateRow extends DataClass
    implements Insertable<ScheduleStateRow> {
  final String reviewItemId;
  final int box;
  final DateTime dueAt;
  final DateTime? lastReviewedAt;
  final int lapses;
  final String algoVersion;

  /// « Revoir en priorité » (factor D of the priority). Cleared by the next review.
  final bool flagged;
  const ScheduleStateRow({
    required this.reviewItemId,
    required this.box,
    required this.dueAt,
    this.lastReviewedAt,
    required this.lapses,
    required this.algoVersion,
    required this.flagged,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['review_item_id'] = Variable<String>(reviewItemId);
    map['box'] = Variable<int>(box);
    map['due_at'] = Variable<DateTime>(dueAt);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    map['lapses'] = Variable<int>(lapses);
    map['algo_version'] = Variable<String>(algoVersion);
    map['flagged'] = Variable<bool>(flagged);
    return map;
  }

  ScheduleStatesCompanion toCompanion(bool nullToAbsent) {
    return ScheduleStatesCompanion(
      reviewItemId: Value(reviewItemId),
      box: Value(box),
      dueAt: Value(dueAt),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      lapses: Value(lapses),
      algoVersion: Value(algoVersion),
      flagged: Value(flagged),
    );
  }

  factory ScheduleStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleStateRow(
      reviewItemId: serializer.fromJson<String>(json['reviewItemId']),
      box: serializer.fromJson<int>(json['box']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      lapses: serializer.fromJson<int>(json['lapses']),
      algoVersion: serializer.fromJson<String>(json['algoVersion']),
      flagged: serializer.fromJson<bool>(json['flagged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'reviewItemId': serializer.toJson<String>(reviewItemId),
      'box': serializer.toJson<int>(box),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'lapses': serializer.toJson<int>(lapses),
      'algoVersion': serializer.toJson<String>(algoVersion),
      'flagged': serializer.toJson<bool>(flagged),
    };
  }

  ScheduleStateRow copyWith({
    String? reviewItemId,
    int? box,
    DateTime? dueAt,
    Value<DateTime?> lastReviewedAt = const Value.absent(),
    int? lapses,
    String? algoVersion,
    bool? flagged,
  }) => ScheduleStateRow(
    reviewItemId: reviewItemId ?? this.reviewItemId,
    box: box ?? this.box,
    dueAt: dueAt ?? this.dueAt,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    lapses: lapses ?? this.lapses,
    algoVersion: algoVersion ?? this.algoVersion,
    flagged: flagged ?? this.flagged,
  );
  ScheduleStateRow copyWithCompanion(ScheduleStatesCompanion data) {
    return ScheduleStateRow(
      reviewItemId: data.reviewItemId.present
          ? data.reviewItemId.value
          : this.reviewItemId,
      box: data.box.present ? data.box.value : this.box,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      algoVersion: data.algoVersion.present
          ? data.algoVersion.value
          : this.algoVersion,
      flagged: data.flagged.present ? data.flagged.value : this.flagged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleStateRow(')
          ..write('reviewItemId: $reviewItemId, ')
          ..write('box: $box, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('lapses: $lapses, ')
          ..write('algoVersion: $algoVersion, ')
          ..write('flagged: $flagged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    reviewItemId,
    box,
    dueAt,
    lastReviewedAt,
    lapses,
    algoVersion,
    flagged,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleStateRow &&
          other.reviewItemId == this.reviewItemId &&
          other.box == this.box &&
          other.dueAt == this.dueAt &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.lapses == this.lapses &&
          other.algoVersion == this.algoVersion &&
          other.flagged == this.flagged);
}

class ScheduleStatesCompanion extends UpdateCompanion<ScheduleStateRow> {
  final Value<String> reviewItemId;
  final Value<int> box;
  final Value<DateTime> dueAt;
  final Value<DateTime?> lastReviewedAt;
  final Value<int> lapses;
  final Value<String> algoVersion;
  final Value<bool> flagged;
  final Value<int> rowid;
  const ScheduleStatesCompanion({
    this.reviewItemId = const Value.absent(),
    this.box = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.lapses = const Value.absent(),
    this.algoVersion = const Value.absent(),
    this.flagged = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScheduleStatesCompanion.insert({
    required String reviewItemId,
    required int box,
    required DateTime dueAt,
    this.lastReviewedAt = const Value.absent(),
    this.lapses = const Value.absent(),
    required String algoVersion,
    this.flagged = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : reviewItemId = Value(reviewItemId),
       box = Value(box),
       dueAt = Value(dueAt),
       algoVersion = Value(algoVersion);
  static Insertable<ScheduleStateRow> custom({
    Expression<String>? reviewItemId,
    Expression<int>? box,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? lastReviewedAt,
    Expression<int>? lapses,
    Expression<String>? algoVersion,
    Expression<bool>? flagged,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (reviewItemId != null) 'review_item_id': reviewItemId,
      if (box != null) 'box': box,
      if (dueAt != null) 'due_at': dueAt,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (lapses != null) 'lapses': lapses,
      if (algoVersion != null) 'algo_version': algoVersion,
      if (flagged != null) 'flagged': flagged,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScheduleStatesCompanion copyWith({
    Value<String>? reviewItemId,
    Value<int>? box,
    Value<DateTime>? dueAt,
    Value<DateTime?>? lastReviewedAt,
    Value<int>? lapses,
    Value<String>? algoVersion,
    Value<bool>? flagged,
    Value<int>? rowid,
  }) {
    return ScheduleStatesCompanion(
      reviewItemId: reviewItemId ?? this.reviewItemId,
      box: box ?? this.box,
      dueAt: dueAt ?? this.dueAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      lapses: lapses ?? this.lapses,
      algoVersion: algoVersion ?? this.algoVersion,
      flagged: flagged ?? this.flagged,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (reviewItemId.present) {
      map['review_item_id'] = Variable<String>(reviewItemId.value);
    }
    if (box.present) {
      map['box'] = Variable<int>(box.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (algoVersion.present) {
      map['algo_version'] = Variable<String>(algoVersion.value);
    }
    if (flagged.present) {
      map['flagged'] = Variable<bool>(flagged.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleStatesCompanion(')
          ..write('reviewItemId: $reviewItemId, ')
          ..write('box: $box, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('lapses: $lapses, ')
          ..write('algoVersion: $algoVersion, ')
          ..write('flagged: $flagged, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsEntriesTable extends AppSettingsEntries
    with TableInfo<$AppSettingsEntriesTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsEntriesTable createAlias(String alias) {
    return $AppSettingsEntriesTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsEntriesCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(AppSettingsEntriesCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsEntriesCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsEntriesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsEntriesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsEntriesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GalleryItemsTable extends GalleryItems
    with TableInfo<$GalleryItemsTable, GalleryItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GalleryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenAtMeta = const VerificationMeta('seenAt');
  @override
  late final GeneratedColumn<DateTime> seenAt = GeneratedColumn<DateTime>(
    'seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verdictMeta = const VerificationMeta(
    'verdict',
  );
  @override
  late final GeneratedColumn<String> verdict = GeneratedColumn<String>(
    'verdict',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isScreenshotMeta = const VerificationMeta(
    'isScreenshot',
  );
  @override
  late final GeneratedColumn<bool> isScreenshot = GeneratedColumn<bool>(
    'is_screenshot',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_screenshot" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES courses (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _pendingJsonMeta = const VerificationMeta(
    'pendingJson',
  );
  @override
  late final GeneratedColumn<String> pendingJson = GeneratedColumn<String>(
    'pending_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdConceptIdsMeta = const VerificationMeta(
    'createdConceptIds',
  );
  @override
  late final GeneratedColumn<String> createdConceptIds =
      GeneratedColumn<String>(
        'created_concept_ids',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _linkedConceptIdsMeta = const VerificationMeta(
    'linkedConceptIds',
  );
  @override
  late final GeneratedColumn<String> linkedConceptIds = GeneratedColumn<String>(
    'linked_concept_ids',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    assetId,
    seenAt,
    verdict,
    isScreenshot,
    reason,
    courseId,
    sourceId,
    pendingJson,
    createdConceptIds,
    linkedConceptIds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gallery_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<GalleryItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('seen_at')) {
      context.handle(
        _seenAtMeta,
        seenAt.isAcceptableOrUnknown(data['seen_at']!, _seenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_seenAtMeta);
    }
    if (data.containsKey('verdict')) {
      context.handle(
        _verdictMeta,
        verdict.isAcceptableOrUnknown(data['verdict']!, _verdictMeta),
      );
    } else if (isInserting) {
      context.missing(_verdictMeta);
    }
    if (data.containsKey('is_screenshot')) {
      context.handle(
        _isScreenshotMeta,
        isScreenshot.isAcceptableOrUnknown(
          data['is_screenshot']!,
          _isScreenshotMeta,
        ),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('pending_json')) {
      context.handle(
        _pendingJsonMeta,
        pendingJson.isAcceptableOrUnknown(
          data['pending_json']!,
          _pendingJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_concept_ids')) {
      context.handle(
        _createdConceptIdsMeta,
        createdConceptIds.isAcceptableOrUnknown(
          data['created_concept_ids']!,
          _createdConceptIdsMeta,
        ),
      );
    }
    if (data.containsKey('linked_concept_ids')) {
      context.handle(
        _linkedConceptIdsMeta,
        linkedConceptIds.isAcceptableOrUnknown(
          data['linked_concept_ids']!,
          _linkedConceptIdsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  GalleryItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GalleryItemRow(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      seenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}seen_at'],
      )!,
      verdict: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verdict'],
      )!,
      isScreenshot: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_screenshot'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      pendingJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pending_json'],
      ),
      createdConceptIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_concept_ids'],
      ),
      linkedConceptIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_concept_ids'],
      ),
    );
  }

  @override
  $GalleryItemsTable createAlias(String alias) {
    return $GalleryItemsTable(attachedDatabase, alias);
  }
}

class GalleryItemRow extends DataClass implements Insertable<GalleryItemRow> {
  /// The gallery's own id (MediaStore id on Android).
  final String assetId;
  final DateTime seenAt;
  final String verdict;
  final bool isScreenshot;
  final String reason;

  /// The course it was filed in, or suggested for.
  final String? courseId;

  /// The source the import created (« Retirer » deletes it).
  final String? sourceId;
  final String? pendingJson;

  /// JSON lists of concept ids, for « Retirer »: created by the import, and linked by it to the course.
  final String? createdConceptIds;
  final String? linkedConceptIds;
  const GalleryItemRow({
    required this.assetId,
    required this.seenAt,
    required this.verdict,
    required this.isScreenshot,
    required this.reason,
    this.courseId,
    this.sourceId,
    this.pendingJson,
    this.createdConceptIds,
    this.linkedConceptIds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<String>(assetId);
    map['seen_at'] = Variable<DateTime>(seenAt);
    map['verdict'] = Variable<String>(verdict);
    map['is_screenshot'] = Variable<bool>(isScreenshot);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || courseId != null) {
      map['course_id'] = Variable<String>(courseId);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    if (!nullToAbsent || pendingJson != null) {
      map['pending_json'] = Variable<String>(pendingJson);
    }
    if (!nullToAbsent || createdConceptIds != null) {
      map['created_concept_ids'] = Variable<String>(createdConceptIds);
    }
    if (!nullToAbsent || linkedConceptIds != null) {
      map['linked_concept_ids'] = Variable<String>(linkedConceptIds);
    }
    return map;
  }

  GalleryItemsCompanion toCompanion(bool nullToAbsent) {
    return GalleryItemsCompanion(
      assetId: Value(assetId),
      seenAt: Value(seenAt),
      verdict: Value(verdict),
      isScreenshot: Value(isScreenshot),
      reason: Value(reason),
      courseId: courseId == null && nullToAbsent
          ? const Value.absent()
          : Value(courseId),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      pendingJson: pendingJson == null && nullToAbsent
          ? const Value.absent()
          : Value(pendingJson),
      createdConceptIds: createdConceptIds == null && nullToAbsent
          ? const Value.absent()
          : Value(createdConceptIds),
      linkedConceptIds: linkedConceptIds == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedConceptIds),
    );
  }

  factory GalleryItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GalleryItemRow(
      assetId: serializer.fromJson<String>(json['assetId']),
      seenAt: serializer.fromJson<DateTime>(json['seenAt']),
      verdict: serializer.fromJson<String>(json['verdict']),
      isScreenshot: serializer.fromJson<bool>(json['isScreenshot']),
      reason: serializer.fromJson<String>(json['reason']),
      courseId: serializer.fromJson<String?>(json['courseId']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      pendingJson: serializer.fromJson<String?>(json['pendingJson']),
      createdConceptIds: serializer.fromJson<String?>(
        json['createdConceptIds'],
      ),
      linkedConceptIds: serializer.fromJson<String?>(json['linkedConceptIds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<String>(assetId),
      'seenAt': serializer.toJson<DateTime>(seenAt),
      'verdict': serializer.toJson<String>(verdict),
      'isScreenshot': serializer.toJson<bool>(isScreenshot),
      'reason': serializer.toJson<String>(reason),
      'courseId': serializer.toJson<String?>(courseId),
      'sourceId': serializer.toJson<String?>(sourceId),
      'pendingJson': serializer.toJson<String?>(pendingJson),
      'createdConceptIds': serializer.toJson<String?>(createdConceptIds),
      'linkedConceptIds': serializer.toJson<String?>(linkedConceptIds),
    };
  }

  GalleryItemRow copyWith({
    String? assetId,
    DateTime? seenAt,
    String? verdict,
    bool? isScreenshot,
    String? reason,
    Value<String?> courseId = const Value.absent(),
    Value<String?> sourceId = const Value.absent(),
    Value<String?> pendingJson = const Value.absent(),
    Value<String?> createdConceptIds = const Value.absent(),
    Value<String?> linkedConceptIds = const Value.absent(),
  }) => GalleryItemRow(
    assetId: assetId ?? this.assetId,
    seenAt: seenAt ?? this.seenAt,
    verdict: verdict ?? this.verdict,
    isScreenshot: isScreenshot ?? this.isScreenshot,
    reason: reason ?? this.reason,
    courseId: courseId.present ? courseId.value : this.courseId,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    pendingJson: pendingJson.present ? pendingJson.value : this.pendingJson,
    createdConceptIds: createdConceptIds.present
        ? createdConceptIds.value
        : this.createdConceptIds,
    linkedConceptIds: linkedConceptIds.present
        ? linkedConceptIds.value
        : this.linkedConceptIds,
  );
  GalleryItemRow copyWithCompanion(GalleryItemsCompanion data) {
    return GalleryItemRow(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      seenAt: data.seenAt.present ? data.seenAt.value : this.seenAt,
      verdict: data.verdict.present ? data.verdict.value : this.verdict,
      isScreenshot: data.isScreenshot.present
          ? data.isScreenshot.value
          : this.isScreenshot,
      reason: data.reason.present ? data.reason.value : this.reason,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      pendingJson: data.pendingJson.present
          ? data.pendingJson.value
          : this.pendingJson,
      createdConceptIds: data.createdConceptIds.present
          ? data.createdConceptIds.value
          : this.createdConceptIds,
      linkedConceptIds: data.linkedConceptIds.present
          ? data.linkedConceptIds.value
          : this.linkedConceptIds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GalleryItemRow(')
          ..write('assetId: $assetId, ')
          ..write('seenAt: $seenAt, ')
          ..write('verdict: $verdict, ')
          ..write('isScreenshot: $isScreenshot, ')
          ..write('reason: $reason, ')
          ..write('courseId: $courseId, ')
          ..write('sourceId: $sourceId, ')
          ..write('pendingJson: $pendingJson, ')
          ..write('createdConceptIds: $createdConceptIds, ')
          ..write('linkedConceptIds: $linkedConceptIds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    assetId,
    seenAt,
    verdict,
    isScreenshot,
    reason,
    courseId,
    sourceId,
    pendingJson,
    createdConceptIds,
    linkedConceptIds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GalleryItemRow &&
          other.assetId == this.assetId &&
          other.seenAt == this.seenAt &&
          other.verdict == this.verdict &&
          other.isScreenshot == this.isScreenshot &&
          other.reason == this.reason &&
          other.courseId == this.courseId &&
          other.sourceId == this.sourceId &&
          other.pendingJson == this.pendingJson &&
          other.createdConceptIds == this.createdConceptIds &&
          other.linkedConceptIds == this.linkedConceptIds);
}

class GalleryItemsCompanion extends UpdateCompanion<GalleryItemRow> {
  final Value<String> assetId;
  final Value<DateTime> seenAt;
  final Value<String> verdict;
  final Value<bool> isScreenshot;
  final Value<String> reason;
  final Value<String?> courseId;
  final Value<String?> sourceId;
  final Value<String?> pendingJson;
  final Value<String?> createdConceptIds;
  final Value<String?> linkedConceptIds;
  final Value<int> rowid;
  const GalleryItemsCompanion({
    this.assetId = const Value.absent(),
    this.seenAt = const Value.absent(),
    this.verdict = const Value.absent(),
    this.isScreenshot = const Value.absent(),
    this.reason = const Value.absent(),
    this.courseId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.pendingJson = const Value.absent(),
    this.createdConceptIds = const Value.absent(),
    this.linkedConceptIds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GalleryItemsCompanion.insert({
    required String assetId,
    required DateTime seenAt,
    required String verdict,
    this.isScreenshot = const Value.absent(),
    this.reason = const Value.absent(),
    this.courseId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.pendingJson = const Value.absent(),
    this.createdConceptIds = const Value.absent(),
    this.linkedConceptIds = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId),
       seenAt = Value(seenAt),
       verdict = Value(verdict);
  static Insertable<GalleryItemRow> custom({
    Expression<String>? assetId,
    Expression<DateTime>? seenAt,
    Expression<String>? verdict,
    Expression<bool>? isScreenshot,
    Expression<String>? reason,
    Expression<String>? courseId,
    Expression<String>? sourceId,
    Expression<String>? pendingJson,
    Expression<String>? createdConceptIds,
    Expression<String>? linkedConceptIds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (seenAt != null) 'seen_at': seenAt,
      if (verdict != null) 'verdict': verdict,
      if (isScreenshot != null) 'is_screenshot': isScreenshot,
      if (reason != null) 'reason': reason,
      if (courseId != null) 'course_id': courseId,
      if (sourceId != null) 'source_id': sourceId,
      if (pendingJson != null) 'pending_json': pendingJson,
      if (createdConceptIds != null) 'created_concept_ids': createdConceptIds,
      if (linkedConceptIds != null) 'linked_concept_ids': linkedConceptIds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GalleryItemsCompanion copyWith({
    Value<String>? assetId,
    Value<DateTime>? seenAt,
    Value<String>? verdict,
    Value<bool>? isScreenshot,
    Value<String>? reason,
    Value<String?>? courseId,
    Value<String?>? sourceId,
    Value<String?>? pendingJson,
    Value<String?>? createdConceptIds,
    Value<String?>? linkedConceptIds,
    Value<int>? rowid,
  }) {
    return GalleryItemsCompanion(
      assetId: assetId ?? this.assetId,
      seenAt: seenAt ?? this.seenAt,
      verdict: verdict ?? this.verdict,
      isScreenshot: isScreenshot ?? this.isScreenshot,
      reason: reason ?? this.reason,
      courseId: courseId ?? this.courseId,
      sourceId: sourceId ?? this.sourceId,
      pendingJson: pendingJson ?? this.pendingJson,
      createdConceptIds: createdConceptIds ?? this.createdConceptIds,
      linkedConceptIds: linkedConceptIds ?? this.linkedConceptIds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (seenAt.present) {
      map['seen_at'] = Variable<DateTime>(seenAt.value);
    }
    if (verdict.present) {
      map['verdict'] = Variable<String>(verdict.value);
    }
    if (isScreenshot.present) {
      map['is_screenshot'] = Variable<bool>(isScreenshot.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (pendingJson.present) {
      map['pending_json'] = Variable<String>(pendingJson.value);
    }
    if (createdConceptIds.present) {
      map['created_concept_ids'] = Variable<String>(createdConceptIds.value);
    }
    if (linkedConceptIds.present) {
      map['linked_concept_ids'] = Variable<String>(linkedConceptIds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GalleryItemsCompanion(')
          ..write('assetId: $assetId, ')
          ..write('seenAt: $seenAt, ')
          ..write('verdict: $verdict, ')
          ..write('isScreenshot: $isScreenshot, ')
          ..write('reason: $reason, ')
          ..write('courseId: $courseId, ')
          ..write('sourceId: $sourceId, ')
          ..write('pendingJson: $pendingJson, ')
          ..write('createdConceptIds: $createdConceptIds, ')
          ..write('linkedConceptIds: $linkedConceptIds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ConceptsTable concepts = $ConceptsTable(this);
  late final $ReviewItemsTable reviewItems = $ReviewItemsTable(this);
  late final $ReviewEventsTable reviewEvents = $ReviewEventsTable(this);
  late final Trigger reviewEventsAppendOnly = Trigger(
    'CREATE TRIGGER review_events_append_only BEFORE UPDATE ON review_events BEGIN SELECT RAISE (ABORT, \'review_events is append-only\');END',
    'review_events_append_only',
  );
  late final $CoursesTable courses = $CoursesTable(this);
  late final $CourseConceptsTable courseConcepts = $CourseConceptsTable(this);
  late final $SourcesTable sources = $SourcesTable(this);
  late final $EvidenceLinksTable evidenceLinks = $EvidenceLinksTable(this);
  late final $ConceptEdgesTable conceptEdges = $ConceptEdgesTable(this);
  late final $ScheduleStatesTable scheduleStates = $ScheduleStatesTable(this);
  late final $AppSettingsEntriesTable appSettingsEntries =
      $AppSettingsEntriesTable(this);
  late final $GalleryItemsTable galleryItems = $GalleryItemsTable(this);
  late final Index idxCourseConceptsConcept = Index(
    'idx_course_concepts_concept',
    'CREATE INDEX idx_course_concepts_concept ON course_concepts (concept_id)',
  );
  late final Index idxEvidenceLinksConcept = Index(
    'idx_evidence_links_concept',
    'CREATE INDEX idx_evidence_links_concept ON evidence_links (concept_id)',
  );
  late final Index idxEvidenceLinksSource = Index(
    'idx_evidence_links_source',
    'CREATE INDEX idx_evidence_links_source ON evidence_links (source_id)',
  );
  late final Index idxConceptEdgesFrom = Index(
    'idx_concept_edges_from',
    'CREATE INDEX idx_concept_edges_from ON concept_edges (from_concept_id)',
  );
  late final Index idxConceptEdgesTo = Index(
    'idx_concept_edges_to',
    'CREATE INDEX idx_concept_edges_to ON concept_edges (to_concept_id)',
  );
  late final Index idxReviewEventsItem = Index(
    'idx_review_events_item',
    'CREATE INDEX idx_review_events_item ON review_events (review_item_id, reviewed_at)',
  );
  late final Index idxScheduleStateDue = Index(
    'idx_schedule_state_due',
    'CREATE INDEX idx_schedule_state_due ON schedule_state (due_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    concepts,
    reviewItems,
    reviewEvents,
    reviewEventsAppendOnly,
    courses,
    courseConcepts,
    sources,
    evidenceLinks,
    conceptEdges,
    scheduleStates,
    appSettingsEntries,
    galleryItems,
    idxCourseConceptsConcept,
    idxEvidenceLinksConcept,
    idxEvidenceLinksSource,
    idxConceptEdgesFrom,
    idxConceptEdgesTo,
    idxReviewEventsItem,
    idxScheduleStateDue,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'review_events',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'courses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('course_concepts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'concepts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('course_concepts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'concepts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('evidence_links', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'courses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('gallery_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('gallery_items', kind: UpdateKind.update)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ConceptsTableCreateCompanionBuilder = ConceptsCompanion Function({
  required String id,
  required String name,
  required String normalizedName,
  Value<String> definition,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$ConceptsTableUpdateCompanionBuilder = ConceptsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> normalizedName,
  Value<String> definition,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$ConceptsTableReferences
    extends BaseReferences<_$AppDatabase, $ConceptsTable, ConceptRow> {
  $$ConceptsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ReviewItemsTable, List<ReviewItemRow>>
  _reviewItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewItems,
    aliasName: 'concepts__id__review_items__concept_id',
  );

  $$ReviewItemsTableProcessedTableManager get reviewItemsRefs {
    final manager = $$ReviewItemsTableTableManager(
      $_db,
      $_db.reviewItems,
    ).filter((f) => f.conceptId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CourseConceptsTable, List<CourseConceptRow>>
  _courseConceptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.courseConcepts,
    aliasName: 'concepts__id__course_concepts__concept_id',
  );

  $$CourseConceptsTableProcessedTableManager get courseConceptsRefs {
    final manager = $$CourseConceptsTableTableManager(
      $_db,
      $_db.courseConcepts,
    ).filter((f) => f.conceptId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_courseConceptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EvidenceLinksTable, List<EvidenceLinkRow>>
  _evidenceLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.evidenceLinks,
    aliasName: 'concepts__id__evidence_links__concept_id',
  );

  $$EvidenceLinksTableProcessedTableManager get evidenceLinksRefs {
    final manager = $$EvidenceLinksTableTableManager(
      $_db,
      $_db.evidenceLinks,
    ).filter((f) => f.conceptId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_evidenceLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ConceptEdgesTable, List<ConceptEdgeRow>>
  _outgoingEdgesTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.conceptEdges,
    aliasName: 'concepts__id__concept_edges__from_concept_id',
  );

  $$ConceptEdgesTableProcessedTableManager get outgoingEdges {
    final manager = $$ConceptEdgesTableTableManager(
      $_db,
      $_db.conceptEdges,
    ).filter((f) => f.fromConceptId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outgoingEdgesTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ConceptEdgesTable, List<ConceptEdgeRow>>
  _incomingEdgesTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.conceptEdges,
    aliasName: 'concepts__id__concept_edges__to_concept_id',
  );

  $$ConceptEdgesTableProcessedTableManager get incomingEdges {
    final manager = $$ConceptEdgesTableTableManager(
      $_db,
      $_db.conceptEdges,
    ).filter((f) => f.toConceptId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_incomingEdgesTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ConceptsTableFilterComposer
    extends Composer<_$AppDatabase, $ConceptsTable> {
  $$ConceptsTableFilterComposer({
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

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> reviewItemsRefs(
    Expression<bool> Function($$ReviewItemsTableFilterComposer f) f,
  ) {
    final $$ReviewItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewItems,
      getReferencedColumn: (t) => t.conceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewItemsTableFilterComposer(
            $db: $db,
            $table: $db.reviewItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> courseConceptsRefs(
    Expression<bool> Function($$CourseConceptsTableFilterComposer f) f,
  ) {
    final $$CourseConceptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.courseConcepts,
      getReferencedColumn: (t) => t.conceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourseConceptsTableFilterComposer(
            $db: $db,
            $table: $db.courseConcepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> evidenceLinksRefs(
    Expression<bool> Function($$EvidenceLinksTableFilterComposer f) f,
  ) {
    final $$EvidenceLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evidenceLinks,
      getReferencedColumn: (t) => t.conceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvidenceLinksTableFilterComposer(
            $db: $db,
            $table: $db.evidenceLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outgoingEdges(
    Expression<bool> Function($$ConceptEdgesTableFilterComposer f) f,
  ) {
    final $$ConceptEdgesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conceptEdges,
      getReferencedColumn: (t) => t.fromConceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptEdgesTableFilterComposer(
            $db: $db,
            $table: $db.conceptEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomingEdges(
    Expression<bool> Function($$ConceptEdgesTableFilterComposer f) f,
  ) {
    final $$ConceptEdgesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conceptEdges,
      getReferencedColumn: (t) => t.toConceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptEdgesTableFilterComposer(
            $db: $db,
            $table: $db.conceptEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConceptsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConceptsTable> {
  $$ConceptsTableOrderingComposer({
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

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConceptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConceptsTable> {
  $$ConceptsTableAnnotationComposer({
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

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> reviewItemsRefs<T extends Object>(
    Expression<T> Function($$ReviewItemsTableAnnotationComposer a) f,
  ) {
    final $$ReviewItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewItems,
      getReferencedColumn: (t) => t.conceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> courseConceptsRefs<T extends Object>(
    Expression<T> Function($$CourseConceptsTableAnnotationComposer a) f,
  ) {
    final $$CourseConceptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.courseConcepts,
      getReferencedColumn: (t) => t.conceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourseConceptsTableAnnotationComposer(
            $db: $db,
            $table: $db.courseConcepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> evidenceLinksRefs<T extends Object>(
    Expression<T> Function($$EvidenceLinksTableAnnotationComposer a) f,
  ) {
    final $$EvidenceLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evidenceLinks,
      getReferencedColumn: (t) => t.conceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvidenceLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.evidenceLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outgoingEdges<T extends Object>(
    Expression<T> Function($$ConceptEdgesTableAnnotationComposer a) f,
  ) {
    final $$ConceptEdgesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conceptEdges,
      getReferencedColumn: (t) => t.fromConceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptEdgesTableAnnotationComposer(
            $db: $db,
            $table: $db.conceptEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incomingEdges<T extends Object>(
    Expression<T> Function($$ConceptEdgesTableAnnotationComposer a) f,
  ) {
    final $$ConceptEdgesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conceptEdges,
      getReferencedColumn: (t) => t.toConceptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptEdgesTableAnnotationComposer(
            $db: $db,
            $table: $db.conceptEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConceptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConceptsTable,
          ConceptRow,
          $$ConceptsTableFilterComposer,
          $$ConceptsTableOrderingComposer,
          $$ConceptsTableAnnotationComposer,
          $$ConceptsTableCreateCompanionBuilder,
          $$ConceptsTableUpdateCompanionBuilder,
          (ConceptRow, $$ConceptsTableReferences),
          ConceptRow,
          PrefetchHooks Function({
            bool reviewItemsRefs,
            bool courseConceptsRefs,
            bool evidenceLinksRefs,
            bool outgoingEdges,
            bool incomingEdges,
          })
        > {
  $$ConceptsTableTableManager(_$AppDatabase db, $ConceptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConceptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConceptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConceptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String> definition = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConceptsCompanion(
                id: id,
                name: name,
                normalizedName: normalizedName,
                definition: definition,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String normalizedName,
                Value<String> definition = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ConceptsCompanion.insert(
                id: id,
                name: name,
                normalizedName: normalizedName,
                definition: definition,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConceptsTable, ConceptRow>(table),
                  $$ConceptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                reviewItemsRefs = false,
                courseConceptsRefs = false,
                evidenceLinksRefs = false,
                outgoingEdges = false,
                incomingEdges = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reviewItemsRefs) db.reviewItems,
                    if (courseConceptsRefs) db.courseConcepts,
                    if (evidenceLinksRefs) db.evidenceLinks,
                    if (outgoingEdges) db.conceptEdges,
                    if (incomingEdges) db.conceptEdges,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reviewItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          ConceptRow,
                          $ConceptsTable,
                          ReviewItemRow,
                          $ReviewItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConceptsTableReferences
                              ._reviewItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConceptsTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'concept_id',
                          typedResults: items,
                        ),
                      if (courseConceptsRefs)
                        await $_getPrefetchedDataByColumns<
                          ConceptRow,
                          $ConceptsTable,
                          CourseConceptRow,
                          $CourseConceptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConceptsTableReferences
                              ._courseConceptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConceptsTableReferences(
                                db,
                                table,
                                p0,
                              ).courseConceptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'concept_id',
                          typedResults: items,
                        ),
                      if (evidenceLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          ConceptRow,
                          $ConceptsTable,
                          EvidenceLinkRow,
                          $EvidenceLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConceptsTableReferences
                              ._evidenceLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConceptsTableReferences(
                                db,
                                table,
                                p0,
                              ).evidenceLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'concept_id',
                          typedResults: items,
                        ),
                      if (outgoingEdges)
                        await $_getPrefetchedDataByColumns<
                          ConceptRow,
                          $ConceptsTable,
                          ConceptEdgeRow,
                          $ConceptEdgesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConceptsTableReferences
                              ._outgoingEdgesTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConceptsTableReferences(
                                db,
                                table,
                                p0,
                              ).outgoingEdges,
                          currentColumn: 'id',
                          referencedColumn: 'from_concept_id',
                          typedResults: items,
                        ),
                      if (incomingEdges)
                        await $_getPrefetchedDataByColumns<
                          ConceptRow,
                          $ConceptsTable,
                          ConceptEdgeRow,
                          $ConceptEdgesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConceptsTableReferences
                              ._incomingEdgesTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConceptsTableReferences(
                                db,
                                table,
                                p0,
                              ).incomingEdges,
                          currentColumn: 'id',
                          referencedColumn: 'to_concept_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ConceptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConceptsTable,
      ConceptRow,
      $$ConceptsTableFilterComposer,
      $$ConceptsTableOrderingComposer,
      $$ConceptsTableAnnotationComposer,
      $$ConceptsTableCreateCompanionBuilder,
      $$ConceptsTableUpdateCompanionBuilder,
      (ConceptRow, $$ConceptsTableReferences),
      ConceptRow,
      PrefetchHooks Function({
        bool reviewItemsRefs,
        bool courseConceptsRefs,
        bool evidenceLinksRefs,
        bool outgoingEdges,
        bool incomingEdges,
      })
    >;
typedef $$ReviewItemsTableCreateCompanionBuilder =
    ReviewItemsCompanion Function({
      required String id,
      required String conceptId,
      required String prompt,
      required String answer,
      Value<int> rowid,
    });
typedef $$ReviewItemsTableUpdateCompanionBuilder =
    ReviewItemsCompanion Function({
      Value<String> id,
      Value<String> conceptId,
      Value<String> prompt,
      Value<String> answer,
      Value<int> rowid,
    });

final class $$ReviewItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewItemsTable, ReviewItemRow> {
  $$ReviewItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConceptsTable _conceptIdTable(_$AppDatabase db) =>
      db.concepts.createAlias('review_items__concept_id__concepts__id');

  $$ConceptsTableProcessedTableManager get conceptId {
    final $_column = $_itemColumn<String>('concept_id')!;

    final manager = $$ConceptsTableTableManager(
      $_db,
      $_db.concepts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conceptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReviewEventsTable, List<ReviewEventRow>>
  _reviewEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewEvents,
    aliasName: 'review_items__id__review_events__review_item_id',
  );

  $$ReviewEventsTableProcessedTableManager get reviewEventsRefs {
    final manager = $$ReviewEventsTableTableManager(
      $_db,
      $_db.reviewEvents,
    ).filter((f) => f.reviewItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ScheduleStatesTable, List<ScheduleStateRow>>
  _scheduleStatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.scheduleStates,
    aliasName: 'review_items__id__schedule_state__review_item_id',
  );

  $$ScheduleStatesTableProcessedTableManager get scheduleStatesRefs {
    final manager = $$ScheduleStatesTableTableManager(
      $_db,
      $_db.scheduleStates,
    ).filter((f) => f.reviewItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_scheduleStatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReviewItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewItemsTable> {
  $$ReviewItemsTableFilterComposer({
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

  ColumnFilters<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  $$ConceptsTableFilterComposer get conceptId {
    final $$ConceptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableFilterComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reviewEventsRefs(
    Expression<bool> Function($$ReviewEventsTableFilterComposer f) f,
  ) {
    final $$ReviewEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewEvents,
      getReferencedColumn: (t) => t.reviewItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewEventsTableFilterComposer(
            $db: $db,
            $table: $db.reviewEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> scheduleStatesRefs(
    Expression<bool> Function($$ScheduleStatesTableFilterComposer f) f,
  ) {
    final $$ScheduleStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleStates,
      getReferencedColumn: (t) => t.reviewItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleStatesTableFilterComposer(
            $db: $db,
            $table: $db.scheduleStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReviewItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewItemsTable> {
  $$ReviewItemsTableOrderingComposer({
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

  ColumnOrderings<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConceptsTableOrderingComposer get conceptId {
    final $$ConceptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableOrderingComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewItemsTable> {
  $$ReviewItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  $$ConceptsTableAnnotationComposer get conceptId {
    final $$ConceptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableAnnotationComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reviewEventsRefs<T extends Object>(
    Expression<T> Function($$ReviewEventsTableAnnotationComposer a) f,
  ) {
    final $$ReviewEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewEvents,
      getReferencedColumn: (t) => t.reviewItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> scheduleStatesRefs<T extends Object>(
    Expression<T> Function($$ScheduleStatesTableAnnotationComposer a) f,
  ) {
    final $$ScheduleStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleStates,
      getReferencedColumn: (t) => t.reviewItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.scheduleStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReviewItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewItemsTable,
          ReviewItemRow,
          $$ReviewItemsTableFilterComposer,
          $$ReviewItemsTableOrderingComposer,
          $$ReviewItemsTableAnnotationComposer,
          $$ReviewItemsTableCreateCompanionBuilder,
          $$ReviewItemsTableUpdateCompanionBuilder,
          (ReviewItemRow, $$ReviewItemsTableReferences),
          ReviewItemRow,
          PrefetchHooks Function({
            bool conceptId,
            bool reviewEventsRefs,
            bool scheduleStatesRefs,
          })
        > {
  $$ReviewItemsTableTableManager(_$AppDatabase db, $ReviewItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conceptId = const Value.absent(),
                Value<String> prompt = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewItemsCompanion(
                id: id,
                conceptId: conceptId,
                prompt: prompt,
                answer: answer,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conceptId,
                required String prompt,
                required String answer,
                Value<int> rowid = const Value.absent(),
              }) => ReviewItemsCompanion.insert(
                id: id,
                conceptId: conceptId,
                prompt: prompt,
                answer: answer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewItemsTable, ReviewItemRow>(table),
                  $$ReviewItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                conceptId = false,
                reviewEventsRefs = false,
                scheduleStatesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reviewEventsRefs) db.reviewEvents,
                    if (scheduleStatesRefs) db.scheduleStates,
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
                        if (conceptId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.conceptId,
                            referencedTable: $$ReviewItemsTableReferences
                                ._conceptIdTable(db),
                            referencedColumn: $$ReviewItemsTableReferences
                                ._conceptIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reviewEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          ReviewItemRow,
                          $ReviewItemsTable,
                          ReviewEventRow,
                          $ReviewEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReviewItemsTableReferences
                              ._reviewEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReviewItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'review_item_id',
                          typedResults: items,
                        ),
                      if (scheduleStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          ReviewItemRow,
                          $ReviewItemsTable,
                          ScheduleStateRow,
                          $ScheduleStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReviewItemsTableReferences
                              ._scheduleStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReviewItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduleStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'review_item_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ReviewItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewItemsTable,
      ReviewItemRow,
      $$ReviewItemsTableFilterComposer,
      $$ReviewItemsTableOrderingComposer,
      $$ReviewItemsTableAnnotationComposer,
      $$ReviewItemsTableCreateCompanionBuilder,
      $$ReviewItemsTableUpdateCompanionBuilder,
      (ReviewItemRow, $$ReviewItemsTableReferences),
      ReviewItemRow,
      PrefetchHooks Function({
        bool conceptId,
        bool reviewEventsRefs,
        bool scheduleStatesRefs,
      })
    >;
typedef $$ReviewEventsTableCreateCompanionBuilder =
    ReviewEventsCompanion Function({
      required String id,
      required String reviewItemId,
      required Grade grade,
      required DateTime reviewedAt,
      Value<int> rowid,
    });
typedef $$ReviewEventsTableUpdateCompanionBuilder =
    ReviewEventsCompanion Function({
      Value<String> id,
      Value<String> reviewItemId,
      Value<Grade> grade,
      Value<DateTime> reviewedAt,
      Value<int> rowid,
    });

final class $$ReviewEventsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewEventsTable, ReviewEventRow> {
  $$ReviewEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReviewItemsTable _reviewItemIdTable(_$AppDatabase db) => db
      .reviewItems
      .createAlias('review_events__review_item_id__review_items__id');

  $$ReviewItemsTableProcessedTableManager get reviewItemId {
    final $_column = $_itemColumn<String>('review_item_id')!;

    final manager = $$ReviewItemsTableTableManager(
      $_db,
      $_db.reviewItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reviewItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewEventsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewEventsTable> {
  $$ReviewEventsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Grade, Grade, String> get grade =>
      $composableBuilder(
        column: $table.grade,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ReviewItemsTableFilterComposer get reviewItemId {
    final $$ReviewItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reviewItemId,
      referencedTable: $db.reviewItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewItemsTableFilterComposer(
            $db: $db,
            $table: $db.reviewItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewEventsTable> {
  $$ReviewEventsTableOrderingComposer({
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

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReviewItemsTableOrderingComposer get reviewItemId {
    final $$ReviewItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reviewItemId,
      referencedTable: $db.reviewItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewItemsTableOrderingComposer(
            $db: $db,
            $table: $db.reviewItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewEventsTable> {
  $$ReviewEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Grade, String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  $$ReviewItemsTableAnnotationComposer get reviewItemId {
    final $$ReviewItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reviewItemId,
      referencedTable: $db.reviewItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewEventsTable,
          ReviewEventRow,
          $$ReviewEventsTableFilterComposer,
          $$ReviewEventsTableOrderingComposer,
          $$ReviewEventsTableAnnotationComposer,
          $$ReviewEventsTableCreateCompanionBuilder,
          $$ReviewEventsTableUpdateCompanionBuilder,
          (ReviewEventRow, $$ReviewEventsTableReferences),
          ReviewEventRow,
          PrefetchHooks Function({bool reviewItemId})
        > {
  $$ReviewEventsTableTableManager(_$AppDatabase db, $ReviewEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> reviewItemId = const Value.absent(),
                Value<Grade> grade = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewEventsCompanion(
                id: id,
                reviewItemId: reviewItemId,
                grade: grade,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String reviewItemId,
                required Grade grade,
                required DateTime reviewedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReviewEventsCompanion.insert(
                id: id,
                reviewItemId: reviewItemId,
                grade: grade,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewEventsTable, ReviewEventRow>(table),
                  $$ReviewEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reviewItemId = false}) {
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
                    if (reviewItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reviewItemId,
                        referencedTable: $$ReviewEventsTableReferences
                            ._reviewItemIdTable(db),
                        referencedColumn: $$ReviewEventsTableReferences
                            ._reviewItemIdTable(db)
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

typedef $$ReviewEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewEventsTable,
      ReviewEventRow,
      $$ReviewEventsTableFilterComposer,
      $$ReviewEventsTableOrderingComposer,
      $$ReviewEventsTableAnnotationComposer,
      $$ReviewEventsTableCreateCompanionBuilder,
      $$ReviewEventsTableUpdateCompanionBuilder,
      (ReviewEventRow, $$ReviewEventsTableReferences),
      ReviewEventRow,
      PrefetchHooks Function({bool reviewItemId})
    >;
typedef $$CoursesTableCreateCompanionBuilder = CoursesCompanion Function({
  required String id,
  required String name,
  Value<int> colorIndex,
  required DateTime createdAt,
  Value<bool> archived,
  Value<DateTime?> examDate,
  Value<int> rowid,
});
typedef $$CoursesTableUpdateCompanionBuilder = CoursesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> colorIndex,
  Value<DateTime> createdAt,
  Value<bool> archived,
  Value<DateTime?> examDate,
  Value<int> rowid,
});

final class $$CoursesTableReferences
    extends BaseReferences<_$AppDatabase, $CoursesTable, CourseRow> {
  $$CoursesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CourseConceptsTable, List<CourseConceptRow>>
  _courseConceptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.courseConcepts,
    aliasName: 'courses__id__course_concepts__course_id',
  );

  $$CourseConceptsTableProcessedTableManager get courseConceptsRefs {
    final manager = $$CourseConceptsTableTableManager(
      $_db,
      $_db.courseConcepts,
    ).filter((f) => f.courseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_courseConceptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GalleryItemsTable, List<GalleryItemRow>>
  _galleryItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.galleryItems,
    aliasName: 'courses__id__gallery_items__course_id',
  );

  $$GalleryItemsTableProcessedTableManager get galleryItemsRefs {
    final manager = $$GalleryItemsTableTableManager(
      $_db,
      $_db.galleryItems,
    ).filter((f) => f.courseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_galleryItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CoursesTableFilterComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableFilterComposer({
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

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get examDate => $composableBuilder(
    column: $table.examDate,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> courseConceptsRefs(
    Expression<bool> Function($$CourseConceptsTableFilterComposer f) f,
  ) {
    final $$CourseConceptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.courseConcepts,
      getReferencedColumn: (t) => t.courseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourseConceptsTableFilterComposer(
            $db: $db,
            $table: $db.courseConcepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> galleryItemsRefs(
    Expression<bool> Function($$GalleryItemsTableFilterComposer f) f,
  ) {
    final $$GalleryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.galleryItems,
      getReferencedColumn: (t) => t.courseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GalleryItemsTableFilterComposer(
            $db: $db,
            $table: $db.galleryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CoursesTableOrderingComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableOrderingComposer({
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

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get examDate => $composableBuilder(
    column: $table.examDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CoursesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableAnnotationComposer({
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

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get examDate =>
      $composableBuilder(column: $table.examDate, builder: (column) => column);

  Expression<T> courseConceptsRefs<T extends Object>(
    Expression<T> Function($$CourseConceptsTableAnnotationComposer a) f,
  ) {
    final $$CourseConceptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.courseConcepts,
      getReferencedColumn: (t) => t.courseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CourseConceptsTableAnnotationComposer(
            $db: $db,
            $table: $db.courseConcepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> galleryItemsRefs<T extends Object>(
    Expression<T> Function($$GalleryItemsTableAnnotationComposer a) f,
  ) {
    final $$GalleryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.galleryItems,
      getReferencedColumn: (t) => t.courseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GalleryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.galleryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CoursesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CoursesTable,
          CourseRow,
          $$CoursesTableFilterComposer,
          $$CoursesTableOrderingComposer,
          $$CoursesTableAnnotationComposer,
          $$CoursesTableCreateCompanionBuilder,
          $$CoursesTableUpdateCompanionBuilder,
          (CourseRow, $$CoursesTableReferences),
          CourseRow,
          PrefetchHooks Function({
            bool courseConceptsRefs,
            bool galleryItemsRefs,
          })
        > {
  $$CoursesTableTableManager(_$AppDatabase db, $CoursesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoursesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoursesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CoursesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime?> examDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoursesCompanion(
                id: id,
                name: name,
                colorIndex: colorIndex,
                createdAt: createdAt,
                archived: archived,
                examDate: examDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> colorIndex = const Value.absent(),
                required DateTime createdAt,
                Value<bool> archived = const Value.absent(),
                Value<DateTime?> examDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoursesCompanion.insert(
                id: id,
                name: name,
                colorIndex: colorIndex,
                createdAt: createdAt,
                archived: archived,
                examDate: examDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CoursesTable, CourseRow>(table),
                  $$CoursesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({courseConceptsRefs = false, galleryItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (courseConceptsRefs) db.courseConcepts,
                    if (galleryItemsRefs) db.galleryItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (courseConceptsRefs)
                        await $_getPrefetchedDataByColumns<
                          CourseRow,
                          $CoursesTable,
                          CourseConceptRow,
                          $CourseConceptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CoursesTableReferences
                              ._courseConceptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CoursesTableReferences(
                                db,
                                table,
                                p0,
                              ).courseConceptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'course_id',
                          typedResults: items,
                        ),
                      if (galleryItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          CourseRow,
                          $CoursesTable,
                          GalleryItemRow,
                          $GalleryItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CoursesTableReferences
                              ._galleryItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CoursesTableReferences(
                                db,
                                table,
                                p0,
                              ).galleryItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'course_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CoursesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CoursesTable,
      CourseRow,
      $$CoursesTableFilterComposer,
      $$CoursesTableOrderingComposer,
      $$CoursesTableAnnotationComposer,
      $$CoursesTableCreateCompanionBuilder,
      $$CoursesTableUpdateCompanionBuilder,
      (CourseRow, $$CoursesTableReferences),
      CourseRow,
      PrefetchHooks Function({bool courseConceptsRefs, bool galleryItemsRefs})
    >;
typedef $$CourseConceptsTableCreateCompanionBuilder =
    CourseConceptsCompanion Function({
      required String courseId,
      required String conceptId,
      Value<double> importance,
      Value<int> rowid,
    });
typedef $$CourseConceptsTableUpdateCompanionBuilder =
    CourseConceptsCompanion Function({
      Value<String> courseId,
      Value<String> conceptId,
      Value<double> importance,
      Value<int> rowid,
    });

final class $$CourseConceptsTableReferences
    extends
        BaseReferences<_$AppDatabase, $CourseConceptsTable, CourseConceptRow> {
  $$CourseConceptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CoursesTable _courseIdTable(_$AppDatabase db) =>
      db.courses.createAlias('course_concepts__course_id__courses__id');

  $$CoursesTableProcessedTableManager get courseId {
    final $_column = $_itemColumn<String>('course_id')!;

    final manager = $$CoursesTableTableManager(
      $_db,
      $_db.courses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_courseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ConceptsTable _conceptIdTable(_$AppDatabase db) =>
      db.concepts.createAlias('course_concepts__concept_id__concepts__id');

  $$ConceptsTableProcessedTableManager get conceptId {
    final $_column = $_itemColumn<String>('concept_id')!;

    final manager = $$ConceptsTableTableManager(
      $_db,
      $_db.concepts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conceptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CourseConceptsTableFilterComposer
    extends Composer<_$AppDatabase, $CourseConceptsTable> {
  $$CourseConceptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => ColumnFilters(column),
  );

  $$CoursesTableFilterComposer get courseId {
    final $$CoursesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courseId,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableFilterComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConceptsTableFilterComposer get conceptId {
    final $$ConceptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableFilterComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CourseConceptsTableOrderingComposer
    extends Composer<_$AppDatabase, $CourseConceptsTable> {
  $$CourseConceptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => ColumnOrderings(column),
  );

  $$CoursesTableOrderingComposer get courseId {
    final $$CoursesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courseId,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableOrderingComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConceptsTableOrderingComposer get conceptId {
    final $$ConceptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableOrderingComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CourseConceptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CourseConceptsTable> {
  $$CourseConceptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => column,
  );

  $$CoursesTableAnnotationComposer get courseId {
    final $$CoursesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courseId,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableAnnotationComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConceptsTableAnnotationComposer get conceptId {
    final $$ConceptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableAnnotationComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CourseConceptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CourseConceptsTable,
          CourseConceptRow,
          $$CourseConceptsTableFilterComposer,
          $$CourseConceptsTableOrderingComposer,
          $$CourseConceptsTableAnnotationComposer,
          $$CourseConceptsTableCreateCompanionBuilder,
          $$CourseConceptsTableUpdateCompanionBuilder,
          (CourseConceptRow, $$CourseConceptsTableReferences),
          CourseConceptRow,
          PrefetchHooks Function({bool courseId, bool conceptId})
        > {
  $$CourseConceptsTableTableManager(
    _$AppDatabase db,
    $CourseConceptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CourseConceptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CourseConceptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CourseConceptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> courseId = const Value.absent(),
                Value<String> conceptId = const Value.absent(),
                Value<double> importance = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CourseConceptsCompanion(
                courseId: courseId,
                conceptId: conceptId,
                importance: importance,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String courseId,
                required String conceptId,
                Value<double> importance = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CourseConceptsCompanion.insert(
                courseId: courseId,
                conceptId: conceptId,
                importance: importance,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CourseConceptsTable, CourseConceptRow>(table),
                  $$CourseConceptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({courseId = false, conceptId = false}) {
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
                    if (courseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.courseId,
                        referencedTable: $$CourseConceptsTableReferences
                            ._courseIdTable(db),
                        referencedColumn: $$CourseConceptsTableReferences
                            ._courseIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (conceptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.conceptId,
                        referencedTable: $$CourseConceptsTableReferences
                            ._conceptIdTable(db),
                        referencedColumn: $$CourseConceptsTableReferences
                            ._conceptIdTable(db)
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

typedef $$CourseConceptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CourseConceptsTable,
      CourseConceptRow,
      $$CourseConceptsTableFilterComposer,
      $$CourseConceptsTableOrderingComposer,
      $$CourseConceptsTableAnnotationComposer,
      $$CourseConceptsTableCreateCompanionBuilder,
      $$CourseConceptsTableUpdateCompanionBuilder,
      (CourseConceptRow, $$CourseConceptsTableReferences),
      CourseConceptRow,
      PrefetchHooks Function({bool courseId, bool conceptId})
    >;
typedef $$SourcesTableCreateCompanionBuilder = SourcesCompanion Function({
  required String id,
  required SourceType type,
  Value<String?> localPath,
  Value<String?> rawText,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$SourcesTableUpdateCompanionBuilder = SourcesCompanion Function({
  Value<String> id,
  Value<SourceType> type,
  Value<String?> localPath,
  Value<String?> rawText,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$SourcesTableReferences
    extends BaseReferences<_$AppDatabase, $SourcesTable, SourceRow> {
  $$SourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EvidenceLinksTable, List<EvidenceLinkRow>>
  _evidenceLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.evidenceLinks,
    aliasName: 'sources__id__evidence_links__source_id',
  );

  $$EvidenceLinksTableProcessedTableManager get evidenceLinksRefs {
    final manager = $$EvidenceLinksTableTableManager(
      $_db,
      $_db.evidenceLinks,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_evidenceLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GalleryItemsTable, List<GalleryItemRow>>
  _galleryItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.galleryItems,
    aliasName: 'sources__id__gallery_items__source_id',
  );

  $$GalleryItemsTableProcessedTableManager get galleryItemsRefs {
    final manager = $$GalleryItemsTableTableManager(
      $_db,
      $_db.galleryItems,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_galleryItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SourcesTableFilterComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<SourceType, SourceType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> evidenceLinksRefs(
    Expression<bool> Function($$EvidenceLinksTableFilterComposer f) f,
  ) {
    final $$EvidenceLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evidenceLinks,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvidenceLinksTableFilterComposer(
            $db: $db,
            $table: $db.evidenceLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> galleryItemsRefs(
    Expression<bool> Function($$GalleryItemsTableFilterComposer f) f,
  ) {
    final $$GalleryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.galleryItems,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GalleryItemsTableFilterComposer(
            $db: $db,
            $table: $db.galleryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableOrderingComposer({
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

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SourceType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> evidenceLinksRefs<T extends Object>(
    Expression<T> Function($$EvidenceLinksTableAnnotationComposer a) f,
  ) {
    final $$EvidenceLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evidenceLinks,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvidenceLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.evidenceLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> galleryItemsRefs<T extends Object>(
    Expression<T> Function($$GalleryItemsTableAnnotationComposer a) f,
  ) {
    final $$GalleryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.galleryItems,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GalleryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.galleryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SourcesTable,
          SourceRow,
          $$SourcesTableFilterComposer,
          $$SourcesTableOrderingComposer,
          $$SourcesTableAnnotationComposer,
          $$SourcesTableCreateCompanionBuilder,
          $$SourcesTableUpdateCompanionBuilder,
          (SourceRow, $$SourcesTableReferences),
          SourceRow,
          PrefetchHooks Function({
            bool evidenceLinksRefs,
            bool galleryItemsRefs,
          })
        > {
  $$SourcesTableTableManager(_$AppDatabase db, $SourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<SourceType> type = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<String?> rawText = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion(
                id: id,
                type: type,
                localPath: localPath,
                rawText: rawText,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required SourceType type,
                Value<String?> localPath = const Value.absent(),
                Value<String?> rawText = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion.insert(
                id: id,
                type: type,
                localPath: localPath,
                rawText: rawText,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourcesTable, SourceRow>(table),
                  $$SourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({evidenceLinksRefs = false, galleryItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (evidenceLinksRefs) db.evidenceLinks,
                    if (galleryItemsRefs) db.galleryItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (evidenceLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          EvidenceLinkRow,
                          $EvidenceLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._evidenceLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).evidenceLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (galleryItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          GalleryItemRow,
                          $GalleryItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._galleryItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).galleryItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SourcesTable,
      SourceRow,
      $$SourcesTableFilterComposer,
      $$SourcesTableOrderingComposer,
      $$SourcesTableAnnotationComposer,
      $$SourcesTableCreateCompanionBuilder,
      $$SourcesTableUpdateCompanionBuilder,
      (SourceRow, $$SourcesTableReferences),
      SourceRow,
      PrefetchHooks Function({bool evidenceLinksRefs, bool galleryItemsRefs})
    >;
typedef $$EvidenceLinksTableCreateCompanionBuilder =
    EvidenceLinksCompanion Function({
      required String id,
      required String conceptId,
      required String sourceId,
      required String excerpt,
      Value<int> rowid,
    });
typedef $$EvidenceLinksTableUpdateCompanionBuilder =
    EvidenceLinksCompanion Function({
      Value<String> id,
      Value<String> conceptId,
      Value<String> sourceId,
      Value<String> excerpt,
      Value<int> rowid,
    });

final class $$EvidenceLinksTableReferences
    extends
        BaseReferences<_$AppDatabase, $EvidenceLinksTable, EvidenceLinkRow> {
  $$EvidenceLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ConceptsTable _conceptIdTable(_$AppDatabase db) =>
      db.concepts.createAlias('evidence_links__concept_id__concepts__id');

  $$ConceptsTableProcessedTableManager get conceptId {
    final $_column = $_itemColumn<String>('concept_id')!;

    final manager = $$ConceptsTableTableManager(
      $_db,
      $_db.concepts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conceptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('evidence_links__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EvidenceLinksTableFilterComposer
    extends Composer<_$AppDatabase, $EvidenceLinksTable> {
  $$EvidenceLinksTableFilterComposer({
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

  ColumnFilters<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConceptsTableFilterComposer get conceptId {
    final $$ConceptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableFilterComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvidenceLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $EvidenceLinksTable> {
  $$EvidenceLinksTableOrderingComposer({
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

  ColumnOrderings<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConceptsTableOrderingComposer get conceptId {
    final $$ConceptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableOrderingComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvidenceLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $EvidenceLinksTable> {
  $$EvidenceLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get excerpt =>
      $composableBuilder(column: $table.excerpt, builder: (column) => column);

  $$ConceptsTableAnnotationComposer get conceptId {
    final $$ConceptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableAnnotationComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvidenceLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EvidenceLinksTable,
          EvidenceLinkRow,
          $$EvidenceLinksTableFilterComposer,
          $$EvidenceLinksTableOrderingComposer,
          $$EvidenceLinksTableAnnotationComposer,
          $$EvidenceLinksTableCreateCompanionBuilder,
          $$EvidenceLinksTableUpdateCompanionBuilder,
          (EvidenceLinkRow, $$EvidenceLinksTableReferences),
          EvidenceLinkRow,
          PrefetchHooks Function({bool conceptId, bool sourceId})
        > {
  $$EvidenceLinksTableTableManager(_$AppDatabase db, $EvidenceLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EvidenceLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EvidenceLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EvidenceLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conceptId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> excerpt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EvidenceLinksCompanion(
                id: id,
                conceptId: conceptId,
                sourceId: sourceId,
                excerpt: excerpt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conceptId,
                required String sourceId,
                required String excerpt,
                Value<int> rowid = const Value.absent(),
              }) => EvidenceLinksCompanion.insert(
                id: id,
                conceptId: conceptId,
                sourceId: sourceId,
                excerpt: excerpt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EvidenceLinksTable, EvidenceLinkRow>(table),
                  $$EvidenceLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({conceptId = false, sourceId = false}) {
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
                    if (conceptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.conceptId,
                        referencedTable: $$EvidenceLinksTableReferences
                            ._conceptIdTable(db),
                        referencedColumn: $$EvidenceLinksTableReferences
                            ._conceptIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$EvidenceLinksTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$EvidenceLinksTableReferences
                            ._sourceIdTable(db)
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

typedef $$EvidenceLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EvidenceLinksTable,
      EvidenceLinkRow,
      $$EvidenceLinksTableFilterComposer,
      $$EvidenceLinksTableOrderingComposer,
      $$EvidenceLinksTableAnnotationComposer,
      $$EvidenceLinksTableCreateCompanionBuilder,
      $$EvidenceLinksTableUpdateCompanionBuilder,
      (EvidenceLinkRow, $$EvidenceLinksTableReferences),
      EvidenceLinkRow,
      PrefetchHooks Function({bool conceptId, bool sourceId})
    >;
typedef $$ConceptEdgesTableCreateCompanionBuilder =
    ConceptEdgesCompanion Function({
      required String id,
      required String fromConceptId,
      required String toConceptId,
      required EdgeType type,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ConceptEdgesTableUpdateCompanionBuilder =
    ConceptEdgesCompanion Function({
      Value<String> id,
      Value<String> fromConceptId,
      Value<String> toConceptId,
      Value<EdgeType> type,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ConceptEdgesTableReferences
    extends BaseReferences<_$AppDatabase, $ConceptEdgesTable, ConceptEdgeRow> {
  $$ConceptEdgesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConceptsTable _fromConceptIdTable(_$AppDatabase db) =>
      db.concepts.createAlias('concept_edges__from_concept_id__concepts__id');

  $$ConceptsTableProcessedTableManager get fromConceptId {
    final $_column = $_itemColumn<String>('from_concept_id')!;

    final manager = $$ConceptsTableTableManager(
      $_db,
      $_db.concepts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fromConceptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ConceptsTable _toConceptIdTable(_$AppDatabase db) =>
      db.concepts.createAlias('concept_edges__to_concept_id__concepts__id');

  $$ConceptsTableProcessedTableManager get toConceptId {
    final $_column = $_itemColumn<String>('to_concept_id')!;

    final manager = $$ConceptsTableTableManager(
      $_db,
      $_db.concepts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toConceptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ConceptEdgesTableFilterComposer
    extends Composer<_$AppDatabase, $ConceptEdgesTable> {
  $$ConceptEdgesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<EdgeType, EdgeType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConceptsTableFilterComposer get fromConceptId {
    final $$ConceptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromConceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableFilterComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConceptsTableFilterComposer get toConceptId {
    final $$ConceptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toConceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableFilterComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConceptEdgesTableOrderingComposer
    extends Composer<_$AppDatabase, $ConceptEdgesTable> {
  $$ConceptEdgesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConceptsTableOrderingComposer get fromConceptId {
    final $$ConceptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromConceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableOrderingComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConceptsTableOrderingComposer get toConceptId {
    final $$ConceptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toConceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableOrderingComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConceptEdgesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConceptEdgesTable> {
  $$ConceptEdgesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EdgeType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ConceptsTableAnnotationComposer get fromConceptId {
    final $$ConceptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromConceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableAnnotationComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConceptsTableAnnotationComposer get toConceptId {
    final $$ConceptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toConceptId,
      referencedTable: $db.concepts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConceptsTableAnnotationComposer(
            $db: $db,
            $table: $db.concepts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConceptEdgesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConceptEdgesTable,
          ConceptEdgeRow,
          $$ConceptEdgesTableFilterComposer,
          $$ConceptEdgesTableOrderingComposer,
          $$ConceptEdgesTableAnnotationComposer,
          $$ConceptEdgesTableCreateCompanionBuilder,
          $$ConceptEdgesTableUpdateCompanionBuilder,
          (ConceptEdgeRow, $$ConceptEdgesTableReferences),
          ConceptEdgeRow,
          PrefetchHooks Function({bool fromConceptId, bool toConceptId})
        > {
  $$ConceptEdgesTableTableManager(_$AppDatabase db, $ConceptEdgesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConceptEdgesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConceptEdgesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConceptEdgesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fromConceptId = const Value.absent(),
                Value<String> toConceptId = const Value.absent(),
                Value<EdgeType> type = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConceptEdgesCompanion(
                id: id,
                fromConceptId: fromConceptId,
                toConceptId: toConceptId,
                type: type,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fromConceptId,
                required String toConceptId,
                required EdgeType type,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ConceptEdgesCompanion.insert(
                id: id,
                fromConceptId: fromConceptId,
                toConceptId: toConceptId,
                type: type,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConceptEdgesTable, ConceptEdgeRow>(table),
                  $$ConceptEdgesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({fromConceptId = false, toConceptId = false}) {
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
                        if (fromConceptId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fromConceptId,
                            referencedTable: $$ConceptEdgesTableReferences
                                ._fromConceptIdTable(db),
                            referencedColumn: $$ConceptEdgesTableReferences
                                ._fromConceptIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (toConceptId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.toConceptId,
                            referencedTable: $$ConceptEdgesTableReferences
                                ._toConceptIdTable(db),
                            referencedColumn: $$ConceptEdgesTableReferences
                                ._toConceptIdTable(db)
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

typedef $$ConceptEdgesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConceptEdgesTable,
      ConceptEdgeRow,
      $$ConceptEdgesTableFilterComposer,
      $$ConceptEdgesTableOrderingComposer,
      $$ConceptEdgesTableAnnotationComposer,
      $$ConceptEdgesTableCreateCompanionBuilder,
      $$ConceptEdgesTableUpdateCompanionBuilder,
      (ConceptEdgeRow, $$ConceptEdgesTableReferences),
      ConceptEdgeRow,
      PrefetchHooks Function({bool fromConceptId, bool toConceptId})
    >;
typedef $$ScheduleStatesTableCreateCompanionBuilder =
    ScheduleStatesCompanion Function({
      required String reviewItemId,
      required int box,
      required DateTime dueAt,
      Value<DateTime?> lastReviewedAt,
      Value<int> lapses,
      required String algoVersion,
      Value<bool> flagged,
      Value<int> rowid,
    });
typedef $$ScheduleStatesTableUpdateCompanionBuilder =
    ScheduleStatesCompanion Function({
      Value<String> reviewItemId,
      Value<int> box,
      Value<DateTime> dueAt,
      Value<DateTime?> lastReviewedAt,
      Value<int> lapses,
      Value<String> algoVersion,
      Value<bool> flagged,
      Value<int> rowid,
    });

final class $$ScheduleStatesTableReferences
    extends
        BaseReferences<_$AppDatabase, $ScheduleStatesTable, ScheduleStateRow> {
  $$ScheduleStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ReviewItemsTable _reviewItemIdTable(_$AppDatabase db) => db
      .reviewItems
      .createAlias('schedule_state__review_item_id__review_items__id');

  $$ReviewItemsTableProcessedTableManager get reviewItemId {
    final $_column = $_itemColumn<String>('review_item_id')!;

    final manager = $$ReviewItemsTableTableManager(
      $_db,
      $_db.reviewItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reviewItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScheduleStatesTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleStatesTable> {
  $$ScheduleStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get box => $composableBuilder(
    column: $table.box,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get algoVersion => $composableBuilder(
    column: $table.algoVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get flagged => $composableBuilder(
    column: $table.flagged,
    builder: (column) => ColumnFilters(column),
  );

  $$ReviewItemsTableFilterComposer get reviewItemId {
    final $$ReviewItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reviewItemId,
      referencedTable: $db.reviewItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewItemsTableFilterComposer(
            $db: $db,
            $table: $db.reviewItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleStatesTable> {
  $$ScheduleStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get box => $composableBuilder(
    column: $table.box,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get algoVersion => $composableBuilder(
    column: $table.algoVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get flagged => $composableBuilder(
    column: $table.flagged,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReviewItemsTableOrderingComposer get reviewItemId {
    final $$ReviewItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reviewItemId,
      referencedTable: $db.reviewItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewItemsTableOrderingComposer(
            $db: $db,
            $table: $db.reviewItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleStatesTable> {
  $$ScheduleStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get box =>
      $composableBuilder(column: $table.box, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<String> get algoVersion => $composableBuilder(
    column: $table.algoVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get flagged =>
      $composableBuilder(column: $table.flagged, builder: (column) => column);

  $$ReviewItemsTableAnnotationComposer get reviewItemId {
    final $$ReviewItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reviewItemId,
      referencedTable: $db.reviewItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleStatesTable,
          ScheduleStateRow,
          $$ScheduleStatesTableFilterComposer,
          $$ScheduleStatesTableOrderingComposer,
          $$ScheduleStatesTableAnnotationComposer,
          $$ScheduleStatesTableCreateCompanionBuilder,
          $$ScheduleStatesTableUpdateCompanionBuilder,
          (ScheduleStateRow, $$ScheduleStatesTableReferences),
          ScheduleStateRow,
          PrefetchHooks Function({bool reviewItemId})
        > {
  $$ScheduleStatesTableTableManager(
    _$AppDatabase db,
    $ScheduleStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScheduleStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> reviewItemId = const Value.absent(),
                Value<int> box = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<String> algoVersion = const Value.absent(),
                Value<bool> flagged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleStatesCompanion(
                reviewItemId: reviewItemId,
                box: box,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                lapses: lapses,
                algoVersion: algoVersion,
                flagged: flagged,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String reviewItemId,
                required int box,
                required DateTime dueAt,
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                required String algoVersion,
                Value<bool> flagged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleStatesCompanion.insert(
                reviewItemId: reviewItemId,
                box: box,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                lapses: lapses,
                algoVersion: algoVersion,
                flagged: flagged,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScheduleStatesTable, ScheduleStateRow>(table),
                  $$ScheduleStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reviewItemId = false}) {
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
                    if (reviewItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reviewItemId,
                        referencedTable: $$ScheduleStatesTableReferences
                            ._reviewItemIdTable(db),
                        referencedColumn: $$ScheduleStatesTableReferences
                            ._reviewItemIdTable(db)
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

typedef $$ScheduleStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleStatesTable,
      ScheduleStateRow,
      $$ScheduleStatesTableFilterComposer,
      $$ScheduleStatesTableOrderingComposer,
      $$ScheduleStatesTableAnnotationComposer,
      $$ScheduleStatesTableCreateCompanionBuilder,
      $$ScheduleStatesTableUpdateCompanionBuilder,
      (ScheduleStateRow, $$ScheduleStatesTableReferences),
      ScheduleStateRow,
      PrefetchHooks Function({bool reviewItemId})
    >;
typedef $$AppSettingsEntriesTableCreateCompanionBuilder =
    AppSettingsEntriesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsEntriesTableUpdateCompanionBuilder =
    AppSettingsEntriesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsEntriesTable> {
  $$AppSettingsEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsEntriesTable,
          SettingRow,
          $$AppSettingsEntriesTableFilterComposer,
          $$AppSettingsEntriesTableOrderingComposer,
          $$AppSettingsEntriesTableAnnotationComposer,
          $$AppSettingsEntriesTableCreateCompanionBuilder,
          $$AppSettingsEntriesTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsEntriesTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsEntriesTableTableManager(
    _$AppDatabase db,
    $AppSettingsEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsEntriesCompanion(
                key: key,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsEntriesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsEntriesTable, SettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsEntriesTable,
                    SettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsEntriesTable,
      SettingRow,
      $$AppSettingsEntriesTableFilterComposer,
      $$AppSettingsEntriesTableOrderingComposer,
      $$AppSettingsEntriesTableAnnotationComposer,
      $$AppSettingsEntriesTableCreateCompanionBuilder,
      $$AppSettingsEntriesTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsEntriesTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$GalleryItemsTableCreateCompanionBuilder =
    GalleryItemsCompanion Function({
      required String assetId,
      required DateTime seenAt,
      required String verdict,
      Value<bool> isScreenshot,
      Value<String> reason,
      Value<String?> courseId,
      Value<String?> sourceId,
      Value<String?> pendingJson,
      Value<String?> createdConceptIds,
      Value<String?> linkedConceptIds,
      Value<int> rowid,
    });
typedef $$GalleryItemsTableUpdateCompanionBuilder =
    GalleryItemsCompanion Function({
      Value<String> assetId,
      Value<DateTime> seenAt,
      Value<String> verdict,
      Value<bool> isScreenshot,
      Value<String> reason,
      Value<String?> courseId,
      Value<String?> sourceId,
      Value<String?> pendingJson,
      Value<String?> createdConceptIds,
      Value<String?> linkedConceptIds,
      Value<int> rowid,
    });

final class $$GalleryItemsTableReferences
    extends BaseReferences<_$AppDatabase, $GalleryItemsTable, GalleryItemRow> {
  $$GalleryItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CoursesTable _courseIdTable(_$AppDatabase db) =>
      db.courses.createAlias('gallery_items__course_id__courses__id');

  $$CoursesTableProcessedTableManager? get courseId {
    final $_column = $_itemColumn<String>('course_id');
    if ($_column == null) return null;
    final manager = $$CoursesTableTableManager(
      $_db,
      $_db.courses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_courseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('gallery_items__source_id__sources__id');

  $$SourcesTableProcessedTableManager? get sourceId {
    final $_column = $_itemColumn<String>('source_id');
    if ($_column == null) return null;
    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GalleryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $GalleryItemsTable> {
  $$GalleryItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verdict => $composableBuilder(
    column: $table.verdict,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isScreenshot => $composableBuilder(
    column: $table.isScreenshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendingJson => $composableBuilder(
    column: $table.pendingJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdConceptIds => $composableBuilder(
    column: $table.createdConceptIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedConceptIds => $composableBuilder(
    column: $table.linkedConceptIds,
    builder: (column) => ColumnFilters(column),
  );

  $$CoursesTableFilterComposer get courseId {
    final $$CoursesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courseId,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableFilterComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GalleryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $GalleryItemsTable> {
  $$GalleryItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verdict => $composableBuilder(
    column: $table.verdict,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isScreenshot => $composableBuilder(
    column: $table.isScreenshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendingJson => $composableBuilder(
    column: $table.pendingJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdConceptIds => $composableBuilder(
    column: $table.createdConceptIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedConceptIds => $composableBuilder(
    column: $table.linkedConceptIds,
    builder: (column) => ColumnOrderings(column),
  );

  $$CoursesTableOrderingComposer get courseId {
    final $$CoursesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courseId,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableOrderingComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GalleryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GalleryItemsTable> {
  $$GalleryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<DateTime> get seenAt =>
      $composableBuilder(column: $table.seenAt, builder: (column) => column);

  GeneratedColumn<String> get verdict =>
      $composableBuilder(column: $table.verdict, builder: (column) => column);

  GeneratedColumn<bool> get isScreenshot => $composableBuilder(
    column: $table.isScreenshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get pendingJson => $composableBuilder(
    column: $table.pendingJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdConceptIds => $composableBuilder(
    column: $table.createdConceptIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedConceptIds => $composableBuilder(
    column: $table.linkedConceptIds,
    builder: (column) => column,
  );

  $$CoursesTableAnnotationComposer get courseId {
    final $$CoursesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.courseId,
      referencedTable: $db.courses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoursesTableAnnotationComposer(
            $db: $db,
            $table: $db.courses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GalleryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GalleryItemsTable,
          GalleryItemRow,
          $$GalleryItemsTableFilterComposer,
          $$GalleryItemsTableOrderingComposer,
          $$GalleryItemsTableAnnotationComposer,
          $$GalleryItemsTableCreateCompanionBuilder,
          $$GalleryItemsTableUpdateCompanionBuilder,
          (GalleryItemRow, $$GalleryItemsTableReferences),
          GalleryItemRow,
          PrefetchHooks Function({bool courseId, bool sourceId})
        > {
  $$GalleryItemsTableTableManager(_$AppDatabase db, $GalleryItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GalleryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GalleryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GalleryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> assetId = const Value.absent(),
                Value<DateTime> seenAt = const Value.absent(),
                Value<String> verdict = const Value.absent(),
                Value<bool> isScreenshot = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> courseId = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String?> pendingJson = const Value.absent(),
                Value<String?> createdConceptIds = const Value.absent(),
                Value<String?> linkedConceptIds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GalleryItemsCompanion(
                assetId: assetId,
                seenAt: seenAt,
                verdict: verdict,
                isScreenshot: isScreenshot,
                reason: reason,
                courseId: courseId,
                sourceId: sourceId,
                pendingJson: pendingJson,
                createdConceptIds: createdConceptIds,
                linkedConceptIds: linkedConceptIds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String assetId,
                required DateTime seenAt,
                required String verdict,
                Value<bool> isScreenshot = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> courseId = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String?> pendingJson = const Value.absent(),
                Value<String?> createdConceptIds = const Value.absent(),
                Value<String?> linkedConceptIds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GalleryItemsCompanion.insert(
                assetId: assetId,
                seenAt: seenAt,
                verdict: verdict,
                isScreenshot: isScreenshot,
                reason: reason,
                courseId: courseId,
                sourceId: sourceId,
                pendingJson: pendingJson,
                createdConceptIds: createdConceptIds,
                linkedConceptIds: linkedConceptIds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GalleryItemsTable, GalleryItemRow>(table),
                  $$GalleryItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({courseId = false, sourceId = false}) {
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
                    if (courseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.courseId,
                        referencedTable: $$GalleryItemsTableReferences
                            ._courseIdTable(db),
                        referencedColumn: $$GalleryItemsTableReferences
                            ._courseIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$GalleryItemsTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$GalleryItemsTableReferences
                            ._sourceIdTable(db)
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

typedef $$GalleryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GalleryItemsTable,
      GalleryItemRow,
      $$GalleryItemsTableFilterComposer,
      $$GalleryItemsTableOrderingComposer,
      $$GalleryItemsTableAnnotationComposer,
      $$GalleryItemsTableCreateCompanionBuilder,
      $$GalleryItemsTableUpdateCompanionBuilder,
      (GalleryItemRow, $$GalleryItemsTableReferences),
      GalleryItemRow,
      PrefetchHooks Function({bool courseId, bool sourceId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ConceptsTableTableManager get concepts =>
      $$ConceptsTableTableManager(_db, _db.concepts);
  $$ReviewItemsTableTableManager get reviewItems =>
      $$ReviewItemsTableTableManager(_db, _db.reviewItems);
  $$ReviewEventsTableTableManager get reviewEvents =>
      $$ReviewEventsTableTableManager(_db, _db.reviewEvents);
  $$CoursesTableTableManager get courses =>
      $$CoursesTableTableManager(_db, _db.courses);
  $$CourseConceptsTableTableManager get courseConcepts =>
      $$CourseConceptsTableTableManager(_db, _db.courseConcepts);
  $$SourcesTableTableManager get sources =>
      $$SourcesTableTableManager(_db, _db.sources);
  $$EvidenceLinksTableTableManager get evidenceLinks =>
      $$EvidenceLinksTableTableManager(_db, _db.evidenceLinks);
  $$ConceptEdgesTableTableManager get conceptEdges =>
      $$ConceptEdgesTableTableManager(_db, _db.conceptEdges);
  $$ScheduleStatesTableTableManager get scheduleStates =>
      $$ScheduleStatesTableTableManager(_db, _db.scheduleStates);
  $$AppSettingsEntriesTableTableManager get appSettingsEntries =>
      $$AppSettingsEntriesTableTableManager(_db, _db.appSettingsEntries);
  $$GalleryItemsTableTableManager get galleryItems =>
      $$GalleryItemsTableTableManager(_db, _db.galleryItems);
}
