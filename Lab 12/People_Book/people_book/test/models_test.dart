import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture parses: 3 people, String postcode, double coordinates', () {
    final json = jsonDecode(File('test/fixtures/people.json').readAsStringSync())
        as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);

    expect(page.people.length, 3);
    expect(page.people.first.postcode, isA<String>());
    expect(page.people.first.latitude, isA<double>());
    expect(page.people.first.longitude, isA<double>());
  });

  test('numeric postcode and null id value do not crash', () {
    final map = {
      'name': {'first': 'Ann', 'last': 'Lee'},
      'location': {
        'city': 'Leeds',
        'country': 'United Kingdom',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': '134.8719'},
      },
      'email': 'ann@example.com',
      'login': {'uuid': 'abc-123'},
      'dob': {'date': '1985-03-12T10:00:00.000Z', 'age': 41},
      'phone': '01234',
      'id': {'name': 'NINO', 'value': null},
      'picture': {'large': 'l.jpg', 'thumbnail': 't.jpg'},
      'nat': 'GB',
    };

    final person = Person.fromJson(map);

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
  });
}