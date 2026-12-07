import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person makePerson(String uuid, String first) => Person(
      uuid: uuid,
      firstName: first,
      lastName: 'Test',
      email: '$first@example.com',
      phone: '123',
      city: 'Leeds',
      country: 'United Kingdom',
      postcode: '12345',
      nat: 'GB',
      age: 30,
      thumbnail: 't.jpg',
      picture: 'p.jpg',
      birthday: DateTime(1996, 1, 1),
      latitude: 1.5,
      longitude: 2.5,
    );

void main() {
  sqfliteFfiInit();

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test('newest first, and adding the same person again keeps count at 2', () async {
    await db.add(makePerson('a', 'Ann'), savedAt: DateTime(2026, 1, 1));
    await db.add(makePerson('b', "O'Brien"), savedAt: DateTime(2026, 1, 2));

    final people = await db.all();
    expect(people.map((p) => p.uuid), ['b', 'a']);

    await db.add(makePerson('a', 'Ann'));
    expect(await db.count(), 2);
  });

  test('after remove, isFavourite is false', () async {
    await db.add(makePerson('a', 'Ann'));
    expect(await db.isFavourite('a'), true);

    await db.remove('a');
    expect(await db.isFavourite('a'), false);
  });
}
