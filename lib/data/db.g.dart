// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $KvItemsTable extends KvItems with TableInfo<$KvItemsTable, KvItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KvItemsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'kv_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<KvItem> instance, {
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
  KvItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvItem(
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
  $KvItemsTable createAlias(String alias) {
    return $KvItemsTable(attachedDatabase, alias);
  }
}

class KvItem extends DataClass implements Insertable<KvItem> {
  final String key;
  final String value;
  const KvItem({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KvItemsCompanion toCompanion(bool nullToAbsent) {
    return KvItemsCompanion(key: Value(key), value: Value(value));
  }

  factory KvItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvItem(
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

  KvItem copyWith({String? key, String? value}) =>
      KvItem(key: key ?? this.key, value: value ?? this.value);
  KvItem copyWithCompanion(KvItemsCompanion data) {
    return KvItem(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KvItem(')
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
      (other is KvItem && other.key == this.key && other.value == this.value);
}

class KvItemsCompanion extends UpdateCompanion<KvItem> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KvItemsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KvItemsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KvItem> custom({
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

  KvItemsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return KvItemsCompanion(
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
    return (StringBuffer('KvItemsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AyahRowsTable extends AyahRows with TableInfo<$AyahRowsTable, AyahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learnedOnMeta = const VerificationMeta(
    'learnedOn',
  );
  @override
  late final GeneratedColumn<String> learnedOn = GeneratedColumn<String>(
    'learned_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<int> stage = GeneratedColumn<int>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<String> due = GeneratedColumn<String>(
    'due',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weakMeta = const VerificationMeta('weak');
  @override
  late final GeneratedColumn<bool> weak = GeneratedColumn<bool>(
    'weak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("weak" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _lastReviewMeta = const VerificationMeta(
    'lastReview',
  );
  @override
  late final GeneratedColumn<String> lastReview = GeneratedColumn<String>(
    'last_review',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  @override
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actionsMeta = const VerificationMeta(
    'actions',
  );
  @override
  late final GeneratedColumn<String> actions = GeneratedColumn<String>(
    'actions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _journalMeta = const VerificationMeta(
    'journal',
  );
  @override
  late final GeneratedColumn<String> journal = GeneratedColumn<String>(
    'journal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lessonMeta = const VerificationMeta('lesson');
  @override
  late final GeneratedColumn<String> lesson = GeneratedColumn<String>(
    'lesson',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    surah,
    ayah,
    learnedOn,
    stage,
    due,
    weak,
    lapses,
    lastReview,
    source,
    prayer,
    actions,
    journal,
    lesson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayah_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('learned_on')) {
      context.handle(
        _learnedOnMeta,
        learnedOn.isAcceptableOrUnknown(data['learned_on']!, _learnedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_learnedOnMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    } else if (isInserting) {
      context.missing(_dueMeta);
    }
    if (data.containsKey('weak')) {
      context.handle(
        _weakMeta,
        weak.isAcceptableOrUnknown(data['weak']!, _weakMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('last_review')) {
      context.handle(
        _lastReviewMeta,
        lastReview.isAcceptableOrUnknown(data['last_review']!, _lastReviewMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    }
    if (data.containsKey('actions')) {
      context.handle(
        _actionsMeta,
        actions.isAcceptableOrUnknown(data['actions']!, _actionsMeta),
      );
    }
    if (data.containsKey('journal')) {
      context.handle(
        _journalMeta,
        journal.isAcceptableOrUnknown(data['journal']!, _journalMeta),
      );
    }
    if (data.containsKey('lesson')) {
      context.handle(
        _lessonMeta,
        lesson.isAcceptableOrUnknown(data['lesson']!, _lessonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {surah, ayah};
  @override
  AyahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahRow(
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      learnedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learned_on'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stage'],
      )!,
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due'],
      )!,
      weak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}weak'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      lastReview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_review'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      ),
      actions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actions'],
      )!,
      journal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journal'],
      )!,
      lesson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson'],
      ),
    );
  }

  @override
  $AyahRowsTable createAlias(String alias) {
    return $AyahRowsTable(attachedDatabase, alias);
  }
}

class AyahRow extends DataClass implements Insertable<AyahRow> {
  final int surah;
  final int ayah;
  final String learnedOn;
  final int stage;
  final String due;
  final bool weak;
  final int lapses;
  final String? lastReview;
  final String source;
  final String? prayer;
  final String actions;
  final String journal;

  /// Scramble slips and seconds, fading ratings.
  final String? lesson;
  const AyahRow({
    required this.surah,
    required this.ayah,
    required this.learnedOn,
    required this.stage,
    required this.due,
    required this.weak,
    required this.lapses,
    this.lastReview,
    required this.source,
    this.prayer,
    required this.actions,
    required this.journal,
    this.lesson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['learned_on'] = Variable<String>(learnedOn);
    map['stage'] = Variable<int>(stage);
    map['due'] = Variable<String>(due);
    map['weak'] = Variable<bool>(weak);
    map['lapses'] = Variable<int>(lapses);
    if (!nullToAbsent || lastReview != null) {
      map['last_review'] = Variable<String>(lastReview);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || prayer != null) {
      map['prayer'] = Variable<String>(prayer);
    }
    map['actions'] = Variable<String>(actions);
    map['journal'] = Variable<String>(journal);
    if (!nullToAbsent || lesson != null) {
      map['lesson'] = Variable<String>(lesson);
    }
    return map;
  }

  AyahRowsCompanion toCompanion(bool nullToAbsent) {
    return AyahRowsCompanion(
      surah: Value(surah),
      ayah: Value(ayah),
      learnedOn: Value(learnedOn),
      stage: Value(stage),
      due: Value(due),
      weak: Value(weak),
      lapses: Value(lapses),
      lastReview: lastReview == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReview),
      source: Value(source),
      prayer: prayer == null && nullToAbsent
          ? const Value.absent()
          : Value(prayer),
      actions: Value(actions),
      journal: Value(journal),
      lesson: lesson == null && nullToAbsent
          ? const Value.absent()
          : Value(lesson),
    );
  }

  factory AyahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahRow(
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      learnedOn: serializer.fromJson<String>(json['learnedOn']),
      stage: serializer.fromJson<int>(json['stage']),
      due: serializer.fromJson<String>(json['due']),
      weak: serializer.fromJson<bool>(json['weak']),
      lapses: serializer.fromJson<int>(json['lapses']),
      lastReview: serializer.fromJson<String?>(json['lastReview']),
      source: serializer.fromJson<String>(json['source']),
      prayer: serializer.fromJson<String?>(json['prayer']),
      actions: serializer.fromJson<String>(json['actions']),
      journal: serializer.fromJson<String>(json['journal']),
      lesson: serializer.fromJson<String?>(json['lesson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'learnedOn': serializer.toJson<String>(learnedOn),
      'stage': serializer.toJson<int>(stage),
      'due': serializer.toJson<String>(due),
      'weak': serializer.toJson<bool>(weak),
      'lapses': serializer.toJson<int>(lapses),
      'lastReview': serializer.toJson<String?>(lastReview),
      'source': serializer.toJson<String>(source),
      'prayer': serializer.toJson<String?>(prayer),
      'actions': serializer.toJson<String>(actions),
      'journal': serializer.toJson<String>(journal),
      'lesson': serializer.toJson<String?>(lesson),
    };
  }

  AyahRow copyWith({
    int? surah,
    int? ayah,
    String? learnedOn,
    int? stage,
    String? due,
    bool? weak,
    int? lapses,
    Value<String?> lastReview = const Value.absent(),
    String? source,
    Value<String?> prayer = const Value.absent(),
    String? actions,
    String? journal,
    Value<String?> lesson = const Value.absent(),
  }) => AyahRow(
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    learnedOn: learnedOn ?? this.learnedOn,
    stage: stage ?? this.stage,
    due: due ?? this.due,
    weak: weak ?? this.weak,
    lapses: lapses ?? this.lapses,
    lastReview: lastReview.present ? lastReview.value : this.lastReview,
    source: source ?? this.source,
    prayer: prayer.present ? prayer.value : this.prayer,
    actions: actions ?? this.actions,
    journal: journal ?? this.journal,
    lesson: lesson.present ? lesson.value : this.lesson,
  );
  AyahRow copyWithCompanion(AyahRowsCompanion data) {
    return AyahRow(
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      learnedOn: data.learnedOn.present ? data.learnedOn.value : this.learnedOn,
      stage: data.stage.present ? data.stage.value : this.stage,
      due: data.due.present ? data.due.value : this.due,
      weak: data.weak.present ? data.weak.value : this.weak,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      lastReview: data.lastReview.present
          ? data.lastReview.value
          : this.lastReview,
      source: data.source.present ? data.source.value : this.source,
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
      actions: data.actions.present ? data.actions.value : this.actions,
      journal: data.journal.present ? data.journal.value : this.journal,
      lesson: data.lesson.present ? data.lesson.value : this.lesson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahRow(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('learnedOn: $learnedOn, ')
          ..write('stage: $stage, ')
          ..write('due: $due, ')
          ..write('weak: $weak, ')
          ..write('lapses: $lapses, ')
          ..write('lastReview: $lastReview, ')
          ..write('source: $source, ')
          ..write('prayer: $prayer, ')
          ..write('actions: $actions, ')
          ..write('journal: $journal, ')
          ..write('lesson: $lesson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    surah,
    ayah,
    learnedOn,
    stage,
    due,
    weak,
    lapses,
    lastReview,
    source,
    prayer,
    actions,
    journal,
    lesson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahRow &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.learnedOn == this.learnedOn &&
          other.stage == this.stage &&
          other.due == this.due &&
          other.weak == this.weak &&
          other.lapses == this.lapses &&
          other.lastReview == this.lastReview &&
          other.source == this.source &&
          other.prayer == this.prayer &&
          other.actions == this.actions &&
          other.journal == this.journal &&
          other.lesson == this.lesson);
}

class AyahRowsCompanion extends UpdateCompanion<AyahRow> {
  final Value<int> surah;
  final Value<int> ayah;
  final Value<String> learnedOn;
  final Value<int> stage;
  final Value<String> due;
  final Value<bool> weak;
  final Value<int> lapses;
  final Value<String?> lastReview;
  final Value<String> source;
  final Value<String?> prayer;
  final Value<String> actions;
  final Value<String> journal;
  final Value<String?> lesson;
  final Value<int> rowid;
  const AyahRowsCompanion({
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.learnedOn = const Value.absent(),
    this.stage = const Value.absent(),
    this.due = const Value.absent(),
    this.weak = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReview = const Value.absent(),
    this.source = const Value.absent(),
    this.prayer = const Value.absent(),
    this.actions = const Value.absent(),
    this.journal = const Value.absent(),
    this.lesson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AyahRowsCompanion.insert({
    required int surah,
    required int ayah,
    required String learnedOn,
    required int stage,
    required String due,
    this.weak = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReview = const Value.absent(),
    required String source,
    this.prayer = const Value.absent(),
    this.actions = const Value.absent(),
    this.journal = const Value.absent(),
    this.lesson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : surah = Value(surah),
       ayah = Value(ayah),
       learnedOn = Value(learnedOn),
       stage = Value(stage),
       due = Value(due),
       source = Value(source);
  static Insertable<AyahRow> custom({
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<String>? learnedOn,
    Expression<int>? stage,
    Expression<String>? due,
    Expression<bool>? weak,
    Expression<int>? lapses,
    Expression<String>? lastReview,
    Expression<String>? source,
    Expression<String>? prayer,
    Expression<String>? actions,
    Expression<String>? journal,
    Expression<String>? lesson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (learnedOn != null) 'learned_on': learnedOn,
      if (stage != null) 'stage': stage,
      if (due != null) 'due': due,
      if (weak != null) 'weak': weak,
      if (lapses != null) 'lapses': lapses,
      if (lastReview != null) 'last_review': lastReview,
      if (source != null) 'source': source,
      if (prayer != null) 'prayer': prayer,
      if (actions != null) 'actions': actions,
      if (journal != null) 'journal': journal,
      if (lesson != null) 'lesson': lesson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AyahRowsCompanion copyWith({
    Value<int>? surah,
    Value<int>? ayah,
    Value<String>? learnedOn,
    Value<int>? stage,
    Value<String>? due,
    Value<bool>? weak,
    Value<int>? lapses,
    Value<String?>? lastReview,
    Value<String>? source,
    Value<String?>? prayer,
    Value<String>? actions,
    Value<String>? journal,
    Value<String?>? lesson,
    Value<int>? rowid,
  }) {
    return AyahRowsCompanion(
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      learnedOn: learnedOn ?? this.learnedOn,
      stage: stage ?? this.stage,
      due: due ?? this.due,
      weak: weak ?? this.weak,
      lapses: lapses ?? this.lapses,
      lastReview: lastReview ?? this.lastReview,
      source: source ?? this.source,
      prayer: prayer ?? this.prayer,
      actions: actions ?? this.actions,
      journal: journal ?? this.journal,
      lesson: lesson ?? this.lesson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (learnedOn.present) {
      map['learned_on'] = Variable<String>(learnedOn.value);
    }
    if (stage.present) {
      map['stage'] = Variable<int>(stage.value);
    }
    if (due.present) {
      map['due'] = Variable<String>(due.value);
    }
    if (weak.present) {
      map['weak'] = Variable<bool>(weak.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (lastReview.present) {
      map['last_review'] = Variable<String>(lastReview.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (actions.present) {
      map['actions'] = Variable<String>(actions.value);
    }
    if (journal.present) {
      map['journal'] = Variable<String>(journal.value);
    }
    if (lesson.present) {
      map['lesson'] = Variable<String>(lesson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahRowsCompanion(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('learnedOn: $learnedOn, ')
          ..write('stage: $stage, ')
          ..write('due: $due, ')
          ..write('weak: $weak, ')
          ..write('lapses: $lapses, ')
          ..write('lastReview: $lastReview, ')
          ..write('source: $source, ')
          ..write('prayer: $prayer, ')
          ..write('actions: $actions, ')
          ..write('journal: $journal, ')
          ..write('lesson: $lesson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewRowsTable extends ReviewRows
    with TableInfo<$ReviewRowsTable, ReviewRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<String> rating = GeneratedColumn<String>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, surah, ayah, day, rating];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rating'],
      )!,
    );
  }

  @override
  $ReviewRowsTable createAlias(String alias) {
    return $ReviewRowsTable(attachedDatabase, alias);
  }
}

class ReviewRow extends DataClass implements Insertable<ReviewRow> {
  final int id;
  final int surah;
  final int ayah;
  final String day;
  final String rating;
  const ReviewRow({
    required this.id,
    required this.surah,
    required this.ayah,
    required this.day,
    required this.rating,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['day'] = Variable<String>(day);
    map['rating'] = Variable<String>(rating);
    return map;
  }

  ReviewRowsCompanion toCompanion(bool nullToAbsent) {
    return ReviewRowsCompanion(
      id: Value(id),
      surah: Value(surah),
      ayah: Value(ayah),
      day: Value(day),
      rating: Value(rating),
    );
  }

  factory ReviewRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewRow(
      id: serializer.fromJson<int>(json['id']),
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      day: serializer.fromJson<String>(json['day']),
      rating: serializer.fromJson<String>(json['rating']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'day': serializer.toJson<String>(day),
      'rating': serializer.toJson<String>(rating),
    };
  }

  ReviewRow copyWith({
    int? id,
    int? surah,
    int? ayah,
    String? day,
    String? rating,
  }) => ReviewRow(
    id: id ?? this.id,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    day: day ?? this.day,
    rating: rating ?? this.rating,
  );
  ReviewRow copyWithCompanion(ReviewRowsCompanion data) {
    return ReviewRow(
      id: data.id.present ? data.id.value : this.id,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      day: data.day.present ? data.day.value : this.day,
      rating: data.rating.present ? data.rating.value : this.rating,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewRow(')
          ..write('id: $id, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('day: $day, ')
          ..write('rating: $rating')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, surah, ayah, day, rating);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewRow &&
          other.id == this.id &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.day == this.day &&
          other.rating == this.rating);
}

class ReviewRowsCompanion extends UpdateCompanion<ReviewRow> {
  final Value<int> id;
  final Value<int> surah;
  final Value<int> ayah;
  final Value<String> day;
  final Value<String> rating;
  const ReviewRowsCompanion({
    this.id = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.day = const Value.absent(),
    this.rating = const Value.absent(),
  });
  ReviewRowsCompanion.insert({
    this.id = const Value.absent(),
    required int surah,
    required int ayah,
    required String day,
    required String rating,
  }) : surah = Value(surah),
       ayah = Value(ayah),
       day = Value(day),
       rating = Value(rating);
  static Insertable<ReviewRow> custom({
    Expression<int>? id,
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<String>? day,
    Expression<String>? rating,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (day != null) 'day': day,
      if (rating != null) 'rating': rating,
    });
  }

  ReviewRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? surah,
    Value<int>? ayah,
    Value<String>? day,
    Value<String>? rating,
  }) {
    return ReviewRowsCompanion(
      id: id ?? this.id,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      day: day ?? this.day,
      rating: rating ?? this.rating,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (rating.present) {
      map['rating'] = Variable<String>(rating.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewRowsCompanion(')
          ..write('id: $id, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('day: $day, ')
          ..write('rating: $rating')
          ..write(')'))
        .toString();
  }
}

class $DayRowsTable extends DayRows with TableInfo<$DayRowsTable, DayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonsMeta = const VerificationMeta(
    'lessons',
  );
  @override
  late final GeneratedColumn<int> lessons = GeneratedColumn<int>(
    'lessons',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reviewsMeta = const VerificationMeta(
    'reviews',
  );
  @override
  late final GeneratedColumn<int> reviews = GeneratedColumn<int>(
    'reviews',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pagesMeta = const VerificationMeta('pages');
  @override
  late final GeneratedColumn<int> pages = GeneratedColumn<int>(
    'pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ayahsMeta = const VerificationMeta('ayahs');
  @override
  late final GeneratedColumn<int> ayahs = GeneratedColumn<int>(
    'ayahs',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nurMeta = const VerificationMeta('nur');
  @override
  late final GeneratedColumn<int> nur = GeneratedColumn<int>(
    'nur',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _excusedMeta = const VerificationMeta(
    'excused',
  );
  @override
  late final GeneratedColumn<bool> excused = GeneratedColumn<bool>(
    'excused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("excused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    lessons,
    reviews,
    pages,
    ayahs,
    nur,
    excused,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('lessons')) {
      context.handle(
        _lessonsMeta,
        lessons.isAcceptableOrUnknown(data['lessons']!, _lessonsMeta),
      );
    }
    if (data.containsKey('reviews')) {
      context.handle(
        _reviewsMeta,
        reviews.isAcceptableOrUnknown(data['reviews']!, _reviewsMeta),
      );
    }
    if (data.containsKey('pages')) {
      context.handle(
        _pagesMeta,
        pages.isAcceptableOrUnknown(data['pages']!, _pagesMeta),
      );
    }
    if (data.containsKey('ayahs')) {
      context.handle(
        _ayahsMeta,
        ayahs.isAcceptableOrUnknown(data['ayahs']!, _ayahsMeta),
      );
    }
    if (data.containsKey('nur')) {
      context.handle(
        _nurMeta,
        nur.isAcceptableOrUnknown(data['nur']!, _nurMeta),
      );
    }
    if (data.containsKey('excused')) {
      context.handle(
        _excusedMeta,
        excused.isAcceptableOrUnknown(data['excused']!, _excusedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  DayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      lessons: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lessons'],
      )!,
      reviews: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviews'],
      )!,
      pages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages'],
      )!,
      ayahs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayahs'],
      )!,
      nur: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nur'],
      )!,
      excused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}excused'],
      )!,
    );
  }

  @override
  $DayRowsTable createAlias(String alias) {
    return $DayRowsTable(attachedDatabase, alias);
  }
}

class DayRow extends DataClass implements Insertable<DayRow> {
  final String day;
  final int lessons;
  final int reviews;
  final int pages;

  /// Ayahs read one by one in the reader (version 4).
  final int ayahs;
  final int nur;
  final bool excused;
  const DayRow({
    required this.day,
    required this.lessons,
    required this.reviews,
    required this.pages,
    required this.ayahs,
    required this.nur,
    required this.excused,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['lessons'] = Variable<int>(lessons);
    map['reviews'] = Variable<int>(reviews);
    map['pages'] = Variable<int>(pages);
    map['ayahs'] = Variable<int>(ayahs);
    map['nur'] = Variable<int>(nur);
    map['excused'] = Variable<bool>(excused);
    return map;
  }

  DayRowsCompanion toCompanion(bool nullToAbsent) {
    return DayRowsCompanion(
      day: Value(day),
      lessons: Value(lessons),
      reviews: Value(reviews),
      pages: Value(pages),
      ayahs: Value(ayahs),
      nur: Value(nur),
      excused: Value(excused),
    );
  }

  factory DayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayRow(
      day: serializer.fromJson<String>(json['day']),
      lessons: serializer.fromJson<int>(json['lessons']),
      reviews: serializer.fromJson<int>(json['reviews']),
      pages: serializer.fromJson<int>(json['pages']),
      ayahs: serializer.fromJson<int>(json['ayahs']),
      nur: serializer.fromJson<int>(json['nur']),
      excused: serializer.fromJson<bool>(json['excused']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'lessons': serializer.toJson<int>(lessons),
      'reviews': serializer.toJson<int>(reviews),
      'pages': serializer.toJson<int>(pages),
      'ayahs': serializer.toJson<int>(ayahs),
      'nur': serializer.toJson<int>(nur),
      'excused': serializer.toJson<bool>(excused),
    };
  }

  DayRow copyWith({
    String? day,
    int? lessons,
    int? reviews,
    int? pages,
    int? ayahs,
    int? nur,
    bool? excused,
  }) => DayRow(
    day: day ?? this.day,
    lessons: lessons ?? this.lessons,
    reviews: reviews ?? this.reviews,
    pages: pages ?? this.pages,
    ayahs: ayahs ?? this.ayahs,
    nur: nur ?? this.nur,
    excused: excused ?? this.excused,
  );
  DayRow copyWithCompanion(DayRowsCompanion data) {
    return DayRow(
      day: data.day.present ? data.day.value : this.day,
      lessons: data.lessons.present ? data.lessons.value : this.lessons,
      reviews: data.reviews.present ? data.reviews.value : this.reviews,
      pages: data.pages.present ? data.pages.value : this.pages,
      ayahs: data.ayahs.present ? data.ayahs.value : this.ayahs,
      nur: data.nur.present ? data.nur.value : this.nur,
      excused: data.excused.present ? data.excused.value : this.excused,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayRow(')
          ..write('day: $day, ')
          ..write('lessons: $lessons, ')
          ..write('reviews: $reviews, ')
          ..write('pages: $pages, ')
          ..write('ayahs: $ayahs, ')
          ..write('nur: $nur, ')
          ..write('excused: $excused')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(day, lessons, reviews, pages, ayahs, nur, excused);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayRow &&
          other.day == this.day &&
          other.lessons == this.lessons &&
          other.reviews == this.reviews &&
          other.pages == this.pages &&
          other.ayahs == this.ayahs &&
          other.nur == this.nur &&
          other.excused == this.excused);
}

class DayRowsCompanion extends UpdateCompanion<DayRow> {
  final Value<String> day;
  final Value<int> lessons;
  final Value<int> reviews;
  final Value<int> pages;
  final Value<int> ayahs;
  final Value<int> nur;
  final Value<bool> excused;
  final Value<int> rowid;
  const DayRowsCompanion({
    this.day = const Value.absent(),
    this.lessons = const Value.absent(),
    this.reviews = const Value.absent(),
    this.pages = const Value.absent(),
    this.ayahs = const Value.absent(),
    this.nur = const Value.absent(),
    this.excused = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayRowsCompanion.insert({
    required String day,
    this.lessons = const Value.absent(),
    this.reviews = const Value.absent(),
    this.pages = const Value.absent(),
    this.ayahs = const Value.absent(),
    this.nur = const Value.absent(),
    this.excused = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day);
  static Insertable<DayRow> custom({
    Expression<String>? day,
    Expression<int>? lessons,
    Expression<int>? reviews,
    Expression<int>? pages,
    Expression<int>? ayahs,
    Expression<int>? nur,
    Expression<bool>? excused,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (lessons != null) 'lessons': lessons,
      if (reviews != null) 'reviews': reviews,
      if (pages != null) 'pages': pages,
      if (ayahs != null) 'ayahs': ayahs,
      if (nur != null) 'nur': nur,
      if (excused != null) 'excused': excused,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayRowsCompanion copyWith({
    Value<String>? day,
    Value<int>? lessons,
    Value<int>? reviews,
    Value<int>? pages,
    Value<int>? ayahs,
    Value<int>? nur,
    Value<bool>? excused,
    Value<int>? rowid,
  }) {
    return DayRowsCompanion(
      day: day ?? this.day,
      lessons: lessons ?? this.lessons,
      reviews: reviews ?? this.reviews,
      pages: pages ?? this.pages,
      ayahs: ayahs ?? this.ayahs,
      nur: nur ?? this.nur,
      excused: excused ?? this.excused,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (lessons.present) {
      map['lessons'] = Variable<int>(lessons.value);
    }
    if (reviews.present) {
      map['reviews'] = Variable<int>(reviews.value);
    }
    if (pages.present) {
      map['pages'] = Variable<int>(pages.value);
    }
    if (ayahs.present) {
      map['ayahs'] = Variable<int>(ayahs.value);
    }
    if (nur.present) {
      map['nur'] = Variable<int>(nur.value);
    }
    if (excused.present) {
      map['excused'] = Variable<bool>(excused.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayRowsCompanion(')
          ..write('day: $day, ')
          ..write('lessons: $lessons, ')
          ..write('reviews: $reviews, ')
          ..write('pages: $pages, ')
          ..write('ayahs: $ayahs, ')
          ..write('nur: $nur, ')
          ..write('excused: $excused, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BadgeRowsTable extends BadgeRows
    with TableInfo<$BadgeRowsTable, BadgeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BadgeRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _badgeMeta = const VerificationMeta('badge');
  @override
  late final GeneratedColumn<String> badge = GeneratedColumn<String>(
    'badge',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [badge, day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'badge_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<BadgeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('badge')) {
      context.handle(
        _badgeMeta,
        badge.isAcceptableOrUnknown(data['badge']!, _badgeMeta),
      );
    } else if (isInserting) {
      context.missing(_badgeMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {badge};
  @override
  BadgeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BadgeRow(
      badge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}badge'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $BadgeRowsTable createAlias(String alias) {
    return $BadgeRowsTable(attachedDatabase, alias);
  }
}

class BadgeRow extends DataClass implements Insertable<BadgeRow> {
  final String badge;
  final String day;
  const BadgeRow({required this.badge, required this.day});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['badge'] = Variable<String>(badge);
    map['day'] = Variable<String>(day);
    return map;
  }

  BadgeRowsCompanion toCompanion(bool nullToAbsent) {
    return BadgeRowsCompanion(badge: Value(badge), day: Value(day));
  }

  factory BadgeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BadgeRow(
      badge: serializer.fromJson<String>(json['badge']),
      day: serializer.fromJson<String>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'badge': serializer.toJson<String>(badge),
      'day': serializer.toJson<String>(day),
    };
  }

  BadgeRow copyWith({String? badge, String? day}) =>
      BadgeRow(badge: badge ?? this.badge, day: day ?? this.day);
  BadgeRow copyWithCompanion(BadgeRowsCompanion data) {
    return BadgeRow(
      badge: data.badge.present ? data.badge.value : this.badge,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BadgeRow(')
          ..write('badge: $badge, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(badge, day);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BadgeRow && other.badge == this.badge && other.day == this.day);
}

class BadgeRowsCompanion extends UpdateCompanion<BadgeRow> {
  final Value<String> badge;
  final Value<String> day;
  final Value<int> rowid;
  const BadgeRowsCompanion({
    this.badge = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BadgeRowsCompanion.insert({
    required String badge,
    required String day,
    this.rowid = const Value.absent(),
  }) : badge = Value(badge),
       day = Value(day);
  static Insertable<BadgeRow> custom({
    Expression<String>? badge,
    Expression<String>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (badge != null) 'badge': badge,
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BadgeRowsCompanion copyWith({
    Value<String>? badge,
    Value<String>? day,
    Value<int>? rowid,
  }) {
    return BadgeRowsCompanion(
      badge: badge ?? this.badge,
      day: day ?? this.day,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (badge.present) {
      map['badge'] = Variable<String>(badge.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BadgeRowsCompanion(')
          ..write('badge: $badge, ')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TestRowsTable extends TestRows with TableInfo<$TestRowsTable, TestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TestRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<int> correct = GeneratedColumn<int>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skippedMeta = const VerificationMeta(
    'skipped',
  );
  @override
  late final GeneratedColumn<bool> skipped = GeneratedColumn<bool>(
    'skipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("skipped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surah,
    scope,
    day,
    correct,
    total,
    skipped,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'test_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TestRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('skipped')) {
      context.handle(
        _skippedMeta,
        skipped.isAcceptableOrUnknown(data['skipped']!, _skippedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TestRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      skipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}skipped'],
      )!,
    );
  }

  @override
  $TestRowsTable createAlias(String alias) {
    return $TestRowsTable(attachedDatabase, alias);
  }
}

class TestRow extends DataClass implements Insertable<TestRow> {
  final int id;
  final int surah;
  final String scope;
  final String day;
  final int correct;
  final int total;
  final bool skipped;
  const TestRow({
    required this.id,
    required this.surah,
    required this.scope,
    required this.day,
    required this.correct,
    required this.total,
    required this.skipped,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah'] = Variable<int>(surah);
    map['scope'] = Variable<String>(scope);
    map['day'] = Variable<String>(day);
    map['correct'] = Variable<int>(correct);
    map['total'] = Variable<int>(total);
    map['skipped'] = Variable<bool>(skipped);
    return map;
  }

  TestRowsCompanion toCompanion(bool nullToAbsent) {
    return TestRowsCompanion(
      id: Value(id),
      surah: Value(surah),
      scope: Value(scope),
      day: Value(day),
      correct: Value(correct),
      total: Value(total),
      skipped: Value(skipped),
    );
  }

  factory TestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TestRow(
      id: serializer.fromJson<int>(json['id']),
      surah: serializer.fromJson<int>(json['surah']),
      scope: serializer.fromJson<String>(json['scope']),
      day: serializer.fromJson<String>(json['day']),
      correct: serializer.fromJson<int>(json['correct']),
      total: serializer.fromJson<int>(json['total']),
      skipped: serializer.fromJson<bool>(json['skipped']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surah': serializer.toJson<int>(surah),
      'scope': serializer.toJson<String>(scope),
      'day': serializer.toJson<String>(day),
      'correct': serializer.toJson<int>(correct),
      'total': serializer.toJson<int>(total),
      'skipped': serializer.toJson<bool>(skipped),
    };
  }

  TestRow copyWith({
    int? id,
    int? surah,
    String? scope,
    String? day,
    int? correct,
    int? total,
    bool? skipped,
  }) => TestRow(
    id: id ?? this.id,
    surah: surah ?? this.surah,
    scope: scope ?? this.scope,
    day: day ?? this.day,
    correct: correct ?? this.correct,
    total: total ?? this.total,
    skipped: skipped ?? this.skipped,
  );
  TestRow copyWithCompanion(TestRowsCompanion data) {
    return TestRow(
      id: data.id.present ? data.id.value : this.id,
      surah: data.surah.present ? data.surah.value : this.surah,
      scope: data.scope.present ? data.scope.value : this.scope,
      day: data.day.present ? data.day.value : this.day,
      correct: data.correct.present ? data.correct.value : this.correct,
      total: data.total.present ? data.total.value : this.total,
      skipped: data.skipped.present ? data.skipped.value : this.skipped,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TestRow(')
          ..write('id: $id, ')
          ..write('surah: $surah, ')
          ..write('scope: $scope, ')
          ..write('day: $day, ')
          ..write('correct: $correct, ')
          ..write('total: $total, ')
          ..write('skipped: $skipped')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, surah, scope, day, correct, total, skipped);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TestRow &&
          other.id == this.id &&
          other.surah == this.surah &&
          other.scope == this.scope &&
          other.day == this.day &&
          other.correct == this.correct &&
          other.total == this.total &&
          other.skipped == this.skipped);
}

class TestRowsCompanion extends UpdateCompanion<TestRow> {
  final Value<int> id;
  final Value<int> surah;
  final Value<String> scope;
  final Value<String> day;
  final Value<int> correct;
  final Value<int> total;
  final Value<bool> skipped;
  const TestRowsCompanion({
    this.id = const Value.absent(),
    this.surah = const Value.absent(),
    this.scope = const Value.absent(),
    this.day = const Value.absent(),
    this.correct = const Value.absent(),
    this.total = const Value.absent(),
    this.skipped = const Value.absent(),
  });
  TestRowsCompanion.insert({
    this.id = const Value.absent(),
    required int surah,
    required String scope,
    required String day,
    required int correct,
    required int total,
    this.skipped = const Value.absent(),
  }) : surah = Value(surah),
       scope = Value(scope),
       day = Value(day),
       correct = Value(correct),
       total = Value(total);
  static Insertable<TestRow> custom({
    Expression<int>? id,
    Expression<int>? surah,
    Expression<String>? scope,
    Expression<String>? day,
    Expression<int>? correct,
    Expression<int>? total,
    Expression<bool>? skipped,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surah != null) 'surah': surah,
      if (scope != null) 'scope': scope,
      if (day != null) 'day': day,
      if (correct != null) 'correct': correct,
      if (total != null) 'total': total,
      if (skipped != null) 'skipped': skipped,
    });
  }

  TestRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? surah,
    Value<String>? scope,
    Value<String>? day,
    Value<int>? correct,
    Value<int>? total,
    Value<bool>? skipped,
  }) {
    return TestRowsCompanion(
      id: id ?? this.id,
      surah: surah ?? this.surah,
      scope: scope ?? this.scope,
      day: day ?? this.day,
      correct: correct ?? this.correct,
      total: total ?? this.total,
      skipped: skipped ?? this.skipped,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (correct.present) {
      map['correct'] = Variable<int>(correct.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (skipped.present) {
      map['skipped'] = Variable<bool>(skipped.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TestRowsCompanion(')
          ..write('id: $id, ')
          ..write('surah: $surah, ')
          ..write('scope: $scope, ')
          ..write('day: $day, ')
          ..write('correct: $correct, ')
          ..write('total: $total, ')
          ..write('skipped: $skipped')
          ..write(')'))
        .toString();
  }
}

class $DraftRowsTable extends DraftRows
    with TableInfo<$DraftRowsTable, DraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedMeta = const VerificationMeta(
    'updated',
  );
  @override
  late final GeneratedColumn<DateTime> updated = GeneratedColumn<DateTime>(
    'updated',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [surah, ayah, data, updated];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('updated')) {
      context.handle(
        _updatedMeta,
        updated.isAcceptableOrUnknown(data['updated']!, _updatedMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {surah, ayah};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
      updated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated'],
      )!,
    );
  }

  @override
  $DraftRowsTable createAlias(String alias) {
    return $DraftRowsTable(attachedDatabase, alias);
  }
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final int surah;
  final int ayah;
  final String data;
  final DateTime updated;
  const DraftRow({
    required this.surah,
    required this.ayah,
    required this.data,
    required this.updated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['data'] = Variable<String>(data);
    map['updated'] = Variable<DateTime>(updated);
    return map;
  }

  DraftRowsCompanion toCompanion(bool nullToAbsent) {
    return DraftRowsCompanion(
      surah: Value(surah),
      ayah: Value(ayah),
      data: Value(data),
      updated: Value(updated),
    );
  }

  factory DraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      data: serializer.fromJson<String>(json['data']),
      updated: serializer.fromJson<DateTime>(json['updated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'data': serializer.toJson<String>(data),
      'updated': serializer.toJson<DateTime>(updated),
    };
  }

  DraftRow copyWith({int? surah, int? ayah, String? data, DateTime? updated}) =>
      DraftRow(
        surah: surah ?? this.surah,
        ayah: ayah ?? this.ayah,
        data: data ?? this.data,
        updated: updated ?? this.updated,
      );
  DraftRow copyWithCompanion(DraftRowsCompanion data) {
    return DraftRow(
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      data: data.data.present ? data.data.value : this.data,
      updated: data.updated.present ? data.updated.value : this.updated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('data: $data, ')
          ..write('updated: $updated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(surah, ayah, data, updated);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.data == this.data &&
          other.updated == this.updated);
}

class DraftRowsCompanion extends UpdateCompanion<DraftRow> {
  final Value<int> surah;
  final Value<int> ayah;
  final Value<String> data;
  final Value<DateTime> updated;
  final Value<int> rowid;
  const DraftRowsCompanion({
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.data = const Value.absent(),
    this.updated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftRowsCompanion.insert({
    required int surah,
    required int ayah,
    required String data,
    required DateTime updated,
    this.rowid = const Value.absent(),
  }) : surah = Value(surah),
       ayah = Value(ayah),
       data = Value(data),
       updated = Value(updated);
  static Insertable<DraftRow> custom({
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<String>? data,
    Expression<DateTime>? updated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (data != null) 'data': data,
      if (updated != null) 'updated': updated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftRowsCompanion copyWith({
    Value<int>? surah,
    Value<int>? ayah,
    Value<String>? data,
    Value<DateTime>? updated,
    Value<int>? rowid,
  }) {
    return DraftRowsCompanion(
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      data: data ?? this.data,
      updated: updated ?? this.updated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (updated.present) {
      map['updated'] = Variable<DateTime>(updated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftRowsCompanion(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('data: $data, ')
          ..write('updated: $updated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MarkRowsTable extends MarkRows with TableInfo<$MarkRowsTable, MarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarkRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookmarkedMeta = const VerificationMeta(
    'bookmarked',
  );
  @override
  late final GeneratedColumn<bool> bookmarked = GeneratedColumn<bool>(
    'bookmarked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bookmarked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedMeta = const VerificationMeta(
    'updated',
  );
  @override
  late final GeneratedColumn<DateTime> updated = GeneratedColumn<DateTime>(
    'updated',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    surah,
    ayah,
    bookmarked,
    note,
    updated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mark_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('bookmarked')) {
      context.handle(
        _bookmarkedMeta,
        bookmarked.isAcceptableOrUnknown(data['bookmarked']!, _bookmarkedMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('updated')) {
      context.handle(
        _updatedMeta,
        updated.isAcceptableOrUnknown(data['updated']!, _updatedMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {surah, ayah};
  @override
  MarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarkRow(
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      bookmarked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bookmarked'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      updated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated'],
      )!,
    );
  }

  @override
  $MarkRowsTable createAlias(String alias) {
    return $MarkRowsTable(attachedDatabase, alias);
  }
}

class MarkRow extends DataClass implements Insertable<MarkRow> {
  final int surah;
  final int ayah;
  final bool bookmarked;
  final String note;
  final DateTime updated;
  const MarkRow({
    required this.surah,
    required this.ayah,
    required this.bookmarked,
    required this.note,
    required this.updated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['bookmarked'] = Variable<bool>(bookmarked);
    map['note'] = Variable<String>(note);
    map['updated'] = Variable<DateTime>(updated);
    return map;
  }

  MarkRowsCompanion toCompanion(bool nullToAbsent) {
    return MarkRowsCompanion(
      surah: Value(surah),
      ayah: Value(ayah),
      bookmarked: Value(bookmarked),
      note: Value(note),
      updated: Value(updated),
    );
  }

  factory MarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarkRow(
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      bookmarked: serializer.fromJson<bool>(json['bookmarked']),
      note: serializer.fromJson<String>(json['note']),
      updated: serializer.fromJson<DateTime>(json['updated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'bookmarked': serializer.toJson<bool>(bookmarked),
      'note': serializer.toJson<String>(note),
      'updated': serializer.toJson<DateTime>(updated),
    };
  }

  MarkRow copyWith({
    int? surah,
    int? ayah,
    bool? bookmarked,
    String? note,
    DateTime? updated,
  }) => MarkRow(
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    bookmarked: bookmarked ?? this.bookmarked,
    note: note ?? this.note,
    updated: updated ?? this.updated,
  );
  MarkRow copyWithCompanion(MarkRowsCompanion data) {
    return MarkRow(
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      bookmarked: data.bookmarked.present
          ? data.bookmarked.value
          : this.bookmarked,
      note: data.note.present ? data.note.value : this.note,
      updated: data.updated.present ? data.updated.value : this.updated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarkRow(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('bookmarked: $bookmarked, ')
          ..write('note: $note, ')
          ..write('updated: $updated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(surah, ayah, bookmarked, note, updated);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarkRow &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.bookmarked == this.bookmarked &&
          other.note == this.note &&
          other.updated == this.updated);
}

class MarkRowsCompanion extends UpdateCompanion<MarkRow> {
  final Value<int> surah;
  final Value<int> ayah;
  final Value<bool> bookmarked;
  final Value<String> note;
  final Value<DateTime> updated;
  final Value<int> rowid;
  const MarkRowsCompanion({
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.bookmarked = const Value.absent(),
    this.note = const Value.absent(),
    this.updated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MarkRowsCompanion.insert({
    required int surah,
    required int ayah,
    this.bookmarked = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime updated,
    this.rowid = const Value.absent(),
  }) : surah = Value(surah),
       ayah = Value(ayah),
       updated = Value(updated);
  static Insertable<MarkRow> custom({
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<bool>? bookmarked,
    Expression<String>? note,
    Expression<DateTime>? updated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (bookmarked != null) 'bookmarked': bookmarked,
      if (note != null) 'note': note,
      if (updated != null) 'updated': updated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MarkRowsCompanion copyWith({
    Value<int>? surah,
    Value<int>? ayah,
    Value<bool>? bookmarked,
    Value<String>? note,
    Value<DateTime>? updated,
    Value<int>? rowid,
  }) {
    return MarkRowsCompanion(
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      bookmarked: bookmarked ?? this.bookmarked,
      note: note ?? this.note,
      updated: updated ?? this.updated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (bookmarked.present) {
      map['bookmarked'] = Variable<bool>(bookmarked.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updated.present) {
      map['updated'] = Variable<DateTime>(updated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarkRowsCompanion(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('bookmarked: $bookmarked, ')
          ..write('note: $note, ')
          ..write('updated: $updated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BloomRowsTable extends BloomRows
    with TableInfo<$BloomRowsTable, BloomRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BloomRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [slot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bloom_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<BloomRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot};
  @override
  BloomRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BloomRow(
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      )!,
    );
  }

  @override
  $BloomRowsTable createAlias(String alias) {
    return $BloomRowsTable(attachedDatabase, alias);
  }
}

class BloomRow extends DataClass implements Insertable<BloomRow> {
  final String slot;
  const BloomRow({required this.slot});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<String>(slot);
    return map;
  }

  BloomRowsCompanion toCompanion(bool nullToAbsent) {
    return BloomRowsCompanion(slot: Value(slot));
  }

  factory BloomRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BloomRow(slot: serializer.fromJson<String>(json['slot']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'slot': serializer.toJson<String>(slot)};
  }

  BloomRow copyWith({String? slot}) => BloomRow(slot: slot ?? this.slot);
  BloomRow copyWithCompanion(BloomRowsCompanion data) {
    return BloomRow(slot: data.slot.present ? data.slot.value : this.slot);
  }

  @override
  String toString() {
    return (StringBuffer('BloomRow(')
          ..write('slot: $slot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => slot.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is BloomRow && other.slot == this.slot);
}

class BloomRowsCompanion extends UpdateCompanion<BloomRow> {
  final Value<String> slot;
  final Value<int> rowid;
  const BloomRowsCompanion({
    this.slot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BloomRowsCompanion.insert({
    required String slot,
    this.rowid = const Value.absent(),
  }) : slot = Value(slot);
  static Insertable<BloomRow> custom({
    Expression<String>? slot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BloomRowsCompanion copyWith({Value<String>? slot, Value<int>? rowid}) {
    return BloomRowsCompanion(
      slot: slot ?? this.slot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BloomRowsCompanion(')
          ..write('slot: $slot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrayerRowsTable extends PrayerRows
    with TableInfo<$PrayerRowsTable, PrayerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  @override
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, prayer];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrayerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    } else if (isInserting) {
      context.missing(_prayerMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, prayer};
  @override
  PrayerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      )!,
    );
  }

  @override
  $PrayerRowsTable createAlias(String alias) {
    return $PrayerRowsTable(attachedDatabase, alias);
  }
}

class PrayerRow extends DataClass implements Insertable<PrayerRow> {
  final String day;
  final String prayer;
  const PrayerRow({required this.day, required this.prayer});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['prayer'] = Variable<String>(prayer);
    return map;
  }

  PrayerRowsCompanion toCompanion(bool nullToAbsent) {
    return PrayerRowsCompanion(day: Value(day), prayer: Value(prayer));
  }

  factory PrayerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerRow(
      day: serializer.fromJson<String>(json['day']),
      prayer: serializer.fromJson<String>(json['prayer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'prayer': serializer.toJson<String>(prayer),
    };
  }

  PrayerRow copyWith({String? day, String? prayer}) =>
      PrayerRow(day: day ?? this.day, prayer: prayer ?? this.prayer);
  PrayerRow copyWithCompanion(PrayerRowsCompanion data) {
    return PrayerRow(
      day: data.day.present ? data.day.value : this.day,
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerRow(')
          ..write('day: $day, ')
          ..write('prayer: $prayer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, prayer);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerRow &&
          other.day == this.day &&
          other.prayer == this.prayer);
}

class PrayerRowsCompanion extends UpdateCompanion<PrayerRow> {
  final Value<String> day;
  final Value<String> prayer;
  final Value<int> rowid;
  const PrayerRowsCompanion({
    this.day = const Value.absent(),
    this.prayer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrayerRowsCompanion.insert({
    required String day,
    required String prayer,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       prayer = Value(prayer);
  static Insertable<PrayerRow> custom({
    Expression<String>? day,
    Expression<String>? prayer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (prayer != null) 'prayer': prayer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrayerRowsCompanion copyWith({
    Value<String>? day,
    Value<String>? prayer,
    Value<int>? rowid,
  }) {
    return PrayerRowsCompanion(
      day: day ?? this.day,
      prayer: prayer ?? this.prayer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerRowsCompanion(')
          ..write('day: $day, ')
          ..write('prayer: $prayer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DhikrRowsTable extends DhikrRows
    with TableInfo<$DhikrRowsTable, DhikrRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DhikrRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dhikrMeta = const VerificationMeta('dhikr');
  @override
  late final GeneratedColumn<String> dhikr = GeneratedColumn<String>(
    'dhikr',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, dhikr, count, target, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dhikr_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DhikrRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dhikr')) {
      context.handle(
        _dhikrMeta,
        dhikr.isAcceptableOrUnknown(data['dhikr']!, _dhikrMeta),
      );
    } else if (isInserting) {
      context.missing(_dhikrMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DhikrRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DhikrRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dhikr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dhikr'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $DhikrRowsTable createAlias(String alias) {
    return $DhikrRowsTable(attachedDatabase, alias);
  }
}

class DhikrRow extends DataClass implements Insertable<DhikrRow> {
  final int id;
  final String dhikr;
  final int count;
  final int target;
  final DateTime at;
  const DhikrRow({
    required this.id,
    required this.dhikr,
    required this.count,
    required this.target,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dhikr'] = Variable<String>(dhikr);
    map['count'] = Variable<int>(count);
    map['target'] = Variable<int>(target);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  DhikrRowsCompanion toCompanion(bool nullToAbsent) {
    return DhikrRowsCompanion(
      id: Value(id),
      dhikr: Value(dhikr),
      count: Value(count),
      target: Value(target),
      at: Value(at),
    );
  }

  factory DhikrRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DhikrRow(
      id: serializer.fromJson<int>(json['id']),
      dhikr: serializer.fromJson<String>(json['dhikr']),
      count: serializer.fromJson<int>(json['count']),
      target: serializer.fromJson<int>(json['target']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dhikr': serializer.toJson<String>(dhikr),
      'count': serializer.toJson<int>(count),
      'target': serializer.toJson<int>(target),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  DhikrRow copyWith({
    int? id,
    String? dhikr,
    int? count,
    int? target,
    DateTime? at,
  }) => DhikrRow(
    id: id ?? this.id,
    dhikr: dhikr ?? this.dhikr,
    count: count ?? this.count,
    target: target ?? this.target,
    at: at ?? this.at,
  );
  DhikrRow copyWithCompanion(DhikrRowsCompanion data) {
    return DhikrRow(
      id: data.id.present ? data.id.value : this.id,
      dhikr: data.dhikr.present ? data.dhikr.value : this.dhikr,
      count: data.count.present ? data.count.value : this.count,
      target: data.target.present ? data.target.value : this.target,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DhikrRow(')
          ..write('id: $id, ')
          ..write('dhikr: $dhikr, ')
          ..write('count: $count, ')
          ..write('target: $target, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dhikr, count, target, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DhikrRow &&
          other.id == this.id &&
          other.dhikr == this.dhikr &&
          other.count == this.count &&
          other.target == this.target &&
          other.at == this.at);
}

class DhikrRowsCompanion extends UpdateCompanion<DhikrRow> {
  final Value<int> id;
  final Value<String> dhikr;
  final Value<int> count;
  final Value<int> target;
  final Value<DateTime> at;
  const DhikrRowsCompanion({
    this.id = const Value.absent(),
    this.dhikr = const Value.absent(),
    this.count = const Value.absent(),
    this.target = const Value.absent(),
    this.at = const Value.absent(),
  });
  DhikrRowsCompanion.insert({
    this.id = const Value.absent(),
    required String dhikr,
    required int count,
    required int target,
    required DateTime at,
  }) : dhikr = Value(dhikr),
       count = Value(count),
       target = Value(target),
       at = Value(at);
  static Insertable<DhikrRow> custom({
    Expression<int>? id,
    Expression<String>? dhikr,
    Expression<int>? count,
    Expression<int>? target,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dhikr != null) 'dhikr': dhikr,
      if (count != null) 'count': count,
      if (target != null) 'target': target,
      if (at != null) 'at': at,
    });
  }

  DhikrRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? dhikr,
    Value<int>? count,
    Value<int>? target,
    Value<DateTime>? at,
  }) {
    return DhikrRowsCompanion(
      id: id ?? this.id,
      dhikr: dhikr ?? this.dhikr,
      count: count ?? this.count,
      target: target ?? this.target,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dhikr.present) {
      map['dhikr'] = Variable<String>(dhikr.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DhikrRowsCompanion(')
          ..write('id: $id, ')
          ..write('dhikr: $dhikr, ')
          ..write('count: $count, ')
          ..write('target: $target, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $CustomDhikrRowsTable extends CustomDhikrRows
    with TableInfo<$CustomDhikrRowsTable, CustomDhikrRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomDhikrRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, label];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_dhikr_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomDhikrRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomDhikrRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomDhikrRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
    );
  }

  @override
  $CustomDhikrRowsTable createAlias(String alias) {
    return $CustomDhikrRowsTable(attachedDatabase, alias);
  }
}

class CustomDhikrRow extends DataClass implements Insertable<CustomDhikrRow> {
  final int id;
  final String label;
  const CustomDhikrRow({required this.id, required this.label});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    return map;
  }

  CustomDhikrRowsCompanion toCompanion(bool nullToAbsent) {
    return CustomDhikrRowsCompanion(id: Value(id), label: Value(label));
  }

  factory CustomDhikrRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomDhikrRow(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
    };
  }

  CustomDhikrRow copyWith({int? id, String? label}) =>
      CustomDhikrRow(id: id ?? this.id, label: label ?? this.label);
  CustomDhikrRow copyWithCompanion(CustomDhikrRowsCompanion data) {
    return CustomDhikrRow(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomDhikrRow(')
          ..write('id: $id, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, label);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomDhikrRow &&
          other.id == this.id &&
          other.label == this.label);
}

class CustomDhikrRowsCompanion extends UpdateCompanion<CustomDhikrRow> {
  final Value<int> id;
  final Value<String> label;
  const CustomDhikrRowsCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
  });
  CustomDhikrRowsCompanion.insert({
    this.id = const Value.absent(),
    required String label,
  }) : label = Value(label);
  static Insertable<CustomDhikrRow> custom({
    Expression<int>? id,
    Expression<String>? label,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
    });
  }

  CustomDhikrRowsCompanion copyWith({Value<int>? id, Value<String>? label}) {
    return CustomDhikrRowsCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomDhikrRowsCompanion(')
          ..write('id: $id, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }
}

class $DuaFavouriteRowsTable extends DuaFavouriteRows
    with TableInfo<$DuaFavouriteRowsTable, DuaFavouriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DuaFavouriteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _duaIdMeta = const VerificationMeta('duaId');
  @override
  late final GeneratedColumn<String> duaId = GeneratedColumn<String>(
    'dua_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [duaId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dua_favourite_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuaFavouriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dua_id')) {
      context.handle(
        _duaIdMeta,
        duaId.isAcceptableOrUnknown(data['dua_id']!, _duaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_duaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {duaId};
  @override
  DuaFavouriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuaFavouriteRow(
      duaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dua_id'],
      )!,
    );
  }

  @override
  $DuaFavouriteRowsTable createAlias(String alias) {
    return $DuaFavouriteRowsTable(attachedDatabase, alias);
  }
}

class DuaFavouriteRow extends DataClass implements Insertable<DuaFavouriteRow> {
  final String duaId;
  const DuaFavouriteRow({required this.duaId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dua_id'] = Variable<String>(duaId);
    return map;
  }

  DuaFavouriteRowsCompanion toCompanion(bool nullToAbsent) {
    return DuaFavouriteRowsCompanion(duaId: Value(duaId));
  }

  factory DuaFavouriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuaFavouriteRow(duaId: serializer.fromJson<String>(json['duaId']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'duaId': serializer.toJson<String>(duaId)};
  }

  DuaFavouriteRow copyWith({String? duaId}) =>
      DuaFavouriteRow(duaId: duaId ?? this.duaId);
  DuaFavouriteRow copyWithCompanion(DuaFavouriteRowsCompanion data) {
    return DuaFavouriteRow(
      duaId: data.duaId.present ? data.duaId.value : this.duaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuaFavouriteRow(')
          ..write('duaId: $duaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => duaId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuaFavouriteRow && other.duaId == this.duaId);
}

class DuaFavouriteRowsCompanion extends UpdateCompanion<DuaFavouriteRow> {
  final Value<String> duaId;
  final Value<int> rowid;
  const DuaFavouriteRowsCompanion({
    this.duaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DuaFavouriteRowsCompanion.insert({
    required String duaId,
    this.rowid = const Value.absent(),
  }) : duaId = Value(duaId);
  static Insertable<DuaFavouriteRow> custom({
    Expression<String>? duaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (duaId != null) 'dua_id': duaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DuaFavouriteRowsCompanion copyWith({
    Value<String>? duaId,
    Value<int>? rowid,
  }) {
    return DuaFavouriteRowsCompanion(
      duaId: duaId ?? this.duaId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (duaId.present) {
      map['dua_id'] = Variable<String>(duaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuaFavouriteRowsCompanion(')
          ..write('duaId: $duaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReportRowsTable extends ReportRows
    with TableInfo<$ReportRowsTable, ReportRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReportRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<DateTime> created = GeneratedColumn<DateTime>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentMeta = const VerificationMeta('sent');
  @override
  late final GeneratedColumn<bool> sent = GeneratedColumn<bool>(
    'sent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload, created, sent];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'report_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReportRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('sent')) {
      context.handle(
        _sentMeta,
        sent.isAcceptableOrUnknown(data['sent']!, _sentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReportRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReportRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created'],
      )!,
      sent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sent'],
      )!,
    );
  }

  @override
  $ReportRowsTable createAlias(String alias) {
    return $ReportRowsTable(attachedDatabase, alias);
  }
}

class ReportRow extends DataClass implements Insertable<ReportRow> {
  final String id;
  final String payload;
  final DateTime created;
  final bool sent;
  const ReportRow({
    required this.id,
    required this.payload,
    required this.created,
    required this.sent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    map['created'] = Variable<DateTime>(created);
    map['sent'] = Variable<bool>(sent);
    return map;
  }

  ReportRowsCompanion toCompanion(bool nullToAbsent) {
    return ReportRowsCompanion(
      id: Value(id),
      payload: Value(payload),
      created: Value(created),
      sent: Value(sent),
    );
  }

  factory ReportRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReportRow(
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
      created: serializer.fromJson<DateTime>(json['created']),
      sent: serializer.fromJson<bool>(json['sent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
      'created': serializer.toJson<DateTime>(created),
      'sent': serializer.toJson<bool>(sent),
    };
  }

  ReportRow copyWith({
    String? id,
    String? payload,
    DateTime? created,
    bool? sent,
  }) => ReportRow(
    id: id ?? this.id,
    payload: payload ?? this.payload,
    created: created ?? this.created,
    sent: sent ?? this.sent,
  );
  ReportRow copyWithCompanion(ReportRowsCompanion data) {
    return ReportRow(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
      created: data.created.present ? data.created.value : this.created,
      sent: data.sent.present ? data.sent.value : this.sent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReportRow(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('created: $created, ')
          ..write('sent: $sent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payload, created, sent);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReportRow &&
          other.id == this.id &&
          other.payload == this.payload &&
          other.created == this.created &&
          other.sent == this.sent);
}

class ReportRowsCompanion extends UpdateCompanion<ReportRow> {
  final Value<String> id;
  final Value<String> payload;
  final Value<DateTime> created;
  final Value<bool> sent;
  final Value<int> rowid;
  const ReportRowsCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.created = const Value.absent(),
    this.sent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReportRowsCompanion.insert({
    required String id,
    required String payload,
    required DateTime created,
    this.sent = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload),
       created = Value(created);
  static Insertable<ReportRow> custom({
    Expression<String>? id,
    Expression<String>? payload,
    Expression<DateTime>? created,
    Expression<bool>? sent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (created != null) 'created': created,
      if (sent != null) 'sent': sent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReportRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<DateTime>? created,
    Value<bool>? sent,
    Value<int>? rowid,
  }) {
    return ReportRowsCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      created: created ?? this.created,
      sent: sent ?? this.sent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (created.present) {
      map['created'] = Variable<DateTime>(created.value);
    }
    if (sent.present) {
      map['sent'] = Variable<bool>(sent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReportRowsCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('created: $created, ')
          ..write('sent: $sent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnderstoodRowsTable extends UnderstoodRows
    with TableInfo<$UnderstoodRowsTable, UnderstoodRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnderstoodRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  @override
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  @override
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [surah, ayah, day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'understood_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnderstoodRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {surah, ayah};
  @override
  UnderstoodRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnderstoodRow(
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $UnderstoodRowsTable createAlias(String alias) {
    return $UnderstoodRowsTable(attachedDatabase, alias);
  }
}

class UnderstoodRow extends DataClass implements Insertable<UnderstoodRow> {
  final int surah;
  final int ayah;
  final String day;
  const UnderstoodRow({
    required this.surah,
    required this.ayah,
    required this.day,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['day'] = Variable<String>(day);
    return map;
  }

  UnderstoodRowsCompanion toCompanion(bool nullToAbsent) {
    return UnderstoodRowsCompanion(
      surah: Value(surah),
      ayah: Value(ayah),
      day: Value(day),
    );
  }

  factory UnderstoodRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnderstoodRow(
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      day: serializer.fromJson<String>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'day': serializer.toJson<String>(day),
    };
  }

  UnderstoodRow copyWith({int? surah, int? ayah, String? day}) => UnderstoodRow(
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    day: day ?? this.day,
  );
  UnderstoodRow copyWithCompanion(UnderstoodRowsCompanion data) {
    return UnderstoodRow(
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnderstoodRow(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(surah, ayah, day);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnderstoodRow &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.day == this.day);
}

class UnderstoodRowsCompanion extends UpdateCompanion<UnderstoodRow> {
  final Value<int> surah;
  final Value<int> ayah;
  final Value<String> day;
  final Value<int> rowid;
  const UnderstoodRowsCompanion({
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnderstoodRowsCompanion.insert({
    required int surah,
    required int ayah,
    required String day,
    this.rowid = const Value.absent(),
  }) : surah = Value(surah),
       ayah = Value(ayah),
       day = Value(day);
  static Insertable<UnderstoodRow> custom({
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<String>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnderstoodRowsCompanion copyWith({
    Value<int>? surah,
    Value<int>? ayah,
    Value<String>? day,
    Value<int>? rowid,
  }) {
    return UnderstoodRowsCompanion(
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      day: day ?? this.day,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnderstoodRowsCompanion(')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $KvItemsTable kvItems = $KvItemsTable(this);
  late final $AyahRowsTable ayahRows = $AyahRowsTable(this);
  late final $ReviewRowsTable reviewRows = $ReviewRowsTable(this);
  late final $DayRowsTable dayRows = $DayRowsTable(this);
  late final $BadgeRowsTable badgeRows = $BadgeRowsTable(this);
  late final $TestRowsTable testRows = $TestRowsTable(this);
  late final $DraftRowsTable draftRows = $DraftRowsTable(this);
  late final $MarkRowsTable markRows = $MarkRowsTable(this);
  late final $BloomRowsTable bloomRows = $BloomRowsTable(this);
  late final $PrayerRowsTable prayerRows = $PrayerRowsTable(this);
  late final $DhikrRowsTable dhikrRows = $DhikrRowsTable(this);
  late final $CustomDhikrRowsTable customDhikrRows = $CustomDhikrRowsTable(
    this,
  );
  late final $DuaFavouriteRowsTable duaFavouriteRows = $DuaFavouriteRowsTable(
    this,
  );
  late final $ReportRowsTable reportRows = $ReportRowsTable(this);
  late final $UnderstoodRowsTable understoodRows = $UnderstoodRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    kvItems,
    ayahRows,
    reviewRows,
    dayRows,
    badgeRows,
    testRows,
    draftRows,
    markRows,
    bloomRows,
    prayerRows,
    dhikrRows,
    customDhikrRows,
    duaFavouriteRows,
    reportRows,
    understoodRows,
  ];
}

typedef $$KvItemsTableCreateCompanionBuilder = KvItemsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$KvItemsTableUpdateCompanionBuilder = KvItemsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$KvItemsTableFilterComposer
    extends Composer<_$AppDatabase, $KvItemsTable> {
  $$KvItemsTableFilterComposer({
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

class $$KvItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $KvItemsTable> {
  $$KvItemsTableOrderingComposer({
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

class $$KvItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KvItemsTable> {
  $$KvItemsTableAnnotationComposer({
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

class $$KvItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KvItemsTable,
          KvItem,
          $$KvItemsTableFilterComposer,
          $$KvItemsTableOrderingComposer,
          $$KvItemsTableAnnotationComposer,
          $$KvItemsTableCreateCompanionBuilder,
          $$KvItemsTableUpdateCompanionBuilder,
          (KvItem, BaseReferences<_$AppDatabase, $KvItemsTable, KvItem>),
          KvItem,
          PrefetchHooks Function()
        > {
  $$KvItemsTableTableManager(_$AppDatabase db, $KvItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KvItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KvItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KvItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KvItemsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KvItemsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KvItemsTable, KvItem>(table),
                  BaseReferences<_$AppDatabase, $KvItemsTable, KvItem>(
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

typedef $$KvItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KvItemsTable,
      KvItem,
      $$KvItemsTableFilterComposer,
      $$KvItemsTableOrderingComposer,
      $$KvItemsTableAnnotationComposer,
      $$KvItemsTableCreateCompanionBuilder,
      $$KvItemsTableUpdateCompanionBuilder,
      (KvItem, BaseReferences<_$AppDatabase, $KvItemsTable, KvItem>),
      KvItem,
      PrefetchHooks Function()
    >;
typedef $$AyahRowsTableCreateCompanionBuilder = AyahRowsCompanion Function({
  required int surah,
  required int ayah,
  required String learnedOn,
  required int stage,
  required String due,
  Value<bool> weak,
  Value<int> lapses,
  Value<String?> lastReview,
  required String source,
  Value<String?> prayer,
  Value<String> actions,
  Value<String> journal,
  Value<String?> lesson,
  Value<int> rowid,
});
typedef $$AyahRowsTableUpdateCompanionBuilder = AyahRowsCompanion Function({
  Value<int> surah,
  Value<int> ayah,
  Value<String> learnedOn,
  Value<int> stage,
  Value<String> due,
  Value<bool> weak,
  Value<int> lapses,
  Value<String?> lastReview,
  Value<String> source,
  Value<String?> prayer,
  Value<String> actions,
  Value<String> journal,
  Value<String?> lesson,
  Value<int> rowid,
});

class $$AyahRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AyahRowsTable> {
  $$AyahRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get learnedOn => $composableBuilder(
    column: $table.learnedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weak => $composableBuilder(
    column: $table.weak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actions => $composableBuilder(
    column: $table.actions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get journal => $composableBuilder(
    column: $table.journal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lesson => $composableBuilder(
    column: $table.lesson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyahRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AyahRowsTable> {
  $$AyahRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get learnedOn => $composableBuilder(
    column: $table.learnedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weak => $composableBuilder(
    column: $table.weak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actions => $composableBuilder(
    column: $table.actions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get journal => $composableBuilder(
    column: $table.journal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lesson => $composableBuilder(
    column: $table.lesson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyahRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AyahRowsTable> {
  $$AyahRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<String> get learnedOn =>
      $composableBuilder(column: $table.learnedOn, builder: (column) => column);

  GeneratedColumn<int> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<bool> get weak =>
      $composableBuilder(column: $table.weak, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<String> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);

  GeneratedColumn<String> get actions =>
      $composableBuilder(column: $table.actions, builder: (column) => column);

  GeneratedColumn<String> get journal =>
      $composableBuilder(column: $table.journal, builder: (column) => column);

  GeneratedColumn<String> get lesson =>
      $composableBuilder(column: $table.lesson, builder: (column) => column);
}

class $$AyahRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AyahRowsTable,
          AyahRow,
          $$AyahRowsTableFilterComposer,
          $$AyahRowsTableOrderingComposer,
          $$AyahRowsTableAnnotationComposer,
          $$AyahRowsTableCreateCompanionBuilder,
          $$AyahRowsTableUpdateCompanionBuilder,
          (AyahRow, BaseReferences<_$AppDatabase, $AyahRowsTable, AyahRow>),
          AyahRow,
          PrefetchHooks Function()
        > {
  $$AyahRowsTableTableManager(_$AppDatabase db, $AyahRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<String> learnedOn = const Value.absent(),
                Value<int> stage = const Value.absent(),
                Value<String> due = const Value.absent(),
                Value<bool> weak = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<String?> lastReview = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> prayer = const Value.absent(),
                Value<String> actions = const Value.absent(),
                Value<String> journal = const Value.absent(),
                Value<String?> lesson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AyahRowsCompanion(
                surah: surah,
                ayah: ayah,
                learnedOn: learnedOn,
                stage: stage,
                due: due,
                weak: weak,
                lapses: lapses,
                lastReview: lastReview,
                source: source,
                prayer: prayer,
                actions: actions,
                journal: journal,
                lesson: lesson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int surah,
                required int ayah,
                required String learnedOn,
                required int stage,
                required String due,
                Value<bool> weak = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<String?> lastReview = const Value.absent(),
                required String source,
                Value<String?> prayer = const Value.absent(),
                Value<String> actions = const Value.absent(),
                Value<String> journal = const Value.absent(),
                Value<String?> lesson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AyahRowsCompanion.insert(
                surah: surah,
                ayah: ayah,
                learnedOn: learnedOn,
                stage: stage,
                due: due,
                weak: weak,
                lapses: lapses,
                lastReview: lastReview,
                source: source,
                prayer: prayer,
                actions: actions,
                journal: journal,
                lesson: lesson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyahRowsTable, AyahRow>(table),
                  BaseReferences<_$AppDatabase, $AyahRowsTable, AyahRow>(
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

typedef $$AyahRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AyahRowsTable,
      AyahRow,
      $$AyahRowsTableFilterComposer,
      $$AyahRowsTableOrderingComposer,
      $$AyahRowsTableAnnotationComposer,
      $$AyahRowsTableCreateCompanionBuilder,
      $$AyahRowsTableUpdateCompanionBuilder,
      (AyahRow, BaseReferences<_$AppDatabase, $AyahRowsTable, AyahRow>),
      AyahRow,
      PrefetchHooks Function()
    >;
typedef $$ReviewRowsTableCreateCompanionBuilder = ReviewRowsCompanion Function({
  Value<int> id,
  required int surah,
  required int ayah,
  required String day,
  required String rating,
});
typedef $$ReviewRowsTableUpdateCompanionBuilder = ReviewRowsCompanion Function({
  Value<int> id,
  Value<int> surah,
  Value<int> ayah,
  Value<String> day,
  Value<String> rating,
});

class $$ReviewRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewRowsTable> {
  $$ReviewRowsTableFilterComposer({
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

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewRowsTable> {
  $$ReviewRowsTableOrderingComposer({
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

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewRowsTable> {
  $$ReviewRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);
}

class $$ReviewRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewRowsTable,
          ReviewRow,
          $$ReviewRowsTableFilterComposer,
          $$ReviewRowsTableOrderingComposer,
          $$ReviewRowsTableAnnotationComposer,
          $$ReviewRowsTableCreateCompanionBuilder,
          $$ReviewRowsTableUpdateCompanionBuilder,
          (
            ReviewRow,
            BaseReferences<_$AppDatabase, $ReviewRowsTable, ReviewRow>,
          ),
          ReviewRow,
          PrefetchHooks Function()
        > {
  $$ReviewRowsTableTableManager(_$AppDatabase db, $ReviewRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> rating = const Value.absent(),
              }) => ReviewRowsCompanion(
                id: id,
                surah: surah,
                ayah: ayah,
                day: day,
                rating: rating,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int surah,
                required int ayah,
                required String day,
                required String rating,
              }) => ReviewRowsCompanion.insert(
                id: id,
                surah: surah,
                ayah: ayah,
                day: day,
                rating: rating,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewRowsTable, ReviewRow>(table),
                  BaseReferences<_$AppDatabase, $ReviewRowsTable, ReviewRow>(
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

typedef $$ReviewRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewRowsTable,
      ReviewRow,
      $$ReviewRowsTableFilterComposer,
      $$ReviewRowsTableOrderingComposer,
      $$ReviewRowsTableAnnotationComposer,
      $$ReviewRowsTableCreateCompanionBuilder,
      $$ReviewRowsTableUpdateCompanionBuilder,
      (ReviewRow, BaseReferences<_$AppDatabase, $ReviewRowsTable, ReviewRow>),
      ReviewRow,
      PrefetchHooks Function()
    >;
typedef $$DayRowsTableCreateCompanionBuilder = DayRowsCompanion Function({
  required String day,
  Value<int> lessons,
  Value<int> reviews,
  Value<int> pages,
  Value<int> ayahs,
  Value<int> nur,
  Value<bool> excused,
  Value<int> rowid,
});
typedef $$DayRowsTableUpdateCompanionBuilder = DayRowsCompanion Function({
  Value<String> day,
  Value<int> lessons,
  Value<int> reviews,
  Value<int> pages,
  Value<int> ayahs,
  Value<int> nur,
  Value<bool> excused,
  Value<int> rowid,
});

class $$DayRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DayRowsTable> {
  $$DayRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessons => $composableBuilder(
    column: $table.lessons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviews => $composableBuilder(
    column: $table.reviews,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahs => $composableBuilder(
    column: $table.ayahs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nur => $composableBuilder(
    column: $table.nur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get excused => $composableBuilder(
    column: $table.excused,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DayRowsTable> {
  $$DayRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessons => $composableBuilder(
    column: $table.lessons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviews => $composableBuilder(
    column: $table.reviews,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahs => $composableBuilder(
    column: $table.ayahs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nur => $composableBuilder(
    column: $table.nur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excused => $composableBuilder(
    column: $table.excused,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayRowsTable> {
  $$DayRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get lessons =>
      $composableBuilder(column: $table.lessons, builder: (column) => column);

  GeneratedColumn<int> get reviews =>
      $composableBuilder(column: $table.reviews, builder: (column) => column);

  GeneratedColumn<int> get pages =>
      $composableBuilder(column: $table.pages, builder: (column) => column);

  GeneratedColumn<int> get ayahs =>
      $composableBuilder(column: $table.ayahs, builder: (column) => column);

  GeneratedColumn<int> get nur =>
      $composableBuilder(column: $table.nur, builder: (column) => column);

  GeneratedColumn<bool> get excused =>
      $composableBuilder(column: $table.excused, builder: (column) => column);
}

class $$DayRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayRowsTable,
          DayRow,
          $$DayRowsTableFilterComposer,
          $$DayRowsTableOrderingComposer,
          $$DayRowsTableAnnotationComposer,
          $$DayRowsTableCreateCompanionBuilder,
          $$DayRowsTableUpdateCompanionBuilder,
          (DayRow, BaseReferences<_$AppDatabase, $DayRowsTable, DayRow>),
          DayRow,
          PrefetchHooks Function()
        > {
  $$DayRowsTableTableManager(_$AppDatabase db, $DayRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> lessons = const Value.absent(),
                Value<int> reviews = const Value.absent(),
                Value<int> pages = const Value.absent(),
                Value<int> ayahs = const Value.absent(),
                Value<int> nur = const Value.absent(),
                Value<bool> excused = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayRowsCompanion(
                day: day,
                lessons: lessons,
                reviews: reviews,
                pages: pages,
                ayahs: ayahs,
                nur: nur,
                excused: excused,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                Value<int> lessons = const Value.absent(),
                Value<int> reviews = const Value.absent(),
                Value<int> pages = const Value.absent(),
                Value<int> ayahs = const Value.absent(),
                Value<int> nur = const Value.absent(),
                Value<bool> excused = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayRowsCompanion.insert(
                day: day,
                lessons: lessons,
                reviews: reviews,
                pages: pages,
                ayahs: ayahs,
                nur: nur,
                excused: excused,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayRowsTable, DayRow>(table),
                  BaseReferences<_$AppDatabase, $DayRowsTable, DayRow>(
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

typedef $$DayRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayRowsTable,
      DayRow,
      $$DayRowsTableFilterComposer,
      $$DayRowsTableOrderingComposer,
      $$DayRowsTableAnnotationComposer,
      $$DayRowsTableCreateCompanionBuilder,
      $$DayRowsTableUpdateCompanionBuilder,
      (DayRow, BaseReferences<_$AppDatabase, $DayRowsTable, DayRow>),
      DayRow,
      PrefetchHooks Function()
    >;
typedef $$BadgeRowsTableCreateCompanionBuilder = BadgeRowsCompanion Function({
  required String badge,
  required String day,
  Value<int> rowid,
});
typedef $$BadgeRowsTableUpdateCompanionBuilder = BadgeRowsCompanion Function({
  Value<String> badge,
  Value<String> day,
  Value<int> rowid,
});

class $$BadgeRowsTableFilterComposer
    extends Composer<_$AppDatabase, $BadgeRowsTable> {
  $$BadgeRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get badge => $composableBuilder(
    column: $table.badge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BadgeRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $BadgeRowsTable> {
  $$BadgeRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get badge => $composableBuilder(
    column: $table.badge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BadgeRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BadgeRowsTable> {
  $$BadgeRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get badge =>
      $composableBuilder(column: $table.badge, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$BadgeRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BadgeRowsTable,
          BadgeRow,
          $$BadgeRowsTableFilterComposer,
          $$BadgeRowsTableOrderingComposer,
          $$BadgeRowsTableAnnotationComposer,
          $$BadgeRowsTableCreateCompanionBuilder,
          $$BadgeRowsTableUpdateCompanionBuilder,
          (BadgeRow, BaseReferences<_$AppDatabase, $BadgeRowsTable, BadgeRow>),
          BadgeRow,
          PrefetchHooks Function()
        > {
  $$BadgeRowsTableTableManager(_$AppDatabase db, $BadgeRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BadgeRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BadgeRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BadgeRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> badge = const Value.absent(),
            Value<String> day = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BadgeRowsCompanion(badge: badge, day: day, rowid: rowid),
          createCompanionCallback: ({
            required String badge,
            required String day,
            Value<int> rowid = const Value.absent(),
          }) => BadgeRowsCompanion.insert(badge: badge, day: day, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BadgeRowsTable, BadgeRow>(table),
                  BaseReferences<_$AppDatabase, $BadgeRowsTable, BadgeRow>(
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

typedef $$BadgeRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BadgeRowsTable,
      BadgeRow,
      $$BadgeRowsTableFilterComposer,
      $$BadgeRowsTableOrderingComposer,
      $$BadgeRowsTableAnnotationComposer,
      $$BadgeRowsTableCreateCompanionBuilder,
      $$BadgeRowsTableUpdateCompanionBuilder,
      (BadgeRow, BaseReferences<_$AppDatabase, $BadgeRowsTable, BadgeRow>),
      BadgeRow,
      PrefetchHooks Function()
    >;
typedef $$TestRowsTableCreateCompanionBuilder = TestRowsCompanion Function({
  Value<int> id,
  required int surah,
  required String scope,
  required String day,
  required int correct,
  required int total,
  Value<bool> skipped,
});
typedef $$TestRowsTableUpdateCompanionBuilder = TestRowsCompanion Function({
  Value<int> id,
  Value<int> surah,
  Value<String> scope,
  Value<String> day,
  Value<int> correct,
  Value<int> total,
  Value<bool> skipped,
});

class $$TestRowsTableFilterComposer
    extends Composer<_$AppDatabase, $TestRowsTable> {
  $$TestRowsTableFilterComposer({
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

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TestRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $TestRowsTable> {
  $$TestRowsTableOrderingComposer({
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

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TestRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TestRowsTable> {
  $$TestRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<bool> get skipped =>
      $composableBuilder(column: $table.skipped, builder: (column) => column);
}

class $$TestRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TestRowsTable,
          TestRow,
          $$TestRowsTableFilterComposer,
          $$TestRowsTableOrderingComposer,
          $$TestRowsTableAnnotationComposer,
          $$TestRowsTableCreateCompanionBuilder,
          $$TestRowsTableUpdateCompanionBuilder,
          (TestRow, BaseReferences<_$AppDatabase, $TestRowsTable, TestRow>),
          TestRow,
          PrefetchHooks Function()
        > {
  $$TestRowsTableTableManager(_$AppDatabase db, $TestRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TestRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TestRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TestRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<bool> skipped = const Value.absent(),
              }) => TestRowsCompanion(
                id: id,
                surah: surah,
                scope: scope,
                day: day,
                correct: correct,
                total: total,
                skipped: skipped,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int surah,
                required String scope,
                required String day,
                required int correct,
                required int total,
                Value<bool> skipped = const Value.absent(),
              }) => TestRowsCompanion.insert(
                id: id,
                surah: surah,
                scope: scope,
                day: day,
                correct: correct,
                total: total,
                skipped: skipped,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TestRowsTable, TestRow>(table),
                  BaseReferences<_$AppDatabase, $TestRowsTable, TestRow>(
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

typedef $$TestRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TestRowsTable,
      TestRow,
      $$TestRowsTableFilterComposer,
      $$TestRowsTableOrderingComposer,
      $$TestRowsTableAnnotationComposer,
      $$TestRowsTableCreateCompanionBuilder,
      $$TestRowsTableUpdateCompanionBuilder,
      (TestRow, BaseReferences<_$AppDatabase, $TestRowsTable, TestRow>),
      TestRow,
      PrefetchHooks Function()
    >;
typedef $$DraftRowsTableCreateCompanionBuilder = DraftRowsCompanion Function({
  required int surah,
  required int ayah,
  required String data,
  required DateTime updated,
  Value<int> rowid,
});
typedef $$DraftRowsTableUpdateCompanionBuilder = DraftRowsCompanion Function({
  Value<int> surah,
  Value<int> ayah,
  Value<String> data,
  Value<DateTime> updated,
  Value<int> rowid,
});

class $$DraftRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftRowsTable> {
  $$DraftRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updated => $composableBuilder(
    column: $table.updated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftRowsTable> {
  $$DraftRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updated => $composableBuilder(
    column: $table.updated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftRowsTable> {
  $$DraftRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<DateTime> get updated =>
      $composableBuilder(column: $table.updated, builder: (column) => column);
}

class $$DraftRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftRowsTable,
          DraftRow,
          $$DraftRowsTableFilterComposer,
          $$DraftRowsTableOrderingComposer,
          $$DraftRowsTableAnnotationComposer,
          $$DraftRowsTableCreateCompanionBuilder,
          $$DraftRowsTableUpdateCompanionBuilder,
          (DraftRow, BaseReferences<_$AppDatabase, $DraftRowsTable, DraftRow>),
          DraftRow,
          PrefetchHooks Function()
        > {
  $$DraftRowsTableTableManager(_$AppDatabase db, $DraftRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<DateTime> updated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftRowsCompanion(
                surah: surah,
                ayah: ayah,
                data: data,
                updated: updated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int surah,
                required int ayah,
                required String data,
                required DateTime updated,
                Value<int> rowid = const Value.absent(),
              }) => DraftRowsCompanion.insert(
                surah: surah,
                ayah: ayah,
                data: data,
                updated: updated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftRowsTable, DraftRow>(table),
                  BaseReferences<_$AppDatabase, $DraftRowsTable, DraftRow>(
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

typedef $$DraftRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftRowsTable,
      DraftRow,
      $$DraftRowsTableFilterComposer,
      $$DraftRowsTableOrderingComposer,
      $$DraftRowsTableAnnotationComposer,
      $$DraftRowsTableCreateCompanionBuilder,
      $$DraftRowsTableUpdateCompanionBuilder,
      (DraftRow, BaseReferences<_$AppDatabase, $DraftRowsTable, DraftRow>),
      DraftRow,
      PrefetchHooks Function()
    >;
typedef $$MarkRowsTableCreateCompanionBuilder = MarkRowsCompanion Function({
  required int surah,
  required int ayah,
  Value<bool> bookmarked,
  Value<String> note,
  required DateTime updated,
  Value<int> rowid,
});
typedef $$MarkRowsTableUpdateCompanionBuilder = MarkRowsCompanion Function({
  Value<int> surah,
  Value<int> ayah,
  Value<bool> bookmarked,
  Value<String> note,
  Value<DateTime> updated,
  Value<int> rowid,
});

class $$MarkRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MarkRowsTable> {
  $$MarkRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bookmarked => $composableBuilder(
    column: $table.bookmarked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updated => $composableBuilder(
    column: $table.updated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MarkRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MarkRowsTable> {
  $$MarkRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bookmarked => $composableBuilder(
    column: $table.bookmarked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updated => $composableBuilder(
    column: $table.updated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MarkRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MarkRowsTable> {
  $$MarkRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<bool> get bookmarked => $composableBuilder(
    column: $table.bookmarked,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get updated =>
      $composableBuilder(column: $table.updated, builder: (column) => column);
}

class $$MarkRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MarkRowsTable,
          MarkRow,
          $$MarkRowsTableFilterComposer,
          $$MarkRowsTableOrderingComposer,
          $$MarkRowsTableAnnotationComposer,
          $$MarkRowsTableCreateCompanionBuilder,
          $$MarkRowsTableUpdateCompanionBuilder,
          (MarkRow, BaseReferences<_$AppDatabase, $MarkRowsTable, MarkRow>),
          MarkRow,
          PrefetchHooks Function()
        > {
  $$MarkRowsTableTableManager(_$AppDatabase db, $MarkRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarkRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarkRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarkRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<bool> bookmarked = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> updated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MarkRowsCompanion(
                surah: surah,
                ayah: ayah,
                bookmarked: bookmarked,
                note: note,
                updated: updated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int surah,
                required int ayah,
                Value<bool> bookmarked = const Value.absent(),
                Value<String> note = const Value.absent(),
                required DateTime updated,
                Value<int> rowid = const Value.absent(),
              }) => MarkRowsCompanion.insert(
                surah: surah,
                ayah: ayah,
                bookmarked: bookmarked,
                note: note,
                updated: updated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MarkRowsTable, MarkRow>(table),
                  BaseReferences<_$AppDatabase, $MarkRowsTable, MarkRow>(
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

typedef $$MarkRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MarkRowsTable,
      MarkRow,
      $$MarkRowsTableFilterComposer,
      $$MarkRowsTableOrderingComposer,
      $$MarkRowsTableAnnotationComposer,
      $$MarkRowsTableCreateCompanionBuilder,
      $$MarkRowsTableUpdateCompanionBuilder,
      (MarkRow, BaseReferences<_$AppDatabase, $MarkRowsTable, MarkRow>),
      MarkRow,
      PrefetchHooks Function()
    >;
typedef $$BloomRowsTableCreateCompanionBuilder = BloomRowsCompanion Function({
  required String slot,
  Value<int> rowid,
});
typedef $$BloomRowsTableUpdateCompanionBuilder = BloomRowsCompanion Function({
  Value<String> slot,
  Value<int> rowid,
});

class $$BloomRowsTableFilterComposer
    extends Composer<_$AppDatabase, $BloomRowsTable> {
  $$BloomRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BloomRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $BloomRowsTable> {
  $$BloomRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BloomRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BloomRowsTable> {
  $$BloomRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);
}

class $$BloomRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BloomRowsTable,
          BloomRow,
          $$BloomRowsTableFilterComposer,
          $$BloomRowsTableOrderingComposer,
          $$BloomRowsTableAnnotationComposer,
          $$BloomRowsTableCreateCompanionBuilder,
          $$BloomRowsTableUpdateCompanionBuilder,
          (BloomRow, BaseReferences<_$AppDatabase, $BloomRowsTable, BloomRow>),
          BloomRow,
          PrefetchHooks Function()
        > {
  $$BloomRowsTableTableManager(_$AppDatabase db, $BloomRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BloomRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BloomRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BloomRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> slot = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BloomRowsCompanion(slot: slot, rowid: rowid),
          createCompanionCallback: ({
            required String slot,
            Value<int> rowid = const Value.absent(),
          }) => BloomRowsCompanion.insert(slot: slot, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BloomRowsTable, BloomRow>(table),
                  BaseReferences<_$AppDatabase, $BloomRowsTable, BloomRow>(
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

typedef $$BloomRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BloomRowsTable,
      BloomRow,
      $$BloomRowsTableFilterComposer,
      $$BloomRowsTableOrderingComposer,
      $$BloomRowsTableAnnotationComposer,
      $$BloomRowsTableCreateCompanionBuilder,
      $$BloomRowsTableUpdateCompanionBuilder,
      (BloomRow, BaseReferences<_$AppDatabase, $BloomRowsTable, BloomRow>),
      BloomRow,
      PrefetchHooks Function()
    >;
typedef $$PrayerRowsTableCreateCompanionBuilder = PrayerRowsCompanion Function({
  required String day,
  required String prayer,
  Value<int> rowid,
});
typedef $$PrayerRowsTableUpdateCompanionBuilder = PrayerRowsCompanion Function({
  Value<String> day,
  Value<String> prayer,
  Value<int> rowid,
});

class $$PrayerRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PrayerRowsTable> {
  $$PrayerRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrayerRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayerRowsTable> {
  $$PrayerRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrayerRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayerRowsTable> {
  $$PrayerRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);
}

class $$PrayerRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrayerRowsTable,
          PrayerRow,
          $$PrayerRowsTableFilterComposer,
          $$PrayerRowsTableOrderingComposer,
          $$PrayerRowsTableAnnotationComposer,
          $$PrayerRowsTableCreateCompanionBuilder,
          $$PrayerRowsTableUpdateCompanionBuilder,
          (
            PrayerRow,
            BaseReferences<_$AppDatabase, $PrayerRowsTable, PrayerRow>,
          ),
          PrayerRow,
          PrefetchHooks Function()
        > {
  $$PrayerRowsTableTableManager(_$AppDatabase db, $PrayerRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> day = const Value.absent(),
            Value<String> prayer = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PrayerRowsCompanion(day: day, prayer: prayer, rowid: rowid),
          createCompanionCallback:
              ({
                required String day,
                required String prayer,
                Value<int> rowid = const Value.absent(),
              }) => PrayerRowsCompanion.insert(
                day: day,
                prayer: prayer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrayerRowsTable, PrayerRow>(table),
                  BaseReferences<_$AppDatabase, $PrayerRowsTable, PrayerRow>(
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

typedef $$PrayerRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrayerRowsTable,
      PrayerRow,
      $$PrayerRowsTableFilterComposer,
      $$PrayerRowsTableOrderingComposer,
      $$PrayerRowsTableAnnotationComposer,
      $$PrayerRowsTableCreateCompanionBuilder,
      $$PrayerRowsTableUpdateCompanionBuilder,
      (PrayerRow, BaseReferences<_$AppDatabase, $PrayerRowsTable, PrayerRow>),
      PrayerRow,
      PrefetchHooks Function()
    >;
typedef $$DhikrRowsTableCreateCompanionBuilder = DhikrRowsCompanion Function({
  Value<int> id,
  required String dhikr,
  required int count,
  required int target,
  required DateTime at,
});
typedef $$DhikrRowsTableUpdateCompanionBuilder = DhikrRowsCompanion Function({
  Value<int> id,
  Value<String> dhikr,
  Value<int> count,
  Value<int> target,
  Value<DateTime> at,
});

class $$DhikrRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DhikrRowsTable> {
  $$DhikrRowsTableFilterComposer({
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

  ColumnFilters<String> get dhikr => $composableBuilder(
    column: $table.dhikr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DhikrRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DhikrRowsTable> {
  $$DhikrRowsTableOrderingComposer({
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

  ColumnOrderings<String> get dhikr => $composableBuilder(
    column: $table.dhikr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DhikrRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DhikrRowsTable> {
  $$DhikrRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dhikr =>
      $composableBuilder(column: $table.dhikr, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$DhikrRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DhikrRowsTable,
          DhikrRow,
          $$DhikrRowsTableFilterComposer,
          $$DhikrRowsTableOrderingComposer,
          $$DhikrRowsTableAnnotationComposer,
          $$DhikrRowsTableCreateCompanionBuilder,
          $$DhikrRowsTableUpdateCompanionBuilder,
          (DhikrRow, BaseReferences<_$AppDatabase, $DhikrRowsTable, DhikrRow>),
          DhikrRow,
          PrefetchHooks Function()
        > {
  $$DhikrRowsTableTableManager(_$AppDatabase db, $DhikrRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DhikrRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DhikrRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DhikrRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dhikr = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => DhikrRowsCompanion(
                id: id,
                dhikr: dhikr,
                count: count,
                target: target,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dhikr,
                required int count,
                required int target,
                required DateTime at,
              }) => DhikrRowsCompanion.insert(
                id: id,
                dhikr: dhikr,
                count: count,
                target: target,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DhikrRowsTable, DhikrRow>(table),
                  BaseReferences<_$AppDatabase, $DhikrRowsTable, DhikrRow>(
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

typedef $$DhikrRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DhikrRowsTable,
      DhikrRow,
      $$DhikrRowsTableFilterComposer,
      $$DhikrRowsTableOrderingComposer,
      $$DhikrRowsTableAnnotationComposer,
      $$DhikrRowsTableCreateCompanionBuilder,
      $$DhikrRowsTableUpdateCompanionBuilder,
      (DhikrRow, BaseReferences<_$AppDatabase, $DhikrRowsTable, DhikrRow>),
      DhikrRow,
      PrefetchHooks Function()
    >;
typedef $$CustomDhikrRowsTableCreateCompanionBuilder =
    CustomDhikrRowsCompanion Function({Value<int> id, required String label});
typedef $$CustomDhikrRowsTableUpdateCompanionBuilder =
    CustomDhikrRowsCompanion Function({Value<int> id, Value<String> label});

class $$CustomDhikrRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomDhikrRowsTable> {
  $$CustomDhikrRowsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomDhikrRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomDhikrRowsTable> {
  $$CustomDhikrRowsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomDhikrRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomDhikrRowsTable> {
  $$CustomDhikrRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);
}

class $$CustomDhikrRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomDhikrRowsTable,
          CustomDhikrRow,
          $$CustomDhikrRowsTableFilterComposer,
          $$CustomDhikrRowsTableOrderingComposer,
          $$CustomDhikrRowsTableAnnotationComposer,
          $$CustomDhikrRowsTableCreateCompanionBuilder,
          $$CustomDhikrRowsTableUpdateCompanionBuilder,
          (
            CustomDhikrRow,
            BaseReferences<
              _$AppDatabase,
              $CustomDhikrRowsTable,
              CustomDhikrRow
            >,
          ),
          CustomDhikrRow,
          PrefetchHooks Function()
        > {
  $$CustomDhikrRowsTableTableManager(
    _$AppDatabase db,
    $CustomDhikrRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomDhikrRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomDhikrRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomDhikrRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> label = const Value.absent(),
          }) => CustomDhikrRowsCompanion(id: id, label: label),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String label,
          }) => CustomDhikrRowsCompanion.insert(id: id, label: label),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomDhikrRowsTable, CustomDhikrRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomDhikrRowsTable,
                    CustomDhikrRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomDhikrRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomDhikrRowsTable,
      CustomDhikrRow,
      $$CustomDhikrRowsTableFilterComposer,
      $$CustomDhikrRowsTableOrderingComposer,
      $$CustomDhikrRowsTableAnnotationComposer,
      $$CustomDhikrRowsTableCreateCompanionBuilder,
      $$CustomDhikrRowsTableUpdateCompanionBuilder,
      (
        CustomDhikrRow,
        BaseReferences<_$AppDatabase, $CustomDhikrRowsTable, CustomDhikrRow>,
      ),
      CustomDhikrRow,
      PrefetchHooks Function()
    >;
typedef $$DuaFavouriteRowsTableCreateCompanionBuilder =
    DuaFavouriteRowsCompanion Function({
      required String duaId,
      Value<int> rowid,
    });
typedef $$DuaFavouriteRowsTableUpdateCompanionBuilder =
    DuaFavouriteRowsCompanion Function({Value<String> duaId, Value<int> rowid});

class $$DuaFavouriteRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DuaFavouriteRowsTable> {
  $$DuaFavouriteRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DuaFavouriteRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DuaFavouriteRowsTable> {
  $$DuaFavouriteRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DuaFavouriteRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DuaFavouriteRowsTable> {
  $$DuaFavouriteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get duaId =>
      $composableBuilder(column: $table.duaId, builder: (column) => column);
}

class $$DuaFavouriteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DuaFavouriteRowsTable,
          DuaFavouriteRow,
          $$DuaFavouriteRowsTableFilterComposer,
          $$DuaFavouriteRowsTableOrderingComposer,
          $$DuaFavouriteRowsTableAnnotationComposer,
          $$DuaFavouriteRowsTableCreateCompanionBuilder,
          $$DuaFavouriteRowsTableUpdateCompanionBuilder,
          (
            DuaFavouriteRow,
            BaseReferences<
              _$AppDatabase,
              $DuaFavouriteRowsTable,
              DuaFavouriteRow
            >,
          ),
          DuaFavouriteRow,
          PrefetchHooks Function()
        > {
  $$DuaFavouriteRowsTableTableManager(
    _$AppDatabase db,
    $DuaFavouriteRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DuaFavouriteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DuaFavouriteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DuaFavouriteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> duaId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => DuaFavouriteRowsCompanion(duaId: duaId, rowid: rowid),
          createCompanionCallback: ({
            required String duaId,
            Value<int> rowid = const Value.absent(),
          }) => DuaFavouriteRowsCompanion.insert(duaId: duaId, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DuaFavouriteRowsTable, DuaFavouriteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DuaFavouriteRowsTable,
                    DuaFavouriteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DuaFavouriteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DuaFavouriteRowsTable,
      DuaFavouriteRow,
      $$DuaFavouriteRowsTableFilterComposer,
      $$DuaFavouriteRowsTableOrderingComposer,
      $$DuaFavouriteRowsTableAnnotationComposer,
      $$DuaFavouriteRowsTableCreateCompanionBuilder,
      $$DuaFavouriteRowsTableUpdateCompanionBuilder,
      (
        DuaFavouriteRow,
        BaseReferences<_$AppDatabase, $DuaFavouriteRowsTable, DuaFavouriteRow>,
      ),
      DuaFavouriteRow,
      PrefetchHooks Function()
    >;
typedef $$ReportRowsTableCreateCompanionBuilder = ReportRowsCompanion Function({
  required String id,
  required String payload,
  required DateTime created,
  Value<bool> sent,
  Value<int> rowid,
});
typedef $$ReportRowsTableUpdateCompanionBuilder = ReportRowsCompanion Function({
  Value<String> id,
  Value<String> payload,
  Value<DateTime> created,
  Value<bool> sent,
  Value<int> rowid,
});

class $$ReportRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ReportRowsTable> {
  $$ReportRowsTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sent => $composableBuilder(
    column: $table.sent,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReportRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReportRowsTable> {
  $$ReportRowsTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sent => $composableBuilder(
    column: $table.sent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReportRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReportRowsTable> {
  $$ReportRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<bool> get sent =>
      $composableBuilder(column: $table.sent, builder: (column) => column);
}

class $$ReportRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReportRowsTable,
          ReportRow,
          $$ReportRowsTableFilterComposer,
          $$ReportRowsTableOrderingComposer,
          $$ReportRowsTableAnnotationComposer,
          $$ReportRowsTableCreateCompanionBuilder,
          $$ReportRowsTableUpdateCompanionBuilder,
          (
            ReportRow,
            BaseReferences<_$AppDatabase, $ReportRowsTable, ReportRow>,
          ),
          ReportRow,
          PrefetchHooks Function()
        > {
  $$ReportRowsTableTableManager(_$AppDatabase db, $ReportRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReportRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReportRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReportRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> created = const Value.absent(),
                Value<bool> sent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportRowsCompanion(
                id: id,
                payload: payload,
                created: created,
                sent: sent,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String payload,
                required DateTime created,
                Value<bool> sent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportRowsCompanion.insert(
                id: id,
                payload: payload,
                created: created,
                sent: sent,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReportRowsTable, ReportRow>(table),
                  BaseReferences<_$AppDatabase, $ReportRowsTable, ReportRow>(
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

typedef $$ReportRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReportRowsTable,
      ReportRow,
      $$ReportRowsTableFilterComposer,
      $$ReportRowsTableOrderingComposer,
      $$ReportRowsTableAnnotationComposer,
      $$ReportRowsTableCreateCompanionBuilder,
      $$ReportRowsTableUpdateCompanionBuilder,
      (ReportRow, BaseReferences<_$AppDatabase, $ReportRowsTable, ReportRow>),
      ReportRow,
      PrefetchHooks Function()
    >;
typedef $$UnderstoodRowsTableCreateCompanionBuilder =
    UnderstoodRowsCompanion Function({
      required int surah,
      required int ayah,
      required String day,
      Value<int> rowid,
    });
typedef $$UnderstoodRowsTableUpdateCompanionBuilder =
    UnderstoodRowsCompanion Function({
      Value<int> surah,
      Value<int> ayah,
      Value<String> day,
      Value<int> rowid,
    });

class $$UnderstoodRowsTableFilterComposer
    extends Composer<_$AppDatabase, $UnderstoodRowsTable> {
  $$UnderstoodRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnderstoodRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $UnderstoodRowsTable> {
  $$UnderstoodRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnderstoodRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnderstoodRowsTable> {
  $$UnderstoodRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$UnderstoodRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnderstoodRowsTable,
          UnderstoodRow,
          $$UnderstoodRowsTableFilterComposer,
          $$UnderstoodRowsTableOrderingComposer,
          $$UnderstoodRowsTableAnnotationComposer,
          $$UnderstoodRowsTableCreateCompanionBuilder,
          $$UnderstoodRowsTableUpdateCompanionBuilder,
          (
            UnderstoodRow,
            BaseReferences<_$AppDatabase, $UnderstoodRowsTable, UnderstoodRow>,
          ),
          UnderstoodRow,
          PrefetchHooks Function()
        > {
  $$UnderstoodRowsTableTableManager(
    _$AppDatabase db,
    $UnderstoodRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnderstoodRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnderstoodRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnderstoodRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnderstoodRowsCompanion(
                surah: surah,
                ayah: ayah,
                day: day,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int surah,
                required int ayah,
                required String day,
                Value<int> rowid = const Value.absent(),
              }) => UnderstoodRowsCompanion.insert(
                surah: surah,
                ayah: ayah,
                day: day,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UnderstoodRowsTable, UnderstoodRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UnderstoodRowsTable,
                    UnderstoodRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnderstoodRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnderstoodRowsTable,
      UnderstoodRow,
      $$UnderstoodRowsTableFilterComposer,
      $$UnderstoodRowsTableOrderingComposer,
      $$UnderstoodRowsTableAnnotationComposer,
      $$UnderstoodRowsTableCreateCompanionBuilder,
      $$UnderstoodRowsTableUpdateCompanionBuilder,
      (
        UnderstoodRow,
        BaseReferences<_$AppDatabase, $UnderstoodRowsTable, UnderstoodRow>,
      ),
      UnderstoodRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$KvItemsTableTableManager get kvItems =>
      $$KvItemsTableTableManager(_db, _db.kvItems);
  $$AyahRowsTableTableManager get ayahRows =>
      $$AyahRowsTableTableManager(_db, _db.ayahRows);
  $$ReviewRowsTableTableManager get reviewRows =>
      $$ReviewRowsTableTableManager(_db, _db.reviewRows);
  $$DayRowsTableTableManager get dayRows =>
      $$DayRowsTableTableManager(_db, _db.dayRows);
  $$BadgeRowsTableTableManager get badgeRows =>
      $$BadgeRowsTableTableManager(_db, _db.badgeRows);
  $$TestRowsTableTableManager get testRows =>
      $$TestRowsTableTableManager(_db, _db.testRows);
  $$DraftRowsTableTableManager get draftRows =>
      $$DraftRowsTableTableManager(_db, _db.draftRows);
  $$MarkRowsTableTableManager get markRows =>
      $$MarkRowsTableTableManager(_db, _db.markRows);
  $$BloomRowsTableTableManager get bloomRows =>
      $$BloomRowsTableTableManager(_db, _db.bloomRows);
  $$PrayerRowsTableTableManager get prayerRows =>
      $$PrayerRowsTableTableManager(_db, _db.prayerRows);
  $$DhikrRowsTableTableManager get dhikrRows =>
      $$DhikrRowsTableTableManager(_db, _db.dhikrRows);
  $$CustomDhikrRowsTableTableManager get customDhikrRows =>
      $$CustomDhikrRowsTableTableManager(_db, _db.customDhikrRows);
  $$DuaFavouriteRowsTableTableManager get duaFavouriteRows =>
      $$DuaFavouriteRowsTableTableManager(_db, _db.duaFavouriteRows);
  $$ReportRowsTableTableManager get reportRows =>
      $$ReportRowsTableTableManager(_db, _db.reportRows);
  $$UnderstoodRowsTableTableManager get understoodRows =>
      $$UnderstoodRowsTableTableManager(_db, _db.understoodRows);
}
