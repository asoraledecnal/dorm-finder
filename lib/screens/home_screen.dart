import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../photos/photo_service.dart';
import '../search/directory.dart';
import '../search/locator.dart';
import 'compare_screen.dart';
import 'search_screen.dart';

/// The two main tabs: Search and Saved.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.photos,
    required this.locator,
    required this.loadDirectory,
  });

  final DormRepository repository;
  final PhotoService photos;
  final Locator locator;
  final Future<Directory> Function() loadDirectory;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      // Back on Saved goes to Search first.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _tab != 0) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            SearchScreen(
              repository: widget.repository,
              photos: widget.photos,
              locator: widget.locator,
              loadDirectory: widget.loadDirectory,
              isShown: _tab == 0,
            ),
            CompareScreen(
              repository: widget.repository,
              photos: widget.photos,
              onSearch: () => setState(() => _tab = 0),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (tab) {
            FocusManager.instance.primaryFocus?.unfocus();
            setState(() => _tab = tab);
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
          ],
        ),
      ),
    );
  }
}
