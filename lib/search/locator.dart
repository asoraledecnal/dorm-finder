import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'directory.dart';

enum LocationProblem {
  off('Location is off. Turn it on, or search for a place instead.'),
  denied('Location was not allowed. You can still search for a place.'),
  blocked(
    'Location is blocked for this app. Allow it in Settings, or search for a '
    'place instead.',
  ),
  failed(
    'Could not find your location. Try again near a window, or search for a '
    'place instead.',
  );

  const LocationProblem(this.message);

  final String message;
}

class LocationException implements Exception {
  const LocationException(this.problem);

  final LocationProblem problem;
}

/// A position and how far off it can be, in metres.
typedef Fix = ({GeoPoint point, double accuracy});

/// Reads the location once, when the user asks. Tests replace this.
class Locator {
  const Locator();

  Future<Fix> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationException(LocationProblem.off);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw const LocationException(LocationProblem.denied);
      }
      if (permission == LocationPermission.deniedForever) {
        throw LocationException(
          kIsWeb ? LocationProblem.denied : LocationProblem.blocked,
        );
      }
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 20),
          ),
        );
        return _fix(position);
      } catch (_) {
        // Old phones can be slow indoors. A recent position is good enough.
        final last = kIsWeb ? null : await Geolocator.getLastKnownPosition();
        if (last == null ||
            DateTime.now().difference(last.timestamp).inMinutes > 30) {
          rethrow;
        }
        return _fix(last);
      }
    } on LocationException {
      rethrow;
    } catch (_) {
      // Do not log the error. It could contain the location.
      throw const LocationException(LocationProblem.failed);
    }
  }

  Fix _fix(Position position) => (
    point: (lat: position.latitude, lon: position.longitude),
    accuracy: position.accuracy,
  );

  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }
}
