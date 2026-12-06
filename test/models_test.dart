import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture parses three people with String postcode and double coordinates', () {
    final raw = File('test/fixtures/people.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);

    expect(page.people.length, 3);
    expect(page.seed, 'lab12');
    expect(page.page, 1);

    final first = page.people.first;
    expect(first.fullName, 'Douglas Cruz');
    expect(first.postcode, isA<String>());
    expect(first.postcode, '20672');
    expect(first.latitude, isA<double>());
    expect(first.longitude, isA<double>());
    expect(first.latitude, closeTo(87.3217, 0.0001));
    expect(first.longitude, closeTo(-113.9607, 0.0001));
    expect(first.birthday.year, 1974);
    expect(page.people[2].idValue, isNull);
  });

  test('hand-written map with int postcode and null id.value does not crash', () {
    final map = <String, dynamic>{
      'login': {'uuid': 'u-100'},
      'name': {'first': 'Amelia', 'last': 'Clarke'},
      'email': 'amelia@example.com',
      'phone': '0123-456789',
      'nat': 'GB',
      'dob': {'date': '1998-05-14T10:00:00.000Z', 'age': 28},
      'id': {'name': 'NINO', 'value': null},
      'picture': {
        'thumbnail': 'https://example.com/thumb.jpg',
        'large': 'https://example.com/large.jpg',
      },
      'location': {
        'city': 'Leeds',
        'country': 'United Kingdom',
        'postcode': 12345,
        'coordinates': {'latitude': '53.8008', 'longitude': '-1.5491'},
      },
    };

    final person = Person.fromJson(map);
    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, closeTo(53.8008, 0.0001));
    expect(person.longitude, closeTo(-1.5491, 0.0001));
  });
}
