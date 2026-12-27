import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

typedef GeoPoint = ({double lat, double lon});

enum PlaceKind { town, school, area, landmark, work }

/// A place to search around: a town, school, barangay or workplace.
class Place {
  Place({
    required this.kind,
    required this.name,
    required this.otherNames,
    required this.town,
    required this.point,
    this.isPopular = false,
  }) : _name = _searchText(name),
       _others = [for (final n in otherNames.split(';')) _searchText(n)],
       _town = _searchText(town),
       _initials = kind == PlaceKind.school ? initials(name) : '';

  final PlaceKind kind;
  final String name;
  final String otherNames;
  final String town;
  final GeoPoint point;

  /// Well known, so it comes first when several places match.
  final bool isPopular;

  final String _name;
  final List<String> _others;
  final String _town;
  final String _initials;
}

/// A dorm from OpenStreetMap. It has no price, and may be out of date.
class ListedDorm {
  ListedDorm({
    required this.id,
    required this.name,
    this.street = '',
    this.town = '',
    this.phone = '',
    this.link = '',
    required this.point,
  }) : _name = _searchText(name);

  final String id;
  final String name;
  final String street;
  final String town;
  final String phone;
  final String link;
  final GeoPoint point;

  final String _name;

  String get address => [street, town].where((s) => s.isNotEmpty).join(', ');
}

enum CompanyField {
  it('IT and telecom'),
  engineering('Engineering'),
  finance('Business and finance'),
  media('Media and design'),
  government('Government'),
  research('Research and NGO'),
  other('Other');

  const CompanyField(this.label);
  final String label;
}

/// A company or agency from OpenStreetMap. It may not take OJT students.
class Company {
  const Company({
    required this.id,
    required this.name,
    required this.field,
    this.street = '',
    this.town = '',
    this.phone = '',
    this.link = '',
    required this.point,
  });

  final String id;
  final String name;
  final CompanyField field;
  final String street;
  final String town;
  final String phone;
  final String link;
  final GeoPoint point;

  String get address => [street, town].where((s) => s.isNotEmpty).join(', ');
}

class Directory {
  const Directory({
    required this.dorms,
    required this.places,
    this.companies = const [],
    required this.date,
  });

  final List<ListedDorm> dorms;
  final List<Place> places;
  final List<Company> companies;

  /// The day the data was downloaded, such as 2026-12-27.
  final String date;

  static Future<Directory> load([AssetBundle? bundle]) async {
    final from = bundle ?? rootBundle;
    final texts = await Future.wait([
      from.loadString('assets/data/dorms.tsv', cache: false),
      from.loadString('assets/data/places.tsv', cache: false),
      from.loadString('assets/data/date.txt', cache: false),
      from.loadString('assets/data/companies.tsv', cache: false),
    ]);
    return compute(_parse, texts);
  }

  static Directory _parse(List<String> texts) => Directory(
    dorms: parseDorms(texts[0]),
    places: parsePlaces(texts[1]),
    date: texts[2].trim(),
    companies: parseCompanies(texts[3]),
  );
}

List<ListedDorm> parseDorms(String text) => [
  for (final line in text.split('\n'))
    if (line.split('\t') case [
      final id,
      final name,
      final street,
      final town,
      final phone,
      final link,
      final lat,
      final lon,
    ])
      ListedDorm(
        id: id,
        name: name,
        street: street,
        town: town,
        phone: phone,
        link: link,
        point: (lat: double.parse(lat), lon: double.parse(lon)),
      ),
];

List<Place> parsePlaces(String text) => [
  for (final line in text.split('\n'))
    if (line.split('\t') case [
      final kind,
      final name,
      final others,
      final town,
      final lat,
      final lon,
      final top,
    ])
      Place(
        kind: PlaceKind.values.byName(kind),
        name: name,
        otherNames: others,
        town: town,
        point: (lat: double.parse(lat), lon: double.parse(lon)),
        isPopular: top == '1',
      ),
];

List<Company> parseCompanies(String text) => [
  for (final line in text.split('\n'))
    if (line.split('\t') case [
      final id,
      final name,
      final field,
      final street,
      final town,
      final phone,
      final link,
      final lat,
      final lon,
    ])
      Company(
        id: id,
        name: name,
        field: CompanyField.values.byName(field),
        street: street,
        town: town,
        phone: phone,
        link: link,
        point: (lat: double.parse(lat), lon: double.parse(lon)),
      ),
];

const _accents = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ñ': 'n', 'ç': 'c',
};
final _accent = RegExp('[${_accents.keys.join()}]');
final _apostrophe = RegExp("['’.]");
final _notWord = RegExp('[^a-z0-9]+');

