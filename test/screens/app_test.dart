import 'package:dorm_finder/app.dart';
import 'package:dorm_finder/data/database.dart';
import 'package:dorm_finder/data/dorm_repository.dart';
import 'package:dorm_finder/dev/main_test_build.dart' show FailingRepository;
import 'package:dorm_finder/logic/dorm.dart';
import 'package:dorm_finder/photos/photo_service.dart';
import 'package:dorm_finder/search/directory.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class FakePicker extends PhotoPicker {
  FakePicker({this.next, this.lost});

  XFile? next;
  final XFile? lost;

  @override
  bool get hasCamera => true;
  @override
  Future<XFile?> pick({required bool camera}) async => next;
  @override
  Future<XFile?> lostPhoto() async => lost;
}

XFile photoFile() =>
    XFile.fromData(img.encodeJpg(img.Image(width: 20, height: 20)));

const dormA = DormDraft(
  name: 'Dorm A',
  travelMinutes: 25,
  costs: {
    CostType.rent: Cost.amount(350000),
    CostType.water: Cost.amount(30000),
    CostType.electricity: Cost.amount(50000, isEstimate: true),
    CostType.wifi: Cost.amount(40000),
    CostType.fare: Cost.amount(130000),
    CostType.deposit: Cost.amount(350000),
  },
);
const dormB = DormDraft(
  name: 'Dorm B',
  travelMinutes: 15,
  costs: {
    CostType.rent: Cost.amount(450000),
    CostType.water: Cost.included(),
    CostType.electricity: Cost.included(),
    CostType.wifi: Cost.included(),
    CostType.fare: Cost.amount(30000),
  },
);

late AppDatabase database;
late DriftDormRepository repository;

