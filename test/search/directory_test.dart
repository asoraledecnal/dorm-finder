import 'dart:io';

import 'package:dorm_finder/search/directory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final places = parsePlaces(File('assets/data/places.tsv').readAsStringSync());
  final dorms = parseDorms(File('assets/data/dorms.tsv').readAsStringSync());

  test('the real data loads and is inside the Philippines', () {
    expect(places.length, greaterThan(20000));
    expect(dorms.length, greaterThan(500));
    for (final p in [
      ...places.map((p) => p.point),
      ...dorms.map((d) => d.point),
    ]) {
      expect(p.lat, inInclusiveRange(4, 21.5));
      expect(p.lon, inInclusiveRange(114, 127));
    }
    expect(dorms.map((d) => d.id).toSet().length, dorms.length);
    for (final d in dorms.where((d) => d.link.isNotEmpty)) {
      expect(d.link, matches(RegExp(r'^https?://[^\s]+$')));
    }
  });

  test('plainText ignores case, accents and punctuation', () {
    expect(plainText('  Los BAÑOS, St. Jude\'s '), 'los banos st judes');
  });

  test('schools are found by name, short name and initials', () {
    for (final (text, name) in [
      ('pup', 'Polytechnic University of the Philippines'),
      ('polytechnic univ', 'Polytechnic University of the Philippines'),
      ('santo tomas univ', 'University of Santo Tomas'),
      ('los banos', 'Los Baños'),
      ('LOS BAÑOS', 'Los Baños'),
      ('cebu', 'Cebu'),
    ]) {
      expect(
        searchPlaces(places, text).map((p) => p.name),
        contains(startsWith(name)),
        reason: text,
      );
    }
    expect(searchPlaces(places, 'pup').first.town, 'Manila');
    expect(initials('Polytechnic University of the Philippines'), 'pup');
  });

  test('short, empty and strange searches are safe', () {
    for (final text in ['', ' ', 'a', '***', '(', r'\', '😀😀', 'x' * 500]) {
      expect(searchPlaces(places, text), isEmpty, reason: text);
      expect(searchDorms(dorms, text), isEmpty, reason: text);
    }
    expect(searchPlaces(places, 'san').length, 20);
  });

  test('searching all places is fast enough to do while typing', () {
    final watch = Stopwatch()..start();
    for (var i = 0; i < 10; i++) {
      searchPlaces(places, 'university of the philippines');
    }
    expect(watch.elapsedMilliseconds / 10, lessThan(150));
  });

  test('distance and nearest first', () {
    // Manila City Hall to Quezon City Hall.
    const manila = (lat: 14.5896, lon: 120.9816);
    const quezon = (lat: 14.6466, lon: 121.0497);
    expect(distanceKm(manila, quezon), closeTo(9.7, 0.3));
    expect(distanceKm(manila, manila), 0);
    final near = dormsNear(dorms, manila, 5);
    expect(near, isNotEmpty);
    expect(near.every((d) => d.km <= 5), isTrue);
    for (var i = 1; i < near.length; i++) {
      expect(near[i].km, greaterThanOrEqualTo(near[i - 1].km));
    }
    expect(distanceText(0.01), 'under 50 m');
    expect(distanceText(0.449), '400 m');
    expect(distanceText(0.96), '1.0 km');
    expect(distanceText(12.34), '12.3 km');
  });
}
