import 'dart:async';

import 'package:dorm_finder/app.dart';
import 'package:dorm_finder/data/database.dart';
import 'package:dorm_finder/data/dorm_repository.dart';
import 'package:dorm_finder/dev/main_test_build.dart' show FailingRepository;
import 'package:dorm_finder/screens/city_photos.dart';
import 'package:dorm_finder/search/directory.dart';
import 'package:dorm_finder/search/locator.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeLocator extends Locator {
  FakeLocator({this.point, this.problem, this.wait, this.accuracy = 20});

  final double accuracy;

  final GeoPoint? point;
  LocationProblem? problem;
  final Completer<void>? wait;
  int calls = 0;

  @override
  Future<Fix> current() async {
    calls++;
    await wait?.future;
    if (problem case final problem?) throw LocationException(problem);
    return (point: point!, accuracy: accuracy);
  }
}

const school = (lat: 14.60, lon: 121.00);
final directory = Directory(
  date: '2026-12-27',
  companies: const [
    Company(
      id: 'n9',
      name: 'Test Software Inc.',
      field: CompanyField.it,
      town: 'Manila',
      phone: '+63 900 000 0001',
      link: 'https://example.com/jobs',
      point: (lat: 14.602, lon: 121.00),
    ),
    Company(
      id: 'n8',
      name: 'Test Builders',
      field: CompanyField.engineering,
      point: (lat: 14.61, lon: 121.00),
    ),
  ],
  dorms: [
    ListedDorm(id: 'n2', name: 'Far Dorm', point: (lat: 14.63, lon: 121.00)),
    ListedDorm(
      id: 'n1',
      name: 'Near Dorm',
      street: '1 Test Street',
      town: 'Manila',
      phone: '+63 900 000 0000',
      point: (lat: 14.601, lon: 121.00),
    ),
    ListedDorm(id: 'n3', name: 'Cebu Dorm', point: (lat: 10.3, lon: 123.9)),
  ],
  places: [
    Place(
      kind: PlaceKind.school,
      name: 'Test State University',
      otherNames: '',
      town: 'Manila',
      point: school,
    ),
    Place(
      kind: PlaceKind.town,
      name: 'Basco',
      otherNames: '',
      town: 'Batanes',
      point: (lat: 20.4, lon: 121.9),
    ),
  ],
);

late AppDatabase database;

Future<void> start(
  WidgetTester tester, {
  Locator? locator,
  DormRepository? using,
  Future<Directory> Function()? load,
}) async {
  await tester.pumpWidget(
    DormFinderApp(
      repository: using ?? DriftDormRepository(database),
      locator: locator ?? FakeLocator(point: school),
      loadDirectory: load ?? () async => directory,
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}

Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('search_field')), text);
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Finder key(String name) => find.byKey(Key(name));

