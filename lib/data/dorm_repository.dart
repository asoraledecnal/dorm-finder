import 'package:drift/drift.dart';

import '../logic/dorm.dart';
import '../logic/input_rules.dart';
import '../logic/saved_company.dart';
import '../search/directory.dart';
import 'database.dart';

class DormPhoto {
  const DormPhoto({required this.id, required this.jpeg});

  final int id;
  final Uint8List jpeg;
}

class PhotoLimitException implements Exception {
  const PhotoLimitException();
}

abstract class DormRepository {
  Stream<List<Dorm>> watchDorms();

  /// Gives null when the dorm does not exist.
  Stream<Dorm?> watchDorm(int id);

  /// Checklist item number to answer. No entry means not checked.
  Stream<Map<int, bool>> watchAnswers(int dormId);

  Stream<List<DormPhoto>> watchPhotos(int dormId);

  /// Saves the dorm and its costs together. Returns the dorm ID. A dorm from
  /// the search list is saved once: a second save returns the first ID.
  Future<int> addDorm(DormDraft draft);

  Future<void> updateDorm(int id, DormDraft draft);

  /// Also deletes the dorm's costs, answers and photos.
  Future<void> deleteDorm(int id);

  Future<void> setStatus(int id, DormStatus status);

  Future<void> saveNotes(int id, String notes);

  /// A null answer means not checked.
  Future<void> setAnswer(int dormId, int itemNo, bool? answer);

  /// Throws [PhotoLimitException] if the dorm already has the most photos.
  Future<void> addPhoto(int dormId, Uint8List jpeg);

  Future<void> deletePhoto(int photoId);

  /// The dorm that an open camera belongs to, or null.
  Future<int?> pendingPhotoDorm();

  Future<void> setPendingPhotoDorm(int? dormId);

  /// Newest first.
  Stream<List<SavedCompany>> watchCompanies();

  /// Saves a company from the search list once. Returns its ID.
  Future<int> saveCompany(Company company);

  /// Adds a company that is not on the search list.
  Future<int> addCompany(String name, {String address = ''});

  Future<void> setCompanyStatus(int id, ApplicationStatus status);

  Future<void> saveCompanyNotes(int id, String notes);

  Future<void> deleteCompany(int id);
}

class DriftDormRepository implements DormRepository {
  DriftDormRepository(this._db);

  final AppDatabase _db;

  JoinedSelectStatement<HasResultSet, dynamic> _dormsWithCosts() =>
      _db.select(_db.dorms).join([
        leftOuterJoin(
          _db.dormCosts,
          _db.dormCosts.dormId.equalsExp(_db.dorms.id),
        ),
      ]);

  @override
  Stream<List<Dorm>> watchDorms() => _dormsWithCosts().watch().map(_toDorms);

  @override
  Stream<Dorm?> watchDorm(int id) {
    final query = _dormsWithCosts()..where(_db.dorms.id.equals(id));
    return query.watch().map((rows) => _toDorms(rows).firstOrNull);
  }

  @override
  Stream<Map<int, bool>> watchAnswers(int dormId) {
    final query = _db.select(_db.checklistAnswers)
      ..where((row) => row.dormId.equals(dormId));
    return query.watch().map(
      (rows) => {for (final row in rows) row.itemNo: row.answer},
    );
  }

  @override
  Stream<List<DormPhoto>> watchPhotos(int dormId) {
    final query = _db.select(_db.photos)
      ..where((row) => row.dormId.equals(dormId))
      ..orderBy([(row) => OrderingTerm.asc(row.id)]);
    return query.watch().map(
      (rows) => [for (final row in rows) DormPhoto(id: row.id, jpeg: row.jpeg)],
    );
  }

  @override
  Future<int> addDorm(DormDraft draft) {
    return _db.transaction(() async {
      if (draft.listingId case final listingId?) {
        // Another tab may have saved it already.
        final saved = await (_db.select(
          _db.dorms,
        )..where((row) => row.listingId.equals(listingId))).get();
        if (saved.isNotEmpty) return saved.first.id;
      }
      final id = await _db
          .into(_db.dorms)
          .insert(
            DormsCompanion.insert(
              name: draft.name,
              travelMinutes: Value(draft.travelMinutes),
              notes: Value(draft.notes),
              listingId: Value(draft.listingId),
            ),
          );
      await _insertCosts(id, draft.costs);
      return id;
    });
  }

  @override
  Future<void> updateDorm(int id, DormDraft draft) {
    return _db.transaction(() async {
      final changed =
          await (_db.update(
            _db.dorms,
          )..where((row) => row.id.equals(id))).write(
            DormsCompanion(
              name: Value(draft.name),
              travelMinutes: Value(draft.travelMinutes),
            ),
          );
      _requireDorm(changed);
      await (_db.delete(
        _db.dormCosts,
      )..where((row) => row.dormId.equals(id))).go();
      await _insertCosts(id, draft.costs);
    });
  }

  Future<void> _insertCosts(int dormId, Map<CostType, Cost> costs) async {
    for (final MapEntry(key: type, value: cost) in costs.entries) {
      await _db
          .into(_db.dormCosts)
          .insert(
            DormCostsCompanion.insert(
              dormId: dormId,
              type: type,
              centavos: cost.centavos,
              isIncluded: Value(cost.isIncluded),
              isEstimate: Value(cost.isEstimate),
            ),
          );
    }
  }

  @override
  Future<void> deleteDorm(int id) async {
    await (_db.delete(_db.dorms)..where((row) => row.id.equals(id))).go();
  }