/// Lower case words with single spaces, without accents and punctuation.
String plainText(String text) => text
    .toLowerCase()
    .replaceAllMapped(_accent, (m) => _accents[m[0]]!)
    .replaceAll(_apostrophe, '')
    .replaceAll(_notWord, ' ')
    .trim();

final _saint = RegExp(r'\b(st|sta|sto)\b');

/// Like [plainText], and "St", "Sta" and "Sto" match the full words.
String _searchText(String text) => plainText(text).replaceAllMapped(
  _saint,
  (m) => switch (m[1]) {
    'st' => 'saint',
    'sta' => 'santa',
    _ => 'santo',
  },
);

/// "Polytechnic University of the Philippines" gives "pup".
String initials(String name) {
  const skip = {'of', 'the', 'and', 'for', 'in', 'at', 'ng', 'sa', 'de', 'la'};
  final main = name.split(RegExp(r' [-–(]|,')).first;
  return plainText(main)
      .split(' ')
      .where((word) => word.isNotEmpty && !skip.contains(word))
      .map((word) => word[0])
      .join();
}

/// Lower is better. Null means no match.
int? _score(String query, List<String> words, Place place) {
  if (place._name == query || place._others.contains(query)) return 0;
  final names = [place._name, ...place._others];
  // Every word must start a word of the place or its town, in any order.
  for (final word in words) {
    if (word == place._initials) continue;
    if (!names.any((n) => _startsWord(n, word)) &&
        !_startsWord(place._town, word)) {
      return null;
    }
  }
  if (words.length == 1 && place._initials == query) return 1;
  // "sm" is a word in "SM City Baguio", but only a part of "Smart".
  if (names.any((n) => ' $n '.contains(' $query '))) return 2;
  if (place._name.startsWith(query)) return 3;
  // "santa mesa manila" is the area in Manila, not a school with that alias.
  bool inName(String word) => _startsWord(place._name, word);
  if (words.any(inName) &&
      words.every((w) => inName(w) || _startsWord(place._town, w))) {
    return 4;
  }
  return 5;
}

bool _startsWord(String text, String word) =>
    text.startsWith(word) || text.contains(' $word');

/// Places that match the text, best first.
List<Place> searchPlaces(List<Place> places, String text, {int limit = 20}) {
  final query = _searchText(text);
  if (query.length < 2) return const [];
  final words = query.split(' ');
  final found = <(int, Place)>[];
  for (final place in places) {
    final score = _score(query, words, place);
    if (score != null) found.add((score, place));
  }
  found.sort((a, b) {
    final (scoreA, placeA) = a;
    final (scoreB, placeB) = b;
    // Only for a match on its own name, not on its town.
    final topA = placeA.isPopular && scoreA <= 2;
    final topB = placeB.isPopular && scoreB <= 2;
    // The town itself, when only its name is typed.
    final townA = placeA.kind == PlaceKind.town && placeA._name == query;
    final townB = placeB.kind == PlaceKind.town && placeB._name == query;
    if (townA != townB) return townA ? -1 : 1;
    if (topA != topB) return topA ? -1 : 1;
    for (final order in [
      scoreA.compareTo(scoreB),
      placeA.kind.index.compareTo(placeB.kind.index),
      // A main campus usually has more short names than a branch.
      if (scoreA < 2) placeB._others.length.compareTo(placeA._others.length),
      placeA.name.length.compareTo(placeB.name.length),
      placeA.name.compareTo(placeB.name),
    ]) {
      if (order != 0) return order;
    }
    return placeA.town.compareTo(placeB.town);
  });
  return [for (final (_, place) in found.take(limit)) place];
}

/// Dorms whose name has every word of the text.
List<ListedDorm> searchDorms(
  List<ListedDorm> dorms,
  String text, {
  int limit = 5,
}) {
  final query = _searchText(text);
  if (query.length < 3) return const [];
  final words = query.split(' ');
  return dorms
      .where((d) => words.every((w) => ' ${d._name}'.contains(' $w')))
      .take(limit)
      .toList();
}

/// Straight-line distance in kilometres.
double distanceKm(GeoPoint a, GeoPoint b) {
  double rad(double degrees) => degrees * pi / 180;
  final h =
      pow(sin(rad(b.lat - a.lat) / 2), 2) +
      cos(rad(a.lat)) * cos(rad(b.lat)) * pow(sin(rad(b.lon - a.lon) / 2), 2);
  return 2 * 6371 * asin(min(1, sqrt(h)));
}

