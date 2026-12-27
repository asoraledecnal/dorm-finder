import 'dart:io';

import 'package:dorm_finder/search/directory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final places = parsePlaces(File('assets/data/places.tsv').readAsStringSync());

  test('large industrial parks and short names are found first', () {
    const expected = {
      'fpip': 'First Philippine Industrial Park',
      'first philippine industrial park': 'First Philippine Industrial Park',
      'lima': 'LIMA Estate',
      'cebu it park': 'Cebu I.T. Park',
      'cavite economic zone': 'Cavite Economic Zone',
      'usc': 'University of San Carlos Downtown Campus',
    };
    for (final MapEntry(key: text, value: name) in expected.entries) {
      expect(searchPlaces(places, text).firstOrNull?.name, name, reason: text);
    }
  });

  test('a position gives the right town for at least 94% of the dorms', () {
    final towns = {
      for (final p in places)
        if (p.kind == PlaceKind.town) p.name,
    };
    final dorms = parseDorms(File('assets/data/dorms.tsv').readAsStringSync())
        .where((d) => towns.contains(d.town))
        .toList();
    var right = 0;
    for (final dorm in dorms) {
      // Without the entry of the dorm itself, which knows the answer.
      final others = [
        for (final p in places)
          if (p.kind == PlaceKind.town ||
              distanceKm(p.point, dorm.point) > 0.02)
            p,
      ];
      if (nearestTown(others, dorm.point)?.name == dorm.town) right++;
    }
    expect(right / dorms.length, greaterThan(0.94));
  });

  test('a town without a border in the data is still named', () {
    expect(nearestTown(places, (lat: 10.386, lon: 124.981))?.name, 'Sogod');
  });
}
