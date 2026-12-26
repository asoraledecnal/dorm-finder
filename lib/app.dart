import 'package:material_ui/material_ui.dart';

import 'data/dorm_repository.dart';
import 'photos/photo_service.dart';
import 'screens/compare_screen.dart';

class DormFinderApp extends StatelessWidget {
  DormFinderApp({super.key, required this.repository, PhotoPicker? picker})
    : photos = PhotoService(repository, picker ?? PhotoPicker());

  final DormRepository repository;
  final PhotoService photos;

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorSchemeSeed: const Color(0xFF00695C),
    brightness: brightness,
    fontFamily: 'NotoSans',
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dorm Finder',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: CompareScreen(repository: repository, photos: photos),
    );
  }
}