/// The town that a point is most likely in. Null if no town is within 30 km.
///
/// The five nearest places that know their town decide, and closer ones count
/// more. The nearest town center alone is wrong for about one place in seven,
/// because towns differ in size.
Place? nearestTown(List<Place> places, GeoPoint point) {
  const boxDegrees = 0.3; // A little more than 30 km.
  final towns = <(double, Place)>[];
  final known = <(double, String)>[];
  final withPlaces = <String>{};
  for (final place in places) {
    if ((place.point.lat - point.lat).abs() > boxDegrees ||
        (place.point.lon - point.lon).abs() > boxDegrees) {
      continue;
    }
    final km = distanceKm(point, place.point);
    if (place.kind == PlaceKind.town) {
      if (km < 30) towns.add((km, place));
    } else if (place.town.isNotEmpty && !place.town.startsWith('near ')) {
      withPlaces.add(place.town);
      if (km < 5) known.add((km, place.town));
    }
  }
  if (towns.isEmpty) return null;
  towns.sort((a, b) => a.$1.compareTo(b.$1));
  // OpenStreetMap has no border for some towns, so no place knows that it is
  // there. Only the neighbors could win, so the nearest center decides.
  if (!withPlaces.contains(towns.first.$2.name)) return towns.first.$2;
  known.sort((a, b) => a.$1.compareTo(b.$1));
  final votes = <String, double>{};
  for (final (km, town) in known.take(5)) {
    votes[town] = (votes[town] ?? 0) + 1 / (km + 0.05);
  }
  final names = votes.keys.toList()
    ..sort((a, b) => votes[b]!.compareTo(votes[a]!));
  for (final name in names) {
    for (final (_, town) in towns) {
      if (town.name == name) return town;
    }
  }
  return towns.first.$2;
}

String distanceText(double km) {
  if (km < 0.05) return 'under 50 m';
  if (km < 0.95) return '${(km * 10).round() * 100} m';
  return '${km.toStringAsFixed(1)} km';
}

typedef NearbyDorm = ({ListedDorm dorm, double km});

/// Dorms within [radiusKm], nearest first.
List<NearbyDorm> dormsNear(
  List<ListedDorm> dorms,
  GeoPoint point,
  double radiusKm,
) {
  final near = [
    for (final dorm in dorms) (dorm: dorm, km: distanceKm(point, dorm.point)),
  ].where((item) => item.km <= radiusKm).toList();
  return near..sort((a, b) => a.km.compareTo(b.km));
}

typedef NearbyCompany = ({Company company, double km});

/// Companies within [radiusKm], nearest first. A null [field] means all.
List<NearbyCompany> companiesNear(
  List<Company> companies,
  GeoPoint point,
  double radiusKm, {
  CompanyField? field,
}) {
  final near = [
    for (final company in companies)
      if (field == null || company.field == field)
        (company: company, km: distanceKm(point, company.point)),
  ].where((item) => item.km <= radiusKm).toList();
  return near..sort((a, b) => a.km.compareTo(b.km));
}

/// What a search such as "IT company OJT in Makati" asks for.
typedef Wish = ({bool companies, CompanyField? field, String place});

const _companyWords = {
  'company', 'companies', 'kumpanya', 'kompanya', //
  'ojt', 'internship', 'internships', 'intern', 'interns',
};
const _dormWords = {'dorm', 'dorms', 'dormitory', 'boarding', 'bedspace'};
const _nearWords = {'near', 'malapit', 'around', 'in', 'at', 'sa', 'nearby'};
const _fillers = {
  ..._nearWords, 'for', 'na', 'ng', 'the', 'mga', 'place', 'places', //
  'house', 'hiring', 'find', 'hanap', 'and', 'or',
};
const _fieldWords = {
  CompanyField.it: {
    'it', 'ict', 'tech', 'software', 'computer', 'programming', //
    'telecom', 'cybersecurity', 'networking',
  },
  CompanyField.engineering: {
    'engineering', 'construction', 'architecture', 'electrical', 'civil', //
  },
  CompanyField.finance: {
    'finance', 'accounting', 'accountancy', 'business', 'insurance', 'hr', //
  },
  CompanyField.media: {
    'media', 'design', 'multimedia', 'advertising', 'printing', //
  },
  CompanyField.government: {'government', 'govt', 'gobyerno', 'agency'},
  CompanyField.research: {'research', 'ngo'},
};

/// Null if the text is only the name of a place or dorm.
Wish? readWish(String text) {
  final words = plainText(text).split(' ');
  final companies = words.any(_companyWords.contains);
  final dorms =
      words.any(_dormWords.contains) && words.any(_nearWords.contains);
  if (!companies && !dorms) return null;
  CompanyField? field;
  final place = <String>[];
  for (final word in words) {
    if (_companyWords.contains(word) ||
        _dormWords.contains(word) ||
        _fillers.contains(word)) {
      continue;
    }
    final found = companies && field == null
        ? _fieldWords.entries
              .where((e) => e.value.contains(word))
              .firstOrNull
              ?.key
        : null;
    if (found != null) {
      field = found;
    } else {
      place.add(word);
    }
  }
  return (companies: companies, field: field, place: place.join(' '));
}
