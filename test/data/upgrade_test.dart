import 'package:dorm_finder/data/database.dart';
import 'package:dorm_finder/data/dorm_repository.dart';
import 'package:dorm_finder/logic/dorm.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dorms saved in 0.9 are still there after the upgrade', () async {
    // The dorms and costs tables as version 0.9 made them.
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(
            'CREATE TABLE dorms (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
            'name TEXT NOT NULL, travel_minutes INTEGER NULL, '
            "notes TEXT NOT NULL DEFAULT '', "
            "status TEXT NOT NULL DEFAULT 'newDorm', "
            'created_at INTEGER NOT NULL DEFAULT 0)',
          )
          ..execute(
            'CREATE TABLE dorm_costs (dorm_id INTEGER NOT NULL REFERENCES dorms '
            '(id) ON DELETE CASCADE, type TEXT NOT NULL, centavos INTEGER NOT '
            'NULL, is_included INTEGER NOT NULL DEFAULT 0, is_estimate INTEGER '
            'NOT NULL DEFAULT 0, PRIMARY KEY (dorm_id, type))',
          )
          ..execute("INSERT INTO dorms (name, notes) VALUES ('Old', 'mine')")
          ..execute("INSERT INTO dorm_costs VALUES (1, 'rent', 350000, 0, 0)")
          ..execute('PRAGMA user_version = 1'),
      ),
    );
    addTearDown(db.close);
    final repository = DriftDormRepository(db);
    final old = (await repository.watchDorms().first).single;
    expect((old.name, old.notes, old.listingId), ('Old', 'mine', null));
    expect(old.costs[CostType.rent]!.centavos, 350000);

    const draft = DormDraft(name: 'Listed', listingId: 'n1', notes: 'Phone: 1');
    final id = await repository.addDorm(draft);
    expect(await repository.addDorm(draft), id);
    expect(await repository.watchDorms().first, hasLength(2));

    // An edit keeps the link to the list and the notes.
    await repository.updateDorm(id, const DormDraft(name: 'Renamed'));
    final saved = (await repository.watchDorm(id).first)!;
    expect(
      (saved.name, saved.listingId, saved.notes),
      ('Renamed', 'n1', 'Phone: 1'),
    );
  });

  test('0.11 dorms are kept, and companies can be saved after it', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(
            'CREATE TABLE dorms (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
            'name TEXT NOT NULL, travel_minutes INTEGER NULL, '
            "notes TEXT NOT NULL DEFAULT '', "
            "status TEXT NOT NULL DEFAULT 'newDorm', "
            'created_at INTEGER NOT NULL DEFAULT 0, listing_id TEXT NULL)',
          )
          ..execute(
            'CREATE TABLE dorm_costs (dorm_id INTEGER NOT NULL REFERENCES dorms '
            '(id) ON DELETE CASCADE, type TEXT NOT NULL, centavos INTEGER NOT '
            'NULL, is_included INTEGER NOT NULL DEFAULT 0, is_estimate INTEGER '
            'NOT NULL DEFAULT 0, PRIMARY KEY (dorm_id, type))',
          )
          ..execute(
            "INSERT INTO dorms (name, notes, listing_id) VALUES ('Old', 'x', 'n7')",
          )
          ..execute('PRAGMA user_version = 2'),
      ),
    );
    addTearDown(db.close);
    final repository = DriftDormRepository(db);
    final old = (await repository.watchDorms().first).single;
    expect((old.name, old.notes, old.listingId), ('Old', 'x', 'n7'));
    await repository.addCompany('My company');
    expect(await repository.watchCompanies().first, hasLength(1));
  });
}
