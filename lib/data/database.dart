import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../logic/dorm.dart';
import '../logic/saved_company.dart';
import '../search/directory.dart' show CompanyField;

part 'database.g.dart';

@DataClassName('DormRow')
class Dorms extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  IntColumn get travelMinutes => integer().nullable()();

  /// The notes field limits the length. It counts an emoji as one character,
  /// but the database would count it as two or more.
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get status =>
      textEnum<DormStatus>().withDefault(const Constant('newDorm'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// The search list entry this dorm came from (version 2).
  TextColumn get listingId => text().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (travel_minutes IS NULL OR travel_minutes BETWEEN 0 AND 600)',
  ];
}

@DataClassName('DormCostRow')
class DormCosts extends Table {
  IntColumn get dormId =>
      integer().references(Dorms, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<CostType>()();
  IntColumn get centavos => integer()();
  BoolColumn get isIncluded => boolean().withDefault(const Constant(false))();
  BoolColumn get isEstimate => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {dormId, type};

  @override
  List<String> get customConstraints => [
    'CHECK (centavos BETWEEN 0 AND 99999999)',
    "CHECK (is_included = 0 OR (type IN ('water', 'electricity', 'wifi') "
        'AND centavos = 0 AND is_estimate = 0))',
  ];
}

@DataClassName('ChecklistAnswerRow')
class ChecklistAnswers extends Table {
  IntColumn get dormId =>
      integer().references(Dorms, #id, onDelete: KeyAction.cascade)();
  IntColumn get itemNo => integer()();
  BoolColumn get answer => boolean()();

  @override
  Set<Column> get primaryKey => {dormId, itemNo};

  @override
  List<String> get customConstraints => ['CHECK (item_no BETWEEN 1 AND 10)'];
}

@DataClassName('PhotoRow')
class Photos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dormId =>
      integer().references(Dorms, #id, onDelete: KeyAction.cascade)();
  BlobColumn get jpeg => blob()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Remembers which dorm a camera photo is for. Android may close the app while
/// the camera is open. At most one row.
@DataClassName('PendingPhotoRow')
class PendingPhotos extends Table {
  IntColumn get dormId =>
      integer().references(Dorms, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {dormId};
}

/// Companies for an internship or OJT (version 3).
@DataClassName('SavedCompanyRow')
class SavedCompanies extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get listingId => text().nullable().unique()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get field => textEnum<CompanyField>().nullable()();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get link => text().withDefault(const Constant(''))();
  RealColumn get lat => real().nullable()();
  RealColumn get lon => real().nullable()();
  TextColumn get status =>
      textEnum<ApplicationStatus>().withDefault(const Constant('toAsk'))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    Dorms,
    DormCosts,
    ChecklistAnswers,
    Photos,
    PendingPhotos,
    SavedCompanies,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.addColumn(dorms, dorms.listingId);
      if (from < 3) await migrator.createTable(savedCompanies);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA secure_delete = ON');
    },
  );
}

/// Uses the app data folder, because Documents may sync to a cloud service.
QueryExecutor openAppDatabase({String name = 'dorm_finder'}) {
  return driftDatabase(
    name: name,
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
    ),
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
