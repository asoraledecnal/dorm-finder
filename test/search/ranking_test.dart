import 'dart:io';

import 'package:dorm_finder/search/directory.dart';
import 'package:flutter_test/flutter_test.dart';

/// What students type, and what must come first on the real data.
const expected = {
  'UST': ('University of Santo Tomas', 'Manila'),
  'UP': ('University of the Philippines', ''),
  'UP Diliman': ('University of the Philippines Diliman', 'Quezon City'),
  'UPLB': ('University of the Philippines Los Baños', 'Los Baños'),
  'ADMU': ('Ateneo de Manila University', 'Quezon City'),
  'ateneo': ('Ateneo de', ''),
  'DLSU': ('De La Salle University Manila', 'Manila'),
  'FEU': ('Far Eastern University', 'Manila'),
  'PUP': ('Polytechnic University of the Philippines', 'Manila'),
  'PUP Sta. Mesa': ('Polytechnic University of the Philippines', 'Manila'),
  'BulSU': ('Bulacan State University', 'Malolos'),
  'mapua': ('Mapúa University', 'Manila'),
  'St Louis University': ('Saint Louis University', 'Baguio'),
  'PGH': ('Philippine General Hospital', 'Manila'),
  'MOA': ('SM Mall of Asia', 'Pasay'),
  'mall of asia': ('SM Mall of Asia', 'Pasay'),
  'SM': ('SM ', ''),
  'SM North': ('SM City North', 'Quezon City'),
  'BGC': ('Bonifacio Global City', 'Taguig'),
  'DICT': ('Department of Information', 'Quezon City'),
  'Makati': ('Makati', 'Metro Manila'),
  'QC': ('Quezon City', 'Metro Manila'),
  'sampaloc manila': ('Sampaloc', 'Manila'),
  'cubao': ('Cubao', 'Quezon City'),
  'sta mesa manila': ('Santa Mesa', 'Manila'),
  'baguio': ('Baguio', ''),
};

void main() {
  final places = parsePlaces(File('assets/data/places.tsv').readAsStringSync());
  final dorms = parseDorms(File('assets/data/dorms.tsv').readAsStringSync());

  for (final MapEntry(key: text, value: (name, town)) in expected.entries) {
    test('"$text" finds $name first', () {
      final first = searchPlaces(places, text).firstOrNull;
      expect(first?.name, startsWith(name));
      if (town.isNotEmpty) expect(first?.town, town);
    });
  }

  test('jails, roads and offices are not listed as dorms', () {
    final wrong = RegExp(
      r'\b(jail|bjmp|barracks|drive|driveway|road|walkway|office|convent)\b',
      caseSensitive: false,
    );
    expect(dorms.where((d) => wrong.hasMatch(d.name)).map((d) => d.name), []);
  });

  test('no phone number is part of a name', () {
    final number = RegExp(r'(63|0)9\d{2}[ -]?\d{3}[ -]?\d{4}');
    expect(
      [
        ...places.map((p) => '${p.name} ${p.otherNames}'),
        ...dorms.map((d) => d.name),
      ].where(number.hasMatch),
      [],
    );
  });
}
