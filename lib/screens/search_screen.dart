import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/dorm_repository.dart';
import '../logic/dorm.dart';
import '../logic/saved_company.dart';
import '../photos/photo_service.dart';
import '../search/directory.dart';
import '../search/locator.dart';
import 'about_screen.dart';
import 'city_lights.dart';
import 'city_photos.dart';
import 'company_screen.dart';
import 'dorm_map.dart';
import 'listed_dorm_screen.dart';
import 'page_layout.dart';
import 'saved_company_screen.dart';

const radiusChoices = [2.0, 5.0, 10.0, 25.0];

/// How many results to build at first, for old phones.
const _pageSize = 20;

/// More pins than this are slow on old phones.
const _maxPins = 150;

const _startTowns = {
  'Manila': Scene.city,
  'Quezon City': Scene.city,
  'Baguio': Scene.mountains,
  'Los Baños': Scene.campus,
  'Cebu City': Scene.sea,
  'Davao City': Scene.city,
  'Iloilo City': Scene.sea,
};

/// A search that another screen asks for. A null place keeps the search as is.
typedef SearchRequest = ({
  bool companies,
  ({GeoPoint point, String name})? around,
});

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.repository,
    required this.photos,
    required this.locator,
    required this.loadDirectory,
    required this.isShown,
    required this.request,
    required this.onFindDorms,
  });

  final DormRepository repository;
  final PhotoService photos;
  final Locator locator;
  final Future<Directory> Function() loadDirectory;

  /// False while another tab is open. The back button then works as usual.
  final bool isShown;
  final ValueNotifier<SearchRequest?> request;
  final FindDorms onFindDorms;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  late final Stream<List<Dorm>> _saved = widget.repository.watchDorms();

  late final Stream<List<SavedCompany>> _savedCompanies = widget.repository
      .watchCompanies();

  Directory? _directory;
  bool _loadFailed = false;

  /// The point to search around, and what to call it.
  ({GeoPoint point, String name, String from, double? accuracy})? _around;
  double _radius = 5;
  bool _showMap = false;

  /// Companies for OJT instead of dorms.
  bool _companies = false;
  CompanyField? _field;
  int _shown = _pageSize;
  bool _locating = false;
  LocationProblem? _problem;

  @override
  void initState() {
    super.initState();
    widget.request.addListener(_requested);
    _load();
  }

  @override
  void dispose() {
    widget.request.removeListener(_requested);
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      final directory = await widget.loadDirectory();
      if (mounted) setState(() => _directory = directory);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _searchAround(
    GeoPoint point,
    String name, {
    String? text,
    bool isTown = false,
    double? accuracy,
  }) {
    _focus.unfocus();
    // The results start at the top, not where the suggestions were.
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _text.text = text ?? '';
      _around = (
        point: point,
        name: name,
        // A town is wide. Say which point the distances start from.
        from: isTown ? 'the center of $name' : name,
        accuracy: accuracy,
      );
      _shown = _pageSize;
      _problem = null;
    });
  }

  void _choosePlace(Place place) {
    // The words typed, such as "IT company in Makati", decide what to show.
    if (_around == null) {
      if (readWish(_text.text) case final wish?) {
        _companies = wish.companies;
        _field = wish.field;
      }
    }
    _searchAround(
      place.point,
      place.name,
      text: place.name,
      isTown: place.kind == PlaceKind.town || place.kind == PlaceKind.area,
    );
  }

  void _switchTo({required bool companies}) => setState(() {
    _companies = companies;
    _shown = _pageSize;
  });

  void _requested() {
    final request = widget.request.value;
    if (request == null) return;
    // So that the same request works again.
    widget.request.value = null;
    _switchTo(companies: request.companies);
    if (request.around case final around?) {
      _searchAround(around.point, around.name, text: around.name);
    }
  }

  void _clear() {
    setState(() {
      _text.clear();
      _around = null;
      _problem = null;
    });
  }

  void _typed(String _) => setState(() {
    _around = null;
    _problem = null;
  });

  void _submitted(String text) {
    final directory = _directory;
    if (directory == null || _around != null) return;
    // With more than one match, the user chooses from the list.
    final wish = readWish(text);
    final found = searchPlaces(directory.places, wish?.place ?? text, limit: 2);
    if (found.length == 1 &&
        (wish != null || searchDorms(directory.dorms, text).isEmpty)) {
      _choosePlace(found.single);
    }
  }

  Future<void> _nearMe() async {
    _focus.unfocus();
    setState(() {
      _locating = true;
      _problem = null;
    });
    final textBefore = _text.text;
    final aroundBefore = _around;
    // Do not disturb a search that the user started while waiting.
    bool isCurrent() =>
        mounted && _text.text == textBefore && _around == aroundBefore;
    try {
      final fix = await widget.locator.current();
      if (isCurrent()) {
        _searchAround(fix.point, 'you', accuracy: fix.accuracy);
      }
    } on LocationException catch (error) {
      if (isCurrent()) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
        setState(() => _problem = error.problem);
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _open(ListedDorm dorm, {double? km}) {
    _focus.unfocus();
    // Fixed now. The search can change while the page is open.
    final distance = km == null || _around == null
        ? null
        : '${distanceText(km)} from ${_around!.from}';
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListedDormScreen(
          dorm: dorm,
          distance: distance,
          repository: widget.repository,
          photos: widget.photos,
          dataDate: _directory!.date,
        ),
      ),
    );
  }

  void _openCompany(Company company, double km) {
    _focus.unfocus();
    final directory = _directory!;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CompanyScreen(
          company: company,
          distance: '${distanceText(km)} from ${_around!.from}',
          dormCount: dormsNear(directory.dorms, company.point, _radius).length,
          radiusKm: _radius,
          dataDate: directory.date,
          repository: widget.repository,
          onFindDorms: widget.onFindDorms,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final directory = _directory;
    final around = _around;
    final typing = around == null && plainText(_text.text).length >= 2;
    return PopScope<Object?>(
      canPop: !widget.isShown || (around == null && _text.text.isEmpty),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _clear();
      },
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, box) {
            final header = _header(compact: typing || around != null);
            // On most screens the map fills the space that is left.
            if (_showMap &&
                around != null &&
                directory != null &&
                box.maxHeight >= (_companies ? 640 : 520) &&
                MediaQuery.textScalerOf(context).scale(10) <= 13) {
              return Column(
                children: [
                  header,
                  Expanded(
                    child: _middle([
                      if (_problem case final problem?) _problemCard(problem),
                      ..._resultControls(directory, around),
                      Expanded(child: _map(directory, around)),
                    ]),
                  ),
                ],
              );
            }
            return ListView(
              controller: _scroll,
              padding: EdgeInsets.zero,
              children: [
                header,
                _middle([
                  if (_problem case final problem?) _problemCard(problem),
                  if (_loadFailed)
                    _loadError()
                  else if (directory == null)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (around != null) ...[
                    ..._resultControls(directory, around),
                    if (_showMap)
                      SizedBox(height: 340, child: _map(directory, around))
                    else if (_companies)
                      ..._companyResults(directory, around.point)
                    else
                      ..._results(directory, around.point),
                  ] else if (typing)
                    ..._suggestions(directory)
                  else
                    ..._start(directory),
                ]),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _middle(List<Widget> children) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: pageWidth),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );

  Widget _header({required bool compact}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bar = Row(
      children: [
        const Icon(Icons.cottage, color: Evening.lamp),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Dorm & Internship Finder',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          tooltip: 'About and privacy',
          icon: const Icon(Icons.info_outline),
          color: Colors.white,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AboutScreen(dataDate: _directory?.date),
            ),
          ),
        ),
      ],
    );
    final search = Row(
      children: [
        Expanded(child: _searchField(colors)),
        if (compact) ...[
          const SizedBox(width: 8),
          IconButton.filled(
            key: const Key('near_me'),
            tooltip: _locating ? 'Finding you...' : _nearMeText,
            style: IconButton.styleFrom(
              backgroundColor: Evening.lamp,
              foregroundColor: Evening.ground,
              minimumSize: const Size.square(52),
            ),
            onPressed: _locating ? null : _nearMe,
            icon: _locating
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Evening.lamp,
                    ),
                  )
                : const Icon(Icons.my_location),
          ),
        ],
      ],
    );
    Widget part(double top, double bottom, List<Widget> children) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: pageWidth),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, top, 16, bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: ColoredBox(
          color: Evening.ground,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: compact
                      ? null
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Evening.night, Evening.dusk],
                        ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: part(8, compact ? 4 : 8, [
                    bar,
                    if (!compact) ...[
                      const SizedBox(height: 12),
                      Text(
                        _companies
                            ? 'Find a company for your internship or OJT'
                            : 'Find a dorm near your school or work',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ]),
                ),
              ),
              if (!compact)
                Stack(
                  children: [
                    const CityPhotoView(photo: headerPhoto, height: 150),
                    // Blends the photo into the colours above and below it.
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Evening.dusk,
                              Evening.dusk.withValues(alpha: 0),
                              Evening.ground.withValues(alpha: 0),
                              Evening.ground,
                            ],
                            stops: const [0, 0.4, 0.65, 1],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              part(12, 16, [
                search,
                if (!compact) ...[
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    key: const Key('near_me'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: Evening.lamp,
                      foregroundColor: Evening.ground,
                      disabledBackgroundColor: Evening.far,
                      disabledForegroundColor: Colors.white,
                    ),
                    onPressed: _locating ? null : _nearMe,
                    icon: const Icon(Icons.my_location),
                    label: Text(_locating ? 'Finding you...' : _nearMeText),
                  ),
                ],
              ]),
            ],
          ),
        ),
      ),
    );
  }

  String get _nearMeText => _companies ? 'Companies near me' : 'Dorms near me';

  Widget _searchField(ColorScheme colors) => TextField(
    key: const Key('search_field'),
    controller: _text,
    focusNode: _focus,
    onChanged: _typed,
    onSubmitted: _submitted,
    textInputAction: TextInputAction.search,
    autocorrect: false,
    maxLength: 80,
    decoration: InputDecoration(
      counterText: '',
      hintText: _companies
          ? 'City, school or area'
          : 'School, OJT place or area',
      filled: true,
      fillColor: colors.surfaceContainerLow,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Evening.lamp, width: 2),
      ),
      prefixIcon: const Icon(Icons.search),
      suffixIcon: _text.text.isEmpty && _around == null
          ? null
          : IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.close),
              onPressed: _clear,
            ),
    ),
  );

  Widget _problemCard(LocationProblem problem) => Semantics(
    liveRegion: true,
    child: Card(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.location_off_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(problem.message),
                  if (problem == LocationProblem.blocked)
                    TextButton(
                      onPressed: widget.locator.openSettings,
                      child: const Text('Open Settings'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _loadError() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        const Text('Could not load the dorm list.'),
        const SizedBox(height: 8),
        FilledButton(onPressed: _load, child: const Text('Try again')),
      ],
    ),
  );

  /// Dorms or companies.
  Widget _switch() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: SegmentedButton<bool>(
      key: const Key('dorms_or_companies'),
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: false, label: Text('Dorms')),
        ButtonSegment(value: true, label: Text('Internships')),
      ],
      selected: {_companies},
      onSelectionChanged: (to) => _switchTo(companies: to.single),
    ),
  );

  List<Widget> _townChips(Directory directory) {
    final towns = [
      for (final name in _startTowns.keys)
        ?directory.places
            .where((p) => p.kind == PlaceKind.town && p.name == name)
            .firstOrNull,
    ];
    return [
      if (towns.isNotEmpty) ...[
        Text(
          'Or start with a city',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            final columns = switch (box.maxWidth) {
              >= 900 => 7,
              >= 600 => 4,
              _ => 2,
            };
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (index, town) in towns.indexed)
                  SizedBox(
                    width: ((box.maxWidth - 10 * (columns - 1)) / columns)
                        .floorToDouble(),
                    child: _TownCard(
                      name: town.name,
                      scene: _startTowns[town.name]!,
                      seed: index + 3,
                      onTap: () => _choosePlace(town),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    ];
  }

  List<Widget> _start(Directory directory) {
    return [
      _switch(),
      ..._townChips(directory),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _companies
                ? '${directory.companies.length} companies and agencies in '
                      'the Philippines, from OpenStreetMap. The list does not '
                      'say who accepts OJT students, so ask first. Many '
                      'companies are missing.'
                : '${directory.dorms.length} dorms and boarding houses in the '
                      'Philippines, from OpenStreetMap. The list has no prices yet and '
                      'many dorms are missing. Ask the dorm before you visit.',
          ),
        ),
      ),
    ];
  }

  List<Widget> _suggestions(Directory directory) {
    final wish = readWish(_text.text);
    final what = wish == null
        ? null
        : !wish.companies
        ? 'dorms'
        : wish.field == null
        ? 'companies'
        : '${wish.field!.label} companies';
    if (what != null && wish!.place.length < 2) {
      return [
        Text(
          'Where? Add a city, school or area to find $what.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ..._townChips(directory),
      ];
    }
    var places = searchPlaces(directory.places, wish?.place ?? _text.text);
    // The words can also be part of a name, such as "Ayala Land Company".
    if (wish != null && places.isEmpty) {
      places = searchPlaces(directory.places, _text.text);
    }
    final dorms = searchDorms(directory.dorms, _text.text);
    if (places.isEmpty && dorms.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'No match. Check the spelling, or search for the city or barangay '
            'where your school or OJT is.',
            textAlign: TextAlign.center,
          ),
        ),
      ];
    }
    return [
      if (what != null && places.isNotEmpty)
        Text(
          'Find $what near:',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      for (final place in places)
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Icon(switch (place.kind) {
            PlaceKind.town => Icons.location_city,
            PlaceKind.school => Icons.school_outlined,
            PlaceKind.area => Icons.place_outlined,
            PlaceKind.landmark => Icons.domain,
            PlaceKind.work => Icons.work_outline,
          }),
          title: Text(place.name),
          subtitle: place.town.isEmpty ? null : Text(place.town),
          onTap: () => _choosePlace(place),
        ),
      if (dorms.isNotEmpty) ...[
        const Divider(),
        Text('Dorms', style: Theme.of(context).textTheme.titleSmall),
        for (final dorm in dorms)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.cottage_outlined),
            title: Text(dorm.name),
            subtitle: dorm.address.isEmpty ? null : Text(dorm.address),
            onTap: () => _open(dorm),
          ),
      ],
    ];
  }

  Widget _map(
    Directory directory,
    ({GeoPoint point, String name, String from, double? accuracy}) around,
  ) => DormMap(
    center: around.point,
    radiusKm: _radius,
    noun: _companies ? 'companies' : 'dorms',
    icon: _companies ? Icons.work_outline : Icons.cottage_outlined,
    pins: _companies
        ? [
            for (final (:company, :km) in _companiesNear(
              directory,
              around.point,
            ).take(_maxPins))
              (
                name: company.name,
                point: company.point,
                km: km,
                onOpen: () => _openCompany(company, km),
              ),
          ]
        : [
            for (final (:dorm, :km) in dormsNear(
              directory.dorms,
              around.point,
              _radius,
            ))
              (
                name: dorm.name,
                point: dorm.point,
                km: km,
                onOpen: () => _open(dorm, km: km),
              ),
          ],
    from: around.from,
    onSearchHere: (at) => _searchAround(at, 'this point on the map'),
  );

  List<NearbyCompany> _companiesNear(Directory directory, GeoPoint point) =>
      companiesNear(directory.companies, point, _radius, field: _field);

  /// A device can be wrong, so name the town that it found.
  String _foundNear(Directory directory, GeoPoint point) {
    final town = nearestTown(directory.places, point);
    return [
      if (town != null)
        'Your device says you are near ${town.name}, ${town.town}.',
      if (kIsWeb &&
          defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS)
        'A computer has no GPS, so it can be wrong by many kilometers.',
      'Wrong place? Type your city or school above.',
    ].join(' ');
  }

  List<Widget> _resultControls(
    Directory directory,
    ({GeoPoint point, String name, String from, double? accuracy}) around,
  ) {
    final theme = Theme.of(context);
    final found = _companies
        ? _companiesNear(directory, around.point).length
        : dormsNear(directory.dorms, around.point, _radius).length;
    final count = switch (found) {
      0 => _companies ? 'No companies' : 'No dorms',
      1 => _companies ? '1 company' : '1 dorm',
      _ => _companies ? '$found companies' : '$found dorms',
    };
    return [
      _switch(),
      Semantics(
        liveRegion: true,
        child: Text(
          '$count within ${_radius.toStringAsFixed(0)} km of ${around.name}',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      if (around.accuracy != null)
        Text(_foundNear(directory, around.point), key: const Key('found_near')),
      if (around.accuracy case final metres? when metres > 300)
        Text(
          'Your location is approximate. It can be off by about '
          '${distanceText(metres / 1000)}.',
        ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final radius in radiusChoices)
            ChoiceChip(
              key: Key('radius_${radius.toStringAsFixed(0)}'),
              label: Text('${radius.toStringAsFixed(0)} km'),
              showCheckmark: false,
              selected: _radius == radius,
              onSelected: (_) => setState(() {
                _radius = radius;
                _shown = _pageSize;
              }),
            ),
          ActionChip(
            key: const Key('toggle_map'),
            avatar: Icon(_showMap ? Icons.list : Icons.map_outlined),
            label: Text(_showMap ? 'List' : 'Map'),
            tooltip: _showMap ? 'Show the list' : 'Show the map',
            onPressed: () => setState(() => _showMap = !_showMap),
          ),
        ],
      ),
      if (_companies) const SizedBox(height: 8),
      if (_companies)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final field in [null, ...CompanyField.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: Key('field_${field?.name ?? 'all'}'),
                    label: Text(field?.label ?? 'All fields'),
                    showCheckmark: false,
                    selected: _field == field,
                    onSelected: (_) => setState(() {
                      _field = field;
                      _shown = _pageSize;
                    }),
                  ),
                ),
            ],
          ),
        ),
      if (_companies && _showMap && found > _maxPins)
        const Text('The map shows the nearest $_maxPins.'),
      const SizedBox(height: 8),
    ];
  }

  List<Widget> _companyResults(Directory directory, GeoPoint point) {
    final theme = Theme.of(context);
    final found = _companiesNear(directory, point);
    return [
      Text(
        found.isEmpty
            ? 'Try a wider distance or another field. Many companies are not '
                  'on OpenStreetMap.'
            : 'The list does not say who accepts OJT students. Ask the '
                  'company.',
      ),
      const SizedBox(height: 4),
      StreamBuilder<List<SavedCompany>>(
        stream: _savedCompanies,
        builder: (context, snapshot) {
          final saved = {
            for (final c in snapshot.data ?? <SavedCompany>[]) c.listingId,
          };
          return CardGrid(
            cards: [
              for (final (:company, :km) in found.take(_shown))
                _CompanyCard(
                  company: company,
                  km: km,
                  from: _around!.from,
                  dorms: dormsNear(
                    directory.dorms,
                    company.point,
                    _radius,
                  ).length,
                  radiusKm: _radius,
                  isSaved: saved.contains(company.id),
                  onOpen: () => _openCompany(company, km),
                ),
            ],
          );
        },
      ),
      if (found.length > _shown) _showMore(found.length - _shown),
      const SizedBox(height: 12),
      Text(
        'Distances are straight lines, so the trip is longer. '
        'Data © OpenStreetMap contributors.',
        style: theme.textTheme.bodySmall,
      ),
    ];
  }

  Widget _showMore(int left) => OutlinedButton(
    key: const Key('show_more'),
    onPressed: () => setState(() => _shown += _pageSize),
    child: Text('Show more ($left left)'),
  );

  List<Widget> _results(Directory directory, GeoPoint point) {
    final theme = Theme.of(context);
    final found = dormsNear(directory.dorms, point, _radius);
    final dorms = found.isNotEmpty
        ? found
        : dormsNear(directory.dorms, point, double.infinity).take(3).toList();
    return [
      Text(
        found.isEmpty
            ? 'There may be dorms here that are not on OpenStreetMap. These '
                  'are the nearest ones on the list:'
            : 'This list has no prices. Ask the dorm.',
      ),
      const SizedBox(height: 4),
      StreamBuilder<List<Dorm>>(
        stream: _saved,
        builder: (context, snapshot) {
          final saved = {
            for (final d in snapshot.data ?? <Dorm>[]) d.listingId,
          };
          return CardGrid(
            cards: [
              for (final item in dorms.take(_shown))
                _ResultCard(
                  from: _around!.from,
                  item: item,
                  isSaved: saved.contains(item.dorm.id),
                  onOpen: () => _open(item.dorm, km: item.km),
                ),
            ],
          );
        },
      ),
      if (dorms.length > _shown) _showMore(dorms.length - _shown),
      const SizedBox(height: 12),
      Text(
        'Distances are straight lines, so the trip is longer. '
        'Data © OpenStreetMap contributors.',
        style: theme.textTheme.bodySmall,
      ),
    ];
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.item,
    required this.from,
    required this.isSaved,
    required this.onOpen,
  });

  final NearbyDorm item;

  /// What the distance is measured from.
  final String from;
  final bool isSaved;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dorm = item.dorm;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.cottage_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dorm.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (dorm.address.isNotEmpty) Text(dorm.address),
                    const SizedBox(height: 4),
                    Text(
                      '${distanceText(item.km)} from $from',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      dorm.phone.isEmpty
                          ? 'No phone number listed'
                          : 'Phone number listed',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isSaved)
                Icon(
                  Icons.bookmark,
                  color: theme.colorScheme.primary,
                  semanticLabel: 'Saved',
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({
    required this.company,
    required this.km,
    required this.from,
    required this.dorms,
    required this.radiusKm,
    required this.isSaved,
    required this.onOpen,
  });

  final Company company;
  final double km;

  /// What the distance is measured from.
  final String from;
  final int dorms;
  final double radiusKm;
  final bool isSaved;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.work_outline, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      company.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(company.field.label),
                    if (company.address.isNotEmpty) Text(company.address),
                    const SizedBox(height: 4),
                    Text(
                      '${distanceText(km)} from $from',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      dormCountText(dorms, radiusKm),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isSaved)
                Icon(
                  Icons.bookmark,
                  color: theme.colorScheme.primary,
                  semanticLabel: 'Saved',
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TownCard extends StatelessWidget {
  const _TownCard({
    required this.name,
    required this.scene,
    required this.seed,
    required this.onTap,
  });

  final String name;
  final Scene scene;
  final int seed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: Evening.ground,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CityPhotoView(
            photo: cityPhotos[name],
            height: 88,
            scene: scene,
            seed: seed,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(
              name,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    ),
  );
}
