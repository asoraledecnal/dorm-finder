import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../search/directory.dart';
import 'links.dart';

/// OpenStreetMap's own servers. See the tile usage policy before the app gets
/// many users: https://operations.osmfoundation.org/policies/tiles/
const _tiles = String.fromEnvironment(
  'TILE_URL',
  defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
);

/// A dorm or company on the map.
typedef MapPin = ({
  String name,
  GeoPoint point,
  double km,
  VoidCallback onOpen,
});

/// A map of the results. It loads pictures from the internet.
class DormMap extends StatefulWidget {
  const DormMap({
    super.key,
    required this.center,
    required this.radiusKm,
    required this.pins,
    required this.from,
    required this.noun,
    required this.icon,
    required this.onSearchHere,
  });

  final GeoPoint center;
  final double radiusKm;
  final List<MapPin> pins;

  /// What the distances are measured from.
  final String from;

  /// Such as "dorms".
  final String noun;
  final IconData icon;
  final void Function(GeoPoint) onSearchHere;

  @override
  State<DormMap> createState() => _DormMapState();
}

class _DormMapState extends State<DormMap> {
  final _map = MapController();
  bool _moved = false;
  bool _tileFailed = false;

  // OpenStreetMap asks apps to keep a cache. The default limit is 1 GB, which
  // is too much for an old phone.
  final _tileProvider = NetworkTileProvider(
    cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(
      maxCacheSize: 60000000,
    ),
  );

  LatLng get _center => LatLng(widget.center.lat, widget.center.lon);

  double get _zoom => switch (widget.radiusKm) {
    <= 2 => 14,
    <= 5 => 12.5,
    <= 10 => 11,
    _ => 9.7,
  };

  @override
  void didUpdateWidget(DormMap old) {
    super.didUpdateWidget(old);
    if (old.center != widget.center || old.radiusKm != widget.radiusKm) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _map.move(_center, _zoom);
        setState(() {
          _moved = false;
          _tileFailed = false;
        });
      });
    }
  }

  /// Pins can cover each other. Then the user chooses from a list.
  Future<void> _tapped(MapPin item) async {
    Offset place(MapPin pin) =>
        _map.camera.latLngToScreenOffset(LatLng(pin.point.lat, pin.point.lon));
    final at = place(item);
    final close = [
      for (final other in widget.pins)
        if ((place(other) - at).distance < 24) other,
    ];
    if (close.length < 2) return item.onOpen();
    final chosen = await showModalBottomSheet<MapPin>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        maxWidth: 640,
      ),
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${close.length} ${widget.noun} here',
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
            ),
            for (final other in close)
              ListTile(
                leading: Icon(widget.icon),
                title: Text(other.name),
                subtitle: Text('${distanceText(other.km)} from ${widget.from}'),
                onTap: () => Navigator.of(sheet).pop(other),
              ),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) chosen.onOpen();
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: _zoom,
              minZoom: 5,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onPositionChanged: (_, byUser) {
                if (byUser && !_moved) setState(() => _moved = true);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _tiles,
                tileProvider: _tileProvider,
                userAgentPackageName: 'io.github.asoraledecnal.dorm_finder',
                errorTileCallback: (_, _, _) {
                  if (_tileFailed) return;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() => _tileFailed = true);
                  });
                },
              ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _center,
                    radius: widget.radiusKm * 1000,
                    useRadiusInMeter: true,
                    color: colors.primary.withValues(alpha: 0.08),
                    borderColor: colors.primary,
                    borderStrokeWidth: 1.5,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _center,
                    width: 28,
                    height: 28,
                    child: const Icon(
                      Icons.my_location,
                      color: Color(0xFF1D4E89),
                      size: 28,
                      semanticLabel: 'Search point',
                    ),
                  ),
                  for (final item in widget.pins.reversed)
                    Marker(
                      point: LatLng(item.point.lat, item.point.lon),
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: Semantics(
                        button: true,
                        label: item.name,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _tapped(item),
                          child: const Icon(
                            Icons.location_on,
                            size: 44,
                            color: Color(0xFFA8482C),
                            shadows: [
                              Shadow(color: Colors.white, blurRadius: 6),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (_tileFailed)
            Positioned(
              left: 8,
              right: 8,
              bottom: 32,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Some of the map did not load. The map needs internet. '
                    'The list works offline.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ),
          if (_moved)
            Positioned(
              left: 0,
              right: 0,
              top: 8,
              child: Center(
                child: FilledButton.icon(
                  key: const Key('search_here'),
                  onPressed: () {
                    final at = _map.camera.center;
                    widget.onSearchHere((lat: at.latitude, lon: at.longitude));
                  },
                  icon: const Icon(Icons.search),
                  label: const Text('Search this area'),
                ),
              ),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Material(
              color: const Color(0xE6FFFFFF),
              child: InkWell(
                onTap: () => openLink(
                  context,
                  'https://www.openstreetmap.org/copyright',
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Text(
                    '© OpenStreetMap contributors',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: 12, color: Color(0xFF2B1D16)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
