import 'package:material_ui/material_ui.dart';

import 'data/dorm_repository.dart';
import 'photos/photo_service.dart';
import 'screens/home_screen.dart';
import 'search/directory.dart';
import 'search/locator.dart';
import 'theme.dart';

class DormFinderApp extends StatelessWidget {
  DormFinderApp({
    super.key,
    required this.repository,
    PhotoPicker? picker,
    this.locator = const Locator(),
    this.loadDirectory = Directory.load,
  }) : photos = PhotoService(repository, picker ?? PhotoPicker());

  final DormRepository repository;
  final PhotoService photos;
  final Locator locator;
  final Future<Directory> Function() loadDirectory;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dorm & Internship Finder',
      debugShowCheckedModeBanner: false,
      theme: homeTheme(Brightness.light),
      darkTheme: homeTheme(Brightness.dark),
      home: HomeScreen(
        repository: repository,
        photos: photos,
        locator: locator,
        loadDirectory: loadDirectory,
      ),
    );
  }
}