  @override
  Future<void> setStatus(int id, DormStatus status) =>
      _writeDorm(id, DormsCompanion(status: Value(status)));

  @override
  Future<void> saveNotes(int id, String notes) =>
      _writeDorm(id, DormsCompanion(notes: Value(notes)));

  Future<void> _writeDorm(int id, DormsCompanion values) async {
    _requireDorm(
      await (_db.update(
        _db.dorms,
      )..where((row) => row.id.equals(id))).write(values),
    );
  }

  /// Another tab may have deleted the dorm. Do not report that as saved.
  void _requireDorm(int changedRows) {
    if (changedRows != 1) throw StateError('The dorm no longer exists.');
  }

  @override
  Future<void> setAnswer(int dormId, int itemNo, bool? answer) async {
    if (answer == null) {
      await (_db.delete(_db.checklistAnswers)..where(
            (row) => row.dormId.equals(dormId) & row.itemNo.equals(itemNo),
          ))
          .go();
      return;
    }
    await _db
        .into(_db.checklistAnswers)
        .insertOnConflictUpdate(
          ChecklistAnswersCompanion.insert(
            dormId: dormId,
            itemNo: itemNo,
            answer: answer,
          ),
        );
  }

  @override
  Future<void> addPhoto(int dormId, Uint8List jpeg) {
    return _db.transaction(() async {
      final count = await _db.photos
          .count(where: (row) => row.dormId.equals(dormId))
          .getSingle();
      if (count >= maxPhotos) throw const PhotoLimitException();
      await _db
          .into(_db.photos)
          .insert(PhotosCompanion.insert(dormId: dormId, jpeg: jpeg));
    });
  }

  @override
  Future<void> deletePhoto(int photoId) async {
    await (_db.delete(_db.photos)..where((row) => row.id.equals(photoId))).go();
  }

  @override
  Future<int?> pendingPhotoDorm() async =>
      (await _db.select(_db.pendingPhotos).get()).firstOrNull?.dormId;

  @override
  Future<void> setPendingPhotoDorm(int? dormId) {
    return _db.transaction(() async {
      await _db.delete(_db.pendingPhotos).go();
      if (dormId != null) {
        await _db
            .into(_db.pendingPhotos)
            .insert(PendingPhotosCompanion.insert(dormId: Value(dormId)));
      }
    });
  }

  @override
  Stream<List<SavedCompany>> watchCompanies() {
    final query = _db.select(_db.savedCompanies)
      ..orderBy([(row) => OrderingTerm.desc(row.id)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          SavedCompany(
            id: row.id,
            name: row.name,
            status: row.status,
            listingId: row.listingId,
            field: row.field,
            address: row.address,
            phone: row.phone,
            link: row.link,
            point: switch ((row.lat, row.lon)) {
              (final lat?, final lon?) => (lat: lat, lon: lon),
              _ => null,
            },
            notes: row.notes,
          ),
      ],
    );
  }

  @override
  Future<int> saveCompany(Company company) {
    return _db.transaction(() async {
      final saved = await (_db.select(
        _db.savedCompanies,
      )..where((row) => row.listingId.equals(company.id))).getSingleOrNull();
      if (saved != null) return saved.id;
      return _db
          .into(_db.savedCompanies)
          .insert(
            SavedCompaniesCompanion.insert(
              listingId: Value(company.id),
              name: company.name,
              field: Value(company.field),
              address: Value(company.address),
              phone: Value(company.phone),
              link: Value(company.link),
              lat: Value(company.point.lat),
              lon: Value(company.point.lon),
            ),
          );
    });
  }

  @override
  Future<int> addCompany(String name, {String address = ''}) => _db
      .into(_db.savedCompanies)
      .insert(
        SavedCompaniesCompanion.insert(name: name, address: Value(address)),
      );

  @override
  Future<void> setCompanyStatus(int id, ApplicationStatus status) =>
      _writeCompany(id, SavedCompaniesCompanion(status: Value(status)));

  @override
  Future<void> saveCompanyNotes(int id, String notes) =>
      _writeCompany(id, SavedCompaniesCompanion(notes: Value(notes)));

  Future<void> _writeCompany(int id, SavedCompaniesCompanion values) async {
    final changed = await (_db.update(
      _db.savedCompanies,
    )..where((row) => row.id.equals(id))).write(values);
    if (changed != 1) throw StateError('The company no longer exists.');
  }

  @override
  Future<void> deleteCompany(int id) async {
    await (_db.delete(
      _db.savedCompanies,
    )..where((row) => row.id.equals(id))).go();
  }

  List<Dorm> _toDorms(List<TypedResult> rows) {
    final dormRows = <int, DormRow>{};
    final costsByDorm = <int, Map<CostType, Cost>>{};

    for (final row in rows) {
      final dorm = row.readTable(_db.dorms);
      dormRows[dorm.id] = dorm;
      final costs = costsByDorm.putIfAbsent(dorm.id, () => {});
      final cost = row.readTableOrNull(_db.dormCosts);
      if (cost != null) {
        costs[cost.type] = cost.isIncluded
            ? const Cost.included()
            : Cost.amount(cost.centavos, isEstimate: cost.isEstimate);
      }
    }

    return [
      for (final row in dormRows.values)
        Dorm(
          id: row.id,
          name: row.name,
          travelMinutes: row.travelMinutes,
          status: row.status,
          costs: costsByDorm[row.id]!,
          notes: row.notes,
          listingId: row.listingId,
        ),
    ];
  }
}
