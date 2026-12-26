import 'package:dorm_finder/logic/input_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FR-3 amounts', () {
    const valid = {
      '0': 0,
      '3500': 350000,
      '3,500': 350000,
      '3500.5': 350050,
      '0.01': 1,
      '000012': 1200,
      ' 60 ': 6000,
      '999,999.99': 99999999,
    };
    for (final entry in valid.entries) {
      test('accepts "${entry.key}"', () {
        final result = parseAmount(entry.key);
        expect(result.value, entry.value);
        expect(result.error, isNull);
      });
    }

    for (final text in [
      '-1',
      'abc',
      '1.234',
      '1,00',
      '1000000',
      '1,000,000',
      '99999999999999999999',
    ]) {
      test('rejects "$text"', () {
        final result = parseAmount(text);
        expect(result.value, isNull);
        expect(result.error, isNotNull);
      });
    }

    test('FR-2 empty means unknown, not zero', () {
      final result = parseAmount('  ');
      expect(result.value, isNull);
      expect(result.error, isNull);
    });
  });

  test('FR-3 checks travel time', () {
    expect(parseTravelMinutes('0').value, 0);
    expect(parseTravelMinutes('600').value, 600);
    expect(parseTravelMinutes('').error, isNull);
    for (final text in ['601', '-1', '1.5', 'abc', '99999999999999999999']) {
      expect(parseTravelMinutes(text).error, isNotNull, reason: text);
    }
  });

  test('FR-1 checks the name', () {
    expect(validateName('Dorm A'), isNull);
    expect(validateName('a' * 100), isNull);
    expect(validateName('   '), isNotNull);
    expect(validateName('a' * 101), isNotNull);
  });
}
