// Test builds only. They use their own database, not the real one.
//   flutter run -t lib/dev/main_test_build.dart --dart-define=MODE=loaded
//   flutter run -t lib/dev/main_test_build.dart --dart-define=MODE=failing
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/database.dart';
import '../data/dorm_repository.dart';
import '../logic/dorm.dart';
import '../logic/saved_company.dart';
import '../search/directory.dart' show Company;

const _mode = String.fromEnvironment('MODE', defaultValue: 'loaded');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase(openAppDatabase(name: 'dorm_finder_$_mode'));
  final real = DriftDormRepository(database);
  if ((await real.watchDorms().first).isEmpty) {
    await _addSamples(real, _mode == 'loaded' ? 20 : 1);
  }
  runApp(
    DormFinderApp(
      repository: _mode == 'failing' ? FailingRepository(database) : real,
    ),
  );
}

/// Made-up dorms with 5 full-size photos each, for NFR-4.
Future<void> _addSamples(DormRepository repository, int count) async {
  for (var i = 0; i < count; i++) {
    final id = await repository.addDorm(
      DormDraft(
        name: 'Sample dorm ${i + 1}',
        travelMinutes: i == 3 ? null : (i * 7) % 60,
        costs: {
          CostType.rent: Cost.amount(300000 + (i * 7919) % 300000),
          if (i != 5) CostType.water: const Cost.included(),
          CostType.electricity: const Cost.amount(60000, isEstimate: true),
          CostType.wifi: const Cost.included(),
          CostType.fare: Cost.amount((i * 4999) % 150000),
          CostType.deposit: const Cost.amount(350000),
        },
      ),
    );
    final photo = img.Image(width: 1600, height: 1200);
    for (final pixel in photo) {
      final noise = (pixel.x * 31 + pixel.y * 17 + i * 40) % 90;
      pixel.setRgb(80 + noise, 120 + pixel.y ~/ 12, 60 + pixel.x ~/ 10);
    }
    final Uint8List jpeg = img.encodeJpg(photo, quality: 85);
    for (var n = 0; n < 5; n++) {
      await repository.addPhoto(id, jpeg);
    }
  }
}

/// Reads work. Every save fails, for NFR-9.
class FailingRepository extends DriftDormRepository {
  FailingRepository(super.db);

  Never _fail() => throw StateError('Test storage failure');

  @override
  Future<int> addDorm(DormDraft draft) async => _fail();
  @override
  Future<void> updateDorm(int id, DormDraft draft) async => _fail();
  @override
  Future<void> deleteDorm(int id) async => _fail();
  @override
  Future<void> setStatus(int id, DormStatus status) async => _fail();
  @override
  Future<void> saveNotes(int id, String notes) async => _fail();
  @override
  Future<void> setAnswer(int dormId, int itemNo, bool? answer) async => _fail();
  @override
  Future<void> addPhoto(int dormId, Uint8List jpeg) async => _fail();
  @override
  Future<void> deletePhoto(int photoId) async => _fail();
  @override
  Future<int> saveCompany(Company company) async => _fail();
  @override
  Future<int> addCompany(String name, {String address = ''}) async => _fail();
  @override
  Future<void> setCompanyStatus(int id, ApplicationStatus status) async =>
      _fail();
  @override
  Future<void> saveCompanyNotes(int id, String notes) async => _fail();
  @override
  Future<void> deleteCompany(int id) async => _fail();
}
