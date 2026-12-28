import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'db.g.dart';

/// Small JSON documents: settings, last positions, khatma plan and so on.
class KvItems extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

/// One row per ayah that was learned or known by test.
class AyahRows extends Table {
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  TextColumn get learnedOn => text()();
  IntColumn get stage => integer()();
  TextColumn get due => text()();
  BoolColumn get weak => boolean().withDefault(const Constant(false))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  TextColumn get lastReview => text().nullable()();
  TextColumn get source => text()();
  TextColumn get prayer => text().nullable()();
  TextColumn get actions => text().withDefault(const Constant('[]'))();
  TextColumn get journal => text().withDefault(const Constant(''))();

  /// Scramble slips and seconds, fading ratings.
  TextColumn get lesson => text().nullable()();
  @override
  Set<Column> get primaryKey => {surah, ayah};
}

class ReviewRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  TextColumn get day => text()();
  TextColumn get rating => text()();
}

/// What happened on a day. A row with any count above zero is an active day.
class DayRows extends Table {
  TextColumn get day => text()();
  IntColumn get lessons => integer().withDefault(const Constant(0))();
  IntColumn get reviews => integer().withDefault(const Constant(0))();
  IntColumn get pages => integer().withDefault(const Constant(0))();

  /// Ayahs read one by one in the reader (version 4).
  IntColumn get ayahs => integer().withDefault(const Constant(0))();
  IntColumn get nur => integer().withDefault(const Constant(0))();
  BoolColumn get excused => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {day};
}

class BadgeRows extends Table {
  TextColumn get badge => text()();
  TextColumn get day => text()();
  @override
  Set<Column> get primaryKey => {badge};
}

class TestRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surah => integer()();
  TextColumn get scope => text()();
  TextColumn get day => text()();
  IntColumn get correct => integer()();
  IntColumn get total => integer()();
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();
}

/// An unfinished lesson, saved after every step.
class DraftRows extends Table {
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  TextColumn get data => text()();
  DateTimeColumn get updated => dateTime()();
  @override
  Set<Column> get primaryKey => {surah, ayah};
}

class MarkRows extends Table {
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  BoolColumn get bookmarked => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get updated => dateTime()();
  @override
  Set<Column> get primaryKey => {surah, ayah};
}

class BloomRows extends Table {
  TextColumn get slot => text()();
  @override
  Set<Column> get primaryKey => {slot};
}

/// Prayers marked as prayed (version 2).
class PrayerRows extends Table {
  TextColumn get day => text()();
  TextColumn get prayer => text()();
  @override
  Set<Column> get primaryKey => {day, prayer};
}

/// Finished or saved tasbih counts (version 2).
class DhikrRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get dhikr => text()();
  IntColumn get count => integer()();
  IntColumn get target => integer()();
  DateTimeColumn get at => dateTime()();
}

class CustomDhikrRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text()();
}

class DuaFavouriteRows extends Table {
  TextColumn get duaId => text()();
  @override
  Set<Column> get primaryKey => {duaId};
}

/// Issue reports waiting for a connection (version 3).
class ReportRows extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  DateTimeColumn get created => dateTime()();
  BoolColumn get sent => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {id};
}

/// Ayahs whose check was passed (version 5). Apart from what is memorized.
class UnderstoodRows extends Table {
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  TextColumn get day => text()();
  @override
  Set<Column> get primaryKey => {surah, ayah};
}

@DriftDatabase(tables: [
  KvItems, AyahRows, ReviewRows, DayRows, BadgeRows, TestRows, DraftRows, MarkRows, BloomRows, PrayerRows, DhikrRows,
  CustomDhikrRows, DuaFavouriteRows, ReportRows, UnderstoodRows,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'bayan'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(prayerRows);
        await m.createTable(dhikrRows);
        await m.createTable(customDhikrRows);
        await m.createTable(duaFavouriteRows);
      }
      if (from < 3) await m.createTable(reportRows);
      if (from < 4) await m.addColumn(dayRows, dayRows.ayahs);
      if (from < 5) await m.createTable(understoodRows);
    },
  );

  Future<void> putKv(String key, String value) => into(kvItems).insertOnConflictUpdate(KvItem(key: key, value: value));
}
