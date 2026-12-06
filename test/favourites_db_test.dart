import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _makePerson({
  required String uuid,
  required String firstName,
  required String lastName,
}) {
  return Person(
    uuid: uuid,
    firstName: firstName,
    lastName: lastName,
    email: '${firstName.toLowerCase()}@example.com',
    phone: '123-456',
    city: 'Leeds',
    country: 'United Kingdom',
    postcode: 'LS1 1UR',
    nat: 'GB',
    age: 30,
    thumbnail: 'https://example.com/thumb.jpg',
    picture: 'https://example.com/large.jpg',
    birthday: DateTime.utc(1996, 4, 10),
    latitude: 53.8008,
    longitude: -1.5491,
    idValue: null,
  );
}

void main() {
  sqfliteFfiInit();

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('all() returns newest first and re-adding keeps count at 2', () async {
    final older = _makePerson(
      uuid: 'u-1',
      firstName: 'Amelia',
      lastName: 'Clarke',
    );
    final newer = _makePerson(
      uuid: 'u-2',
      firstName: 'Lucas',
      lastName: 'Bernard',
    );

    await db.add(older, savedAt: 1000);
    await db.add(newer, savedAt: 2000);

    final list = await db.all();
    expect(list.length, 2);
    expect(list.first.uuid, 'u-2');
    expect(list.last.uuid, 'u-1');

    await db.add(older, savedAt: 3000);
    expect(await db.count(), 2);
  });

  test('after remove, isFavourite returns false', () async {
    final person = _makePerson(
      uuid: 'u-3',
      firstName: 'Emma',
      lastName: 'Jensen',
    );

    await db.add(person, savedAt: 1000);
    expect(await db.isFavourite('u-3'), isTrue);

    await db.remove('u-3');
    expect(await db.isFavourite('u-3'), isFalse);
  });

  test('search handles apostrophes and v1 database migrates to v2 with notes', () async {
    final obrien = _makePerson(
      uuid: 'u-4',
      firstName: 'Liam',
      lastName: "O'Brien",
    );
    await db.add(obrien, savedAt: 1000);

    final matches = await db.search("O'Brien");
    expect(matches.length, 1);
    expect(matches.first.lastName, "O'Brien");

    final tempDir = await Directory.systemTemp.createTemp('people_book_v1_');
    final dbPath = p.join(tempDir.path, 'legacy.db');
    try {
      final v1Raw = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (rawDb, _) => rawDb.execute('''
            CREATE TABLE favourites (
              uuid       TEXT PRIMARY KEY,
              first_name TEXT NOT NULL,
              last_name  TEXT NOT NULL,
              email      TEXT NOT NULL,
              phone      TEXT NOT NULL,
              city       TEXT NOT NULL,
              country    TEXT NOT NULL,
              postcode   TEXT NOT NULL,
              nat        TEXT NOT NULL,
              age        INTEGER NOT NULL,
              thumbnail  TEXT NOT NULL,
              picture    TEXT NOT NULL,
              birthday   TEXT NOT NULL,
              latitude   REAL NOT NULL,
              longitude  REAL NOT NULL,
              id_value   TEXT,
              saved_at   INTEGER NOT NULL
            )'''),
        ),
      );
      await v1Raw.insert('favourites', {
        'uuid': 'u-v1',
        'first_name': 'Noah',
        'last_name': 'Walker',
        'email': 'noah@example.com',
        'phone': '555-0100',
        'city': 'Austin',
        'country': 'United States',
        'postcode': '73301',
        'nat': 'US',
        'age': 29,
        'thumbnail': 'https://example.com/t.jpg',
        'picture': 'https://example.com/p.jpg',
        'birthday': '1997-02-01T00:00:00.000Z',
        'latitude': 30.2672,
        'longitude': -97.7431,
        'id_value': '123-45-6789',
        'saved_at': 5000,
      });
      await v1Raw.close();

      final upgraded = await FavouritesDb.open(
        factory: databaseFactoryFfi,
        path: dbPath,
      );
      expect(await upgraded.count(), 1);
      await upgraded.updateNote('u-v1', 'Met at Flutter lab');

      final rows = await upgraded.all();
      expect(rows.single.uuid, 'u-v1');
      expect(rows.single.note, 'Met at Flutter lab');
      await upgraded.close();
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  });
}
