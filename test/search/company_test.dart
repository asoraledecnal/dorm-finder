import 'dart:io';

import 'package:dorm_finder/search/directory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final companies = parseCompanies(
    File('assets/data/companies.tsv').readAsStringSync(),
  );
  final places = parsePlaces(File('assets/data/places.tsv').readAsStringSync());
  final dorms = parseDorms(File('assets/data/dorms.tsv').readAsStringSync());

  test('every company line loads, with a field and a point in the country', () {
    final lines = File('assets/data/companies.tsv').readAsLinesSync();
    expect(companies.length, lines.length);
    expect(companies.length, greaterThan(5000));
    expect(companies.map((c) => c.id).toSet().length, companies.length);
    for (final field in CompanyField.values) {
      expect(companies.where((c) => c.field == field), isNotEmpty);
    }
    for (final c in companies) {
      expect(c.point.lat, inInclusiveRange(4, 21.5));
      expect(c.point.lon, inInclusiveRange(114, 127));
      if (c.link.isNotEmpty) expect(c.link, matches(r'^https?://[^\s]+$'));
    }
  });

  test('no barangay halls, cell sites or offices of one person', () {
    final wrong = RegExp(
      r'\b(barangay|brgy|sangguniang|tanod|atty|cell ?site)\b',
      caseSensitive: false,
    );
    expect(
      companies.where((c) => wrong.hasMatch(c.name)).map((c) => c.name),
      [],
    );
  });

  test('names use only letters that the font has', () {
    final odd = RegExp(r'[^\u0020-\u024f\u1e00-\u1eff\u2010-\u2027\u20b1]');
    for (final name in [
      ...companies.map((c) => c.name),
      ...places.map((p) => '${p.name}${p.otherNames}'),
      ...dorms.map((d) => d.name),
    ]) {
      expect(odd.hasMatch(name), isFalse, reason: name);
      expect(name, isNotEmpty);
    }
  });

  test('what the user types is understood', () {
    for (final (text, isCompany, field, place) in [
      ('IT company OJT in Makati', true, CompanyField.it, 'makati'),
      ('ojt makati', true, null, 'makati'),
      ('mga kumpanya sa Cebu City', true, null, 'cebu city'),
      (
        'engineering internship near UPLB',
        true,
        CompanyField.engineering,
        'uplb',
      ),
      ('accounting ojt', true, CompanyField.finance, ''),
      (
        'government OJT Quezon City',
        true,
        CompanyField.government,
        'quezon city',
      ),
      ('dorm near Accenture', false, null, 'accenture'),
      ('dorm malapit sa PUP', false, null, 'pup'),
      ('boarding house in Los Baños', false, null, 'los banos'),
    ]) {
      expect(readWish(text), (
        companies: isCompany,
        field: field,
        place: place,
      ), reason: text);
    }
    // Names of places and dorms are not changed.
    for (final text in ['', 'makati', 'IT Park', 'cebu dorm', 'San Miguel']) {
      expect(readWish(text), isNull, reason: text);
    }
  });

  test('the typed place is found in the real data', () {
    for (final (text, name) in [
      ('IT company OJT in Makati', 'Makati'),
      ('dorm malapit sa PUP', 'Polytechnic University of the Philippines'),
      ('dorm near accenture', 'Accenture'),
      ('ojt BGC', 'Bonifacio Global City'),
    ]) {
      final found = searchPlaces(places, readWish(text)!.place);
      expect(found.first.name, startsWith(name), reason: text);
    }
  });

  test('companies are nearest first, in the field and the distance', () {
    final makati = searchPlaces(places, 'makati').first.point;
    final all = companiesNear(companies, makati, 5);
    final it = companiesNear(companies, makati, 5, field: CompanyField.it);
    expect(it.length, inInclusiveRange(5, all.length - 1));
    expect(it.every((c) => c.company.field == CompanyField.it), isTrue);
    for (var i = 1; i < all.length; i++) {
      expect(all[i].km, inInclusiveRange(all[i - 1].km, 5));
    }
    expect(companiesNear(companies, (lat: 0, lon: 0), 25), isEmpty);
    // The next step: dorms near the first company.
    expect(dormsNear(dorms, it.first.company.point, 5), isNotEmpty);
  });
}
