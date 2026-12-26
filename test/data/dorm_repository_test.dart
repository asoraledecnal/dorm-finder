import 'dart:typed_data';

import 'package:dorm_finder/data/database.dart';
import 'package:dorm_finder/data/dorm_repository.dart';
import 'package:dorm_finder/logic/dorm.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftDormRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftDormRepository(database);
  });

  tearDown(() => database.close());

  test('FR-1 saves all fields', () async {
    final id = await repository.addDorm(
      const DormDraft(
        name: 'Dorm A',
        travelMinutes: 25,
        costs: {
          CostType.rent: Cost.amount(350000),
          CostType.water: Cost.included(),
          CostType.electricity: Cost.amount(50000, isEstimate: true),
          CostType.wifi: Cost.amount(40000),
          CostType.fare: Cost.amount(130000),
          CostType.deposit: Cost.amount(350000),
        },
      ),
    );

    final dorm = (await repository.watchDorms().first).single;
    expect(dorm.id, id);
    expect(dorm.name, 'Dorm A');
    expect(dorm.travelMinutes, 25);
    expect(dorm.status, DormStatus.newDorm);
    expect(dorm.costs.length, 6);
    expect(dorm.costs[CostType.rent]!.centavos, 350000);
    expect(dorm.costs[CostType.water]!.isIncluded, isTrue);
    expect(dorm.costs[CostType.electricity]!.centavos, 50000);
    expect(dorm.costs[CostType.electricity]!.isEstimate, isTrue);
    expect(dorm.costs[CostType.wifi]!.centavos, 40000);
    expect(dorm.costs[CostType.fare]!.centavos, 130000);
    expect(dorm.costs[CostType.deposit]!.centavos, 350000);
  });

  test('FR-1 and FR-2 save a dorm with only a name', () async {
    await repository.addDorm(const DormDraft(name: 'Dorm B'));

    final dorm = (await repository.watchDorms().first).single;
    expect(dorm.travelMinutes, isNull);
    expect(dorm.costs, isEmpty);
  });

  test('FR-3 a bad cost saves nothing', () async {
    await expectLater(
      repository.addDorm(
        const DormDraft(
          name: 'Bad amount',
          costs: {CostType.rent: Cost.amount(100000000)},
        ),
      ),
      throwsA(anything),
    );
    expect(await repository.watchDorms().first, isEmpty);
  });

  test('FR-2 rent cannot be included', () async {
    await expectLater(
      repository.addDorm(
        const DormDraft(
          name: 'Bad choice',
          costs: {CostType.rent: Cost.included()},
        ),
      ),
      throwsA(anything),
    );
  });

  Future<int> count(String table) async =>
      (await database.customSelect('SELECT COUNT(*) AS n FROM $table').get())
          .single
          .read<int>('n');

  test('FR-4 an edit replaces the costs and keeps everything else', () async {
    final id = await repository.addDorm(
      const DormDraft(
        name: 'Dorm A',
        costs: {
          CostType.rent: Cost.amount(350000),
          CostType.water: Cost.amount(30000),
        },
      ),
    );
    await repository.saveNotes(id, 'Curfew 10 PM');
    await repository.setStatus(id, DormStatus.visited);
    await repository.updateDorm(
      id,
      const DormDraft(
        name: 'Dorm A2',
        travelMinutes: 5,
        costs: {CostType.rent: Cost.amount(400000)},
      ),
    );

    final dorm = (await repository.watchDorm(id).first)!;
    expect(dorm.name, 'Dorm A2');
    expect(dorm.travelMinutes, 5);
    expect(dorm.costs.keys, [CostType.rent]);
    expect(dorm.costs[CostType.rent]!.centavos, 400000);
    expect(dorm.notes, 'Curfew 10 PM');
    expect(dorm.status, DormStatus.visited);
  });

  test('NFR-9 a failed edit keeps the old values', () async {
    final id = await repository.addDorm(
      const DormDraft(
        name: 'Dorm A',
        costs: {CostType.rent: Cost.amount(350000)},
      ),
    );
    await expectLater(
      repository.updateDorm(
        id,
        const DormDraft(
          name: 'Changed',
          costs: {CostType.rent: Cost.amount(100000000)},
        ),
      ),
      throwsA(anything),
    );
    final dorm = (await repository.watchDorm(id).first)!;
    expect(dorm.name, 'Dorm A');
    expect(dorm.costs[CostType.rent]!.centavos, 350000);
  });

  test('FR-4 delete removes all linked data and no other dorm', () async {
    for (final name in ['Dorm A', 'Dorm B']) {
      final id = await repository.addDorm(
        DormDraft(name: name, costs: const {CostType.rent: Cost.amount(100)}),
      );
      await repository.addPhoto(id, Uint8List.fromList([1, 2, 3]));
      await repository.setAnswer(id, 1, true);
    }
    await repository.setPendingPhotoDorm(1);
    await repository.deleteDorm(1);

    expect(await repository.watchDorm(1).first, isNull);
    expect((await repository.watchDorms().first).single.name, 'Dorm B');
    for (final table in ['dorm_costs', 'photos', 'checklist_answers']) {
      expect(await count(table), 1, reason: table);
    }
    expect(await repository.pendingPhotoDorm(), isNull);
  });

  test('saving to a deleted dorm is an error, not a silent loss', () async {
    await expectLater(repository.saveNotes(99, 'x'), throwsStateError);
    await expectLater(
      repository.setStatus(99, DormStatus.visited),
      throwsStateError,
    );
    await expectLater(repository.setAnswer(99, 1, true), throwsA(anything));
    await expectLater(repository.addPhoto(99, Uint8List(1)), throwsA(anything));
  });

  test('FR-7 refuses a sixth photo', () async {
    final id = await repository.addDorm(const DormDraft(name: 'Dorm A'));
    for (var i = 0; i < 5; i++) {
      await repository.addPhoto(id, Uint8List.fromList([i]));
    }
    await expectLater(
      repository.addPhoto(id, Uint8List.fromList([5])),
      throwsA(isA<PhotoLimitException>()),
    );
    final photos = await repository.watchPhotos(id).first;
    expect([for (final photo in photos) photo.jpeg.single], [0, 1, 2, 3, 4]);

    await repository.deletePhoto(photos.first.id);
    expect(await repository.watchPhotos(id).first, hasLength(4));
  });

  test('FR-10 answers can be changed and cleared', () async {
    final id = await repository.addDorm(const DormDraft(name: 'Dorm A'));
    await repository.setAnswer(id, 1, true);
    await repository.setAnswer(id, 2, false);
    await repository.setAnswer(id, 1, false);
    expect(await repository.watchAnswers(id).first, {1: false, 2: false});
    await repository.setAnswer(id, 1, null);
    expect(await repository.watchAnswers(id).first, {2: false});
    await expectLater(repository.setAnswer(id, 11, true), throwsA(anything));
  });

  test('S-06 special text is saved as plain text', () async {
    const text = "<b>Test</b>'; DROP TABLE dorms;--";
    final id = await repository.addDorm(const DormDraft(name: text));
    await repository.saveNotes(id, '$text 🏠');
    final dorm = (await repository.watchDorms().first).single;
    expect(dorm.name, text);
    expect(dorm.notes, '$text 🏠');
  });
}