void main() {
  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  testWidgets('the search bar is on the first screen, and no GPS is read', (
    tester,
  ) async {
    final locator = FakeLocator(point: school);
    await start(tester, locator: locator);
    expect(key('search_field').hitTestable(), findsOneWidget);
    expect(key('near_me').hitTestable(), findsOneWidget);
    expect(locator.calls, 0);
  });

  testWidgets('search a school, change the distance, open and save a dorm', (
    tester,
  ) async {
    await start(tester);
    await type(tester, 'tsu');
    await tap(tester, find.text('Test State University'));
    expect(
      find.text('2 dorms within 5 km of Test State University'),
      findsOneWidget,
    );
    // Two columns at this width, so the nearest is on the left.
    expect(
      tester.getTopLeft(find.text('Near Dorm')).dx,
      lessThan(tester.getTopLeft(find.text('Far Dorm')).dx),
    );
    await tap(tester, key('radius_2'));
    expect(find.text('Far Dorm'), findsNothing);

    await tap(tester, find.text('Near Dorm'));
    expect(find.text('No price listed. Ask the dorm.'), findsOneWidget);
    expect(find.text('100 m from Test State University'), findsOneWidget);
    expect(key('call'), findsOneWidget);
    await tap(tester, key('save_listed'));
    expect(key('save_listed'), findsNothing);
    await tap(tester, key('open_saved'));
    expect(find.textContaining('Address: 1 Test Street'), findsOneWidget);
    expect(find.text('Incomplete: rent'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Saved')), findsWidgets);
    await tap(tester, find.text('Saved'));
    expect(find.text('Near Dorm').hitTestable(), findsOneWidget);
  });

  testWidgets('dorms near me', (tester) async {
    final locator = FakeLocator(point: school);
    await start(tester, locator: locator);
    await tap(tester, key('near_me'));
    expect(locator.calls, 1);
    expect(find.text('2 dorms within 5 km of you'), findsOneWidget);
  });

  testWidgets('every location problem is explained, and search still works', (
    tester,
  ) async {
    final locator = FakeLocator();
    await start(tester, locator: locator);
    for (final problem in LocationProblem.values) {
      locator.problem = problem;
      await tap(tester, key('near_me'));
      expect(find.text(problem.message), findsOneWidget);
      expect(
        find.text('Open Settings'),
        problem == LocationProblem.blocked ? findsOneWidget : findsNothing,
      );
    }
    await type(tester, 'test state');
    await tap(tester, find.text('Test State University'));
    expect(find.text('Near Dorm'), findsOneWidget);
  });

  testWidgets('a slow location does not replace a newer search', (
    tester,
  ) async {
    final wait = Completer<void>();
    await start(
      tester,
      locator: FakeLocator(point: school, wait: wait),
    );
    await tester.tap(key('near_me'));
    await tester.pump();
    expect(find.text('Finding you...'), findsOneWidget);
    await tester.enterText(key('search_field'), 'basco');
    await tester.pump();
    wait.complete();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Basco'));
    expect(find.text('No dorms within 5 km of Basco'), findsOneWidget);
    // The nearest dorms are still offered.
    expect(find.textContaining('the nearest ones on the list'), findsOneWidget);
    expect(find.text('Far Dorm'), findsOneWidget);
  });

  testWidgets('a late location error does not cover a newer search', (
    tester,
  ) async {
    final wait = Completer<void>();
    await start(
      tester,
      locator: FakeLocator(problem: LocationProblem.failed, wait: wait),
    );
    await tester.tap(key('near_me'));
    await tester.pump();
    await tester.enterText(key('search_field'), 'basco');
    await tester.pump();
    wait.complete();
    await tester.pumpAndSettle();
    expect(find.text(LocationProblem.failed.message), findsNothing);
  });

  testWidgets('an approximate location is called approximate', (tester) async {
    await start(tester, locator: FakeLocator(point: school, accuracy: 2000));
    await tap(tester, key('near_me'));
    expect(find.textContaining('off by about 2.0 km'), findsOneWidget);
  });

  testWidgets('results start at the top after scrolled suggestions', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    final many = Directory(
      date: '',
      dorms: [
        for (var i = 0; i < 45; i++)
          ListedDorm(
            id: 'n$i',
            name: 'Dorm number $i',
            point: (lat: 14.60 + i / 10000, lon: 121.00),
          ),
      ],
      places: [
        for (var i = 0; i < 20; i++)
          Place(
            kind: PlaceKind.school,
            name: 'Campus $i',
            otherNames: '',
            town: 'Manila',
            point: school,
          ),
      ],
    );
    await start(tester, load: () async => many);
    await type(tester, 'campus');
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Campus').hitTestable().last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('45 dorms within 5 km').hitTestable(),
      findsOneWidget,
    );
    expect(find.text('Dorm number 19'), findsOneWidget);
    expect(find.text('Dorm number 20'), findsNothing);
    await tap(tester, key('show_more'));
    expect(find.text('Dorm number 39'), findsOneWidget);

    // The map credit and controls are on the screen, above the tabs.
    await tester.drag(find.byType(ListView).first, const Offset(0, 9000));
    await tester.pumpAndSettle();
    await tap(tester, key('toggle_map'));
    expect(
      find.text('© OpenStreetMap contributors').hitTestable(),
      findsOneWidget,
    );
    // Pins on top of each other open a list to choose from.
    await tester.tap(find.byIcon(Icons.location_on).last);
    await tester.pumpAndSettle();
    expect(find.textContaining('dorms here'), findsOneWidget);
    await tester.tap(find.text('Dorm number 1'));
    await tester.pumpAndSettle();
    expect(find.text('No price listed. Ask the dorm.'), findsOneWidget);
  });

  testWidgets('back on Saved returns to Search', (tester) async {
    await start(tester);
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(key('search_field').hitTestable(), findsOneWidget);
  });

  testWidgets('no match, clear and the back button', (tester) async {
    await start(tester);
    await type(tester, 'zzzz');
    expect(find.textContaining('No match'), findsOneWidget);
    await tap(tester, find.byTooltip('Clear search'));
    expect(find.textContaining('No match'), findsNothing);
    await type(tester, 'basco');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(key('search_field')).controller!.text,
      isEmpty,
    );
    await type(tester, 'cebu dorm');
    await tap(tester, find.text('Cebu Dorm'));
    expect(find.text('No address listed. Use the map.'), findsOneWidget);
  });

  testWidgets('a failed load can be tried again', (tester) async {
    var tries = 0;
    await start(
      tester,
      load: () async => ++tries == 1 ? throw StateError('x') : directory,
    );
    await tap(tester, find.text('Try again'));
    expect(find.textContaining('3 dorms and boarding houses'), findsOneWidget);
  });

  testWidgets('a failed save says so', (tester) async {
    await start(tester, using: FailingRepository(database));
    await type(tester, 'cebu dorm');
    await tap(tester, find.text('Cebu Dorm'));
    await tap(tester, key('save_listed'));
    expect(find.text('Could not save. Try again.'), findsOneWidget);
    expect(key('save_listed'), findsOneWidget);
  });

  testWidgets('search screens fit 360 px at 200% text, light and dark', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    for (final mode in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = mode;
      await start(tester);
      await type(tester, 'test');
      await tap(tester, find.text('Test State University'));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tap(tester, find.text('Near Dorm'));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the map opens, shows the credit and survives no internet', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, key('near_me'));
    await tap(tester, key('toggle_map'));
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsWidgets);
    await tester.drag(find.byIcon(Icons.my_location).last, const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('type a field and place, open a company, find dorms near it', (
    tester,
  ) async {
    await start(tester);
    await type(tester, 'IT company OJT near test state');
    expect(find.text('Find IT and telecom companies near:'), findsOneWidget);
    await tap(tester, find.text('Test State University'));
    expect(
      find.text('1 company within 5 km of Test State University'),
      findsOneWidget,
    );
    expect(find.text('Test Builders'), findsNothing);
    expect(find.text('2 dorms within 5 km'), findsOneWidget);
    await tap(tester, key('field_all'));
    expect(find.text('Test Builders'), findsOneWidget);

    await tap(tester, find.text('Test Software Inc.'));
    expect(find.text('OJT: not known. Ask the company.'), findsOneWidget);
    expect(find.text('Open example.com'), findsOneWidget);
    expect(key('call'), findsOneWidget);
    await tap(tester, key('dorms_near_company'));
    expect(
      find.text('2 dorms within 5 km of Test Software Inc.'),
      findsOneWidget,
    );
    expect(find.text('Near Dorm'), findsOneWidget);
  });

  testWidgets('switch between dorms and companies, and use GPS', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Internships'));
    expect(
      find.text('Find a company for your internship or OJT'),
      findsOneWidget,
    );
    await tap(tester, find.text('Companies near me'));
    expect(find.text('2 companies within 5 km of you'), findsOneWidget);
    await tap(tester, key('field_media'));
    expect(find.text('No companies within 5 km of you'), findsOneWidget);
    expect(find.textContaining('Try a wider distance'), findsOneWidget);
    await tap(tester, find.text('Dorms'));
    expect(find.text('2 dorms within 5 km of you'), findsOneWidget);
  });

  testWidgets('a search without a place asks for one', (tester) async {
    await start(tester);
    await type(tester, 'it company');
    expect(find.textContaining('Where? Add a city'), findsOneWidget);
    await type(tester, 'ojt zzzz');
    expect(find.textContaining('No match'), findsOneWidget);
  });

  testWidgets('companies on the map open their page', (tester) async {
    await start(tester);
    await type(tester, 'software ojt test state');
    await tap(tester, find.text('Test State University'));
    await tap(tester, key('toggle_map'));
    await tester.tap(find.byIcon(Icons.location_on).last);
    await tester.pumpAndSettle();
    expect(find.text('OJT: not known. Ask the company.'), findsOneWidget);
  });

  testWidgets('company screens fit 360 px at 200% text, light and dark', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    for (final mode in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = mode;
      await start(tester);
      await type(tester, 'ojt test state');
      await tap(tester, find.text('Test State University'));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tap(tester, find.text('Test Software Inc.'));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    }
  });

  Future<void> openTestCompany(WidgetTester tester) async {
    await type(tester, 'it ojt test state');
    await tap(tester, find.text('Test State University'));
    await tap(tester, find.text('Test Software Inc.'));
  }

  testWidgets('save a company, set its status and notes, find dorms near it', (
    tester,
  ) async {
    await start(tester);
    await openTestCompany(tester);
    await tap(tester, key('save_listed_company'));
    expect(find.text('Saved. Status: To ask'), findsOneWidget);
    await tap(tester, key('open_saved_company'));
    await tap(tester, key('company_applied'));
    await tester.enterText(key('company_notes'), 'Sent my CV');
    await tester.pumpAndSettle();

    // Unsaved notes are not lost without a question.
    await tap(tester, key('dorms_near_saved_company'));
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tap(tester, find.text('Stay'));
    await tap(tester, key('save_company_notes'));
    expect(find.text('Notes saved.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Saved. Status: Applied'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bookmark).hitTestable(), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Companies').hitTestable());
    expect(find.text('Status: Applied'), findsOneWidget);
    await tap(tester, key('show_accepted'));
    expect(find.text('No companies with this status.'), findsOneWidget);
    await tap(tester, key('show_applied'));
    await tap(tester, find.text('Test Software Inc.').hitTestable());
    expect(find.text('Sent my CV'), findsOneWidget);
    await tap(tester, key('dorms_near_saved_company'));
    expect(
      find.text('2 dorms within 5 km of Test Software Inc.').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('add a company by hand, then delete it', (tester) async {
    await start(tester);
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Companies').hitTestable());
    expect(find.textContaining('No saved companies yet'), findsOneWidget);
    await tap(tester, find.text('Add company'));
    await tap(tester, key('save_company'));
    expect(find.text('Enter the company name.'), findsOneWidget);
    await tester.enterText(key('company_name'), 'x' * 101);
    await tap(tester, key('save_company'));
    expect(find.textContaining('characters or fewer'), findsOneWidget);
    await tester.enterText(key('company_name'), '  My Uncle Trading ');
    await tap(tester, key('save_company'));
    expect(find.text('My Uncle Trading'), findsOneWidget);
    // It has no place, so nothing that needs one is offered.
    expect(key('dorms_near_saved_company'), findsNothing);
    expect(key('directions'), findsNothing);

    await tap(tester, key('delete_company'));
    await tap(tester, find.text('Keep'));
    expect(find.text('My Uncle Trading'), findsOneWidget);
    await tap(tester, key('delete_company'));
    await tap(tester, find.text('Delete'));
    expect(find.textContaining('No saved companies yet'), findsOneWidget);
    await tap(tester, key('go_to_company_search'));
    expect(
      find.text('Find a company for your internship or OJT').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('failed company saves say so and keep the text', (tester) async {
    final id = await DriftDormRepository(database).addCompany('Kept Inc.');
    expect(id, 1);
    await start(tester, using: FailingRepository(database));
    await openTestCompany(tester);
    await tap(tester, key('save_listed_company'));
    expect(find.text('Could not save. Try again.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Companies').hitTestable());
    await tap(tester, find.text('Kept Inc.'));
    await tap(tester, key('company_accepted'));
    expect(tester.widget<ChoiceChip>(key('company_toAsk')).selected, isTrue);
    await tester.enterText(key('company_notes'), 'my text');
    await tester.pumpAndSettle();
    await tap(tester, key('save_company_notes'));
    expect(find.text('my text'), findsOneWidget);
    await tap(tester, key('delete_company'));
    await tap(tester, find.text('Delete'));
    expect(find.text('Kept Inc.'), findsOneWidget);
  });

  testWidgets('saved companies fit 360 px at 200% text, light and dark', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await DriftDormRepository(database).saveCompany(directory.companies.first);
    for (final mode in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = mode;
      await start(tester);
      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Companies').hitTestable());
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.drag(
        find.byType(ListView).hitTestable().first,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('Test Software Inc.').hitTestable());
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('every city photo loads and has its credit', (tester) async {
    addTearDown(tester.view.reset);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 4000);
    for (final photo in [headerPhoto, ...cityPhotos.values]) {
      final data = await rootBundle.load(photo.asset);
      expect(data.lengthInBytes, inInclusiveRange(10000, 200000));
      expect(photo.author, isNotEmpty);
      expect(photo.licenseLink, startsWith('https://creativecommons.org/'));
      expect(photo.source, startsWith('https://commons.wikimedia.org/wiki/'));
    }
    await start(tester);
    await tester.tap(find.byTooltip('About and privacy'));
    await tester.pumpAndSettle();
    await tap(tester, key('photo_credits'));
    expect(find.text('Original photo'), findsNWidgets(cityPhotos.length + 1));
    expect(find.text('By Florante A. Cruz'), findsOneWidget);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('it says where the distance starts and which town GPS found', (
    tester,
  ) async {
    final makati = Place(
      kind: PlaceKind.town,
      name: 'Testville',
      otherNames: '',
      town: 'Test Province',
      point: school,
    );
    final towns = Directory(
      dorms: directory.dorms,
      places: [makati],
      companies: directory.companies,
      date: '',
    );
    await start(
      tester,
      load: () async => towns,
      locator: FakeLocator(point: school),
    );
    await type(tester, 'testville');
    await tap(tester, find.text('Testville').last);
    expect(find.textContaining('from the center of Testville'), findsWidgets);
    expect(find.textContaining(' away'), findsNothing);
    expect(key('found_near'), findsNothing);

    await tap(tester, key('near_me'));
    expect(find.textContaining('m from you'), findsWidgets);
    expect(
      find.textContaining('you are near Testville, Test Province'),
      findsOneWidget,
    );
  });

  test('the nearest town is found, but not one that is far', () {
    Place town(String name, double lat) => Place(
      kind: PlaceKind.town,
      name: name,
      otherNames: '',
      town: '',
      point: (lat: lat, lon: 121.15),
    );
    final towns = [town('Lipa', 13.94), town('Santo Tomas', 14.108)];
    expect(nearestTown(towns, (lat: 14.1, lon: 121.15))?.name, 'Santo Tomas');
    expect(nearestTown(towns, (lat: 13.95, lon: 121.15))?.name, 'Lipa');
    expect(nearestTown(towns, (lat: 16, lon: 121.15)), isNull);
  });

  test(
    'places around a point decide its town, not only the nearest center',
    () {
      Place place(PlaceKind kind, String name, String town, double lat) =>
          Place(
            kind: kind,
            name: name,
            otherNames: '',
            town: town,
            point: (lat: lat, lon: 121.05),
          );
      final places = [
        place(PlaceKind.town, 'Big City', 'Province', 14.70),
        place(PlaceKind.town, 'Small Town', 'Province', 14.60),
        place(PlaceKind.landmark, 'Mall', 'Big City', 14.621),
        place(PlaceKind.landmark, 'Hall', 'Big City', 14.622),
        place(PlaceKind.work, 'Office', 'near Small Town', 14.6201),
        place(PlaceKind.landmark, 'Chapel', 'Small Town', 14.60),
      ];
      const point = (lat: 14.62, lon: 121.05);
      expect(nearestTown(places, point)?.name, 'Big City');
      expect(nearestTown(places.take(2).toList(), point)?.name, 'Small Town');
      // No place knows that it is in Small Town, so its border is missing.
      expect(nearestTown(places.take(5).toList(), point)?.name, 'Small Town');
    },
  );

  test('a town comes before a popular school with its name in it', () {
    Place place(PlaceKind kind, String name) => Place(
      kind: kind,
      name: name,
      otherNames: 'NU Manila',
      town: 'Manila',
      point: school,
      isPopular: kind == PlaceKind.school,
    );
    final places = [
      place(PlaceKind.school, 'Ateneo de Manila University'),
      place(PlaceKind.town, 'Manila'),
    ];
    expect(searchPlaces(places, 'manila').first.name, 'Manila');
    expect(searchPlaces(places, 'ateneo').first.name, startsWith('Ateneo'));
  });

  testWidgets('a wide screen has a side menu and keeps the search', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 780);
    await start(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tap(tester, key('near_me'));
    expect(find.text('2 dorms within 5 km of you'), findsOneWidget);
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    tester.view.physicalSize = const Size(390, 800);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('2 dorms within 5 km of you'), findsOneWidget);
  });
}