Future<void> start(
  WidgetTester tester, {
  DormRepository? using,
  PhotoPicker? picker,
}) async {
  await tester.pumpWidget(
    DormFinderApp(
      repository: using ?? repository,
      picker: picker ?? FakePicker(),
      loadDirectory: () async =>
          const Directory(dorms: [], places: [], date: '2026-12-27'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Saved'));
  await tester.pumpAndSettle();
  // Close the app before the database, so no database timer is left.
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> enter(WidgetTester tester, String key, String text) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pumpAndSettle();
}

bool selected(WidgetTester tester, String key) =>
    tester.widget<ChoiceChip>(find.byKey(Key(key))).selected;

void main() {
  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftDormRepository(database);
  });
  tearDown(() => database.close());

  testWidgets('FR-18 and FR-19 first screen and About', (tester) async {
    await start(tester);
    expect(find.textContaining('No saved dorms yet'), findsOneWidget);
    await tester.tap(find.byTooltip('About and privacy').last);
    await tester.pumpAndSettle();
    for (final text in [
      'Dorm details, photos, notes and checklists',
      'Only on this device',
      'does not sync',
      'Nobody receives your saved dorms',
      'It is lost if you lose the device',
      'Delete a dorm or company in the app',
      'Ask before you take photos',
      'not separately encrypted',
      'IP addresses',
      'only when you tap',
      'Open Database License',
    ]) {
      expect(find.textContaining(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('FR-1, FR-2, FR-6 and FR-12 add a dorm', (tester) async {
    await start(tester);
    await tapText(tester, 'Add dorm');
    for (final type in CostType.values) {
      expect(
        find.byKey(Key('${type.name}_included')),
        type.canBeIncluded ? findsOneWidget : findsNothing,
      );
    }
    await enter(tester, 'name_field', 'Dorm X');
    await enter(tester, 'rent_field', '4,500');
    await tapKey(tester, 'water_included');
    await tapKey(tester, 'electricity_included');
    await tapKey(tester, 'wifi_included');
    await tapKey(tester, 'fare_helper');
    await enter(tester, 'daily_fare', '60');
    await enter(tester, 'travel_days', '32');
    await tapKey(tester, 'use_fare');
    expect(find.textContaining('0 to 31 days'), findsOneWidget);
    await enter(tester, 'travel_days', '22');
    await tapKey(tester, 'use_fare');
    await tapKey(tester, 'save_button');

    // The dorm page opens after Save.
    expect(find.text('₱5,820'), findsOneWidget);
    expect(find.text('₱1,320'), findsOneWidget);
    expect(find.text('Included in rent'), findsNWidgets(3));
    expect(find.text('Unknown'), findsNWidgets(2)); // deposit, travel time
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Dorm X'), findsOneWidget);
    expect(find.text('₱5,820'), findsOneWidget);
  });

  testWidgets('FR-3 bad input does not save', (tester) async {
    await start(tester);
    await tapText(tester, 'Add dorm');
    await enter(tester, 'name_field', 'Dorm A');
    await enter(tester, 'rent_field', '-1');
    await enter(tester, 'travel_field', '601');
    await tapKey(tester, 'save_button');
    expect(find.text('Enter an amount like 3500 or 3500.50.'), findsOneWidget);
    expect(find.text('Enter a whole number from 0 to 600.'), findsOneWidget);
    expect(find.text('Edit dorm'), findsNothing);
    expect(find.text('Add dorm'), findsOneWidget);
  });

  testWidgets('FR-4 edit, stay, leave and delete', (tester) async {
    await repository.addDorm(dormA);
    await start(tester);
    await tapText(tester, 'Dorm A');
    expect(find.text('₱6,000 · estimate'), findsOneWidget); // FR-5
    expect(find.text('₱500 · estimate'), findsOneWidget);

    await tapKey(tester, 'edit_dorm');
    await enter(tester, 'rent_field', '4000');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, 'Stay');
    expect(find.text('4000'), findsOneWidget);
    await tapKey(tester, 'save_button');
    expect(find.text('₱6,500 · estimate'), findsOneWidget);

    await tapKey(tester, 'delete_dorm');
    await tapText(tester, 'Keep');
    expect(find.text('₱6,500 · estimate'), findsOneWidget);
    await tapKey(tester, 'delete_dorm');
    await tapText(tester, 'Delete');
    expect(find.textContaining('No saved dorms yet'), findsOneWidget);
  });

  testWidgets('FR-9 notes save, and leaving asks first', (tester) async {
    final id = await repository.addDorm(dormA);
    await start(tester);
    await tapText(tester, 'Dorm A');
    await enter(tester, 'notes_field', 'a' * 2001);
    await tapKey(tester, 'save_notes');
    final dorm = await tester.runAsync(() => repository.watchDorm(id).first);
    expect(dorm!.notes.length, 2000);

    await enter(tester, 'notes_field', 'changed');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tapText(tester, 'Leave');
    await tapText(tester, 'Dorm A');
    expect(find.text('a' * 2000), findsOneWidget);
  });

  testWidgets('FR-10, FR-11 and FR-17 checklist and status', (tester) async {
    await repository.addDorm(dormA);
    await start(tester);
    await tapText(tester, 'Dorm A');
    expect(find.text('0 of 10 checked'), findsOneWidget);
    expect(selected(tester, 'status_newDorm'), isTrue);
    await tapKey(tester, 'item_1_true');
    await tapKey(tester, 'item_6_false');
    expect(find.text('2 of 10 checked'), findsOneWidget);
    await tapKey(tester, 'item_1_null');
    expect(find.text('1 of 10 checked'), findsOneWidget);
    await tapKey(tester, 'status_rejected');
    expect(selected(tester, 'status_rejected'), isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Status: Rejected'), findsOneWidget);
    await tapKey(tester, 'hide_rejected'); // FR-16
    expect(find.text('Dorm A'), findsNothing);
    expect(find.textContaining('All your dorms are rejected'), findsOneWidget);
  });

  testWidgets('FR-14 and FR-15 table on wide screens only', (tester) async {
    await repository.addDorm(dormA);
    await repository.addDorm(dormB);
    addTearDown(tester.view.reset);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(840, 900);
    await start(tester);
    expect(find.byType(Table), findsOneWidget);
    expect(find.text('₱4,800'), findsOneWidget);
    expect(find.text('15 min one way'), findsOneWidget);
    expect(find.text('₱3,500'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Dorm B')).dy,
      lessThan(tester.getTopLeft(find.text('Dorm A')).dy),
    );
    tester.view.physicalSize = const Size(839, 900);
    await tester.pumpAndSettle();
    expect(find.byType(Table), findsNothing);
  });

  testWidgets('FR-7 and FR-8 add, open and delete a photo', (tester) async {
    await repository.addDorm(dormA);
    final picker = FakePicker();
    await start(tester, picker: picker);
    await tapText(tester, 'Dorm A');
    await tapKey(tester, 'choose_photo'); // cancelled
    expect(find.text('Photos (0 of 5)'), findsOneWidget);

    picker.next = photoFile();
    for (var i = 1; i <= 5; i++) {
      final key = i.isOdd ? 'choose_photo' : 'take_photo';
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(Key(key)));
        for (var n = 0; n < 200; n++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
          if (find.text('Photos ($i of 5)').evaluate().isNotEmpty &&
              find.text('Adding photo...').evaluate().isEmpty) {
            break;
          }
        }
      });
      expect(find.text('Photos ($i of 5)'), findsOneWidget);
    }
    expect(find.byKey(const Key('choose_photo')), findsNothing);
    await tapKey(tester, 'photo_0');
    await tapKey(tester, 'delete_photo');
    await tapText(tester, 'Delete');
    expect(find.text('Photos (4 of 5)'), findsOneWidget);
  });

  testWidgets('F-32 recovers a photo after Android closed the app', (
    tester,
  ) async {
    final id = await repository.addDorm(dormA);
    await repository.setPendingPhotoDorm(id);
    await tester.runAsync(() async {
      final service = PhotoService(repository, FakePicker(lost: photoFile()));
      expect(await service.recoverLostPhoto(), isTrue);
      expect(await repository.watchPhotos(id).first, hasLength(1));
      expect(await service.recoverLostPhoto(), isFalse);
    });
  });

  testWidgets('NFR-9 every failed save shows an error and keeps the text', (
    tester,
  ) async {
    await repository.addDorm(dormA);
    await start(tester, using: FailingRepository(database));
    await tapText(tester, 'Add dorm');
    await enter(tester, 'name_field', 'New one');
    await tapKey(tester, 'save_button');
    expect(find.textContaining('Your text is still here'), findsOneWidget);
    expect(find.text('New one'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, 'Leave');

    await tapText(tester, 'Dorm A');
    await tapKey(tester, 'status_visited');
    expect(find.text('Could not save. Try again.'), findsOneWidget);
    expect(selected(tester, 'status_newDorm'), isTrue);
    await tapKey(tester, 'item_1_true');
    expect(selected(tester, 'item_1_null'), isTrue);
    await tapKey(tester, 'delete_dorm');
    await tapText(tester, 'Delete');
    expect(find.text('Could not delete. Try again.'), findsOneWidget);
    await enter(tester, 'notes_field', 'my notes');
    await tapKey(tester, 'save_notes');
    expect(find.textContaining('Your text is still here'), findsOneWidget);
    expect(find.text('my notes'), findsOneWidget);
  });

  testWidgets('NFR-10 every screen fits 360 px at 200% text', (tester) async {
    await repository.addDorm(
      DormDraft(name: 'Long name ' * 10, costs: dormA.costs),
    );
    await repository.addDorm(const DormDraft(name: 'Name only'));
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    // A layout that does not fit makes the test fail by itself.
    await start(tester);
    await tapText(tester, 'Add dorm');
    await tapKey(tester, 'fare_helper');
    await tapText(tester, 'Cancel');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('About and privacy').last);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('Long name').first);
    await tester.pumpAndSettle();
    // Tap the top. The Add button can cover the middle of a long name.
    await tester.tapAt(
      tester.getTopLeft(find.textContaining('Long name').first) +
          const Offset(20, 20),
    );
    await tester.pumpAndSettle();
    await tapKey(tester, 'item_10_true');
    await tapKey(tester, 'delete_dorm');
    await tapText(tester, 'Keep');
  });
}
