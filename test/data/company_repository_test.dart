import 'package:dorm_finder/data/database.dart';
import 'package:dorm_finder/data/dorm_repository.dart';
import 'package:dorm_finder/logic/saved_company.dart';
import 'package:dorm_finder/search/directory.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftDormRepository repository;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftDormRepository(db);
  });
  tearDown(() => db.close());

  const listed = Company(
    id: 'n1',
    name: 'Listed Inc.',
    field: CompanyField.it,
    street: '1 Street',
    town: 'Makati',
    phone: '123 4567',
    link: 'https://example.com',
    point: (lat: 14.5, lon: 121),
  );

  test('a listed company is saved once, with all its details', () async {
    final id = await repository.saveCompany(listed);
    expect(await repository.saveCompany(listed), id);
    final saved = (await repository.watchCompanies().first).single;
    expect(saved.name, 'Listed Inc.');
    expect(saved.field, CompanyField.it);
    expect(saved.address, '1 Street, Makati');
    expect(saved.phone, '123 4567');
    expect(saved.link, 'https://example.com');
    expect(saved.point, (lat: 14.5, lon: 121.0));
    expect(saved.status, ApplicationStatus.toAsk);
  });

  test('status and notes change one company, and delete removes it', () async {
    final first = await repository.saveCompany(listed);
    final second = await repository.addCompany('By hand', address: 'Pasig');
    expect(await repository.addCompany('By hand'), isNot(second));
    await repository.setCompanyStatus(second, ApplicationStatus.applied);
    await repository.saveCompanyNotes(second, 'Send CV');
    var all = await repository.watchCompanies().first;
    final byHand = all.firstWhere((c) => c.id == second);
    expect(
      (byHand.status, byHand.notes),
      (ApplicationStatus.applied, 'Send CV'),
    );
    expect((byHand.point, byHand.listingId), (null, null));
    expect(
      all.firstWhere((c) => c.id == first).status,
      ApplicationStatus.toAsk,
    );
    await repository.deleteCompany(second);
    all = await repository.watchCompanies().first;
    expect(all.map((c) => c.id), isNot(contains(second)));
    // Another tab may have deleted it.
    expect(
      () => repository.setCompanyStatus(second, ApplicationStatus.accepted),
      throwsStateError,
    );
    expect(() => repository.saveCompanyNotes(second, 'x'), throwsStateError);
  });
}
