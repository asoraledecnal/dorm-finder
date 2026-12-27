import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../photos/photo_service.dart';
import '../search/directory.dart';
import '../search/locator.dart';
import 'compare_screen.dart';
import 'page_layout.dart';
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
  final _request = ValueNotifier<SearchRequest?>(null);

  @override
  void dispose() {
    _request.dispose();
    super.dispose();
  }

  /// Closes any open page and shows the Search tab.
  void _search(SearchRequest request) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _tab = 0);
    _request.value = request;
  }

  void _findDorms(GeoPoint point, String name) =>
      _search((companies: false, around: (point: point, name: name)));

  void _openTab(int tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= sideMenuWidth;
    return PopScope<Object?>(
      // Back on Saved goes to Search first.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _tab != 0) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: Row(
          children: [
            if (wide)
              NavigationRail(
                selectedIndex: _tab,
                onDestinationSelected: _openTab,
                labelType: NavigationRailLabelType.all,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.search),
                    label: Text('Search'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.bookmark_outline),
                    selectedIcon: Icon(Icons.bookmark),
                    label: Text('Saved'),
                  ),
                ],
              ),
            Expanded(
              // Keeps the search when the window changes size.
              key: const ValueKey('pages'),
              child: IndexedStack(
                index: _tab,
                children: [
                  SearchScreen(
                    repository: widget.repository,
                    photos: widget.photos,
                    locator: widget.locator,
                    loadDirectory: widget.loadDirectory,
                    isShown: _tab == 0,
                    request: _request,
                    onFindDorms: _findDorms,
                  ),
                  CompareScreen(
                    repository: widget.repository,
                    photos: widget.photos,
                    onSearch: ({required companies}) =>
                        _search((companies: companies, around: null)),
                    onFindDorms: _findDorms,
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: _openTab,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.search),
                    label: 'Search',
                  ),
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
