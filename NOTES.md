## Part 1

**Run peek.dart twice with a seed, then without. What changed, and why does a seed matter for paging and for tests?**

With `seed=lab12` I got the same three people both times: Douglas, Ibralina and ایلیا. Without a seed, every run gave different people (Léa, Jeff, Vicki, then عسل, Caitlin, Grigorije), and the server made up a new random seed each time and showed it in `info`. The seed decides who comes back. For paging, page 2 of a seed is always the same, so "Load more" really continues the list. Without a seed, page 2 would be unrelated to page 1. For tests, a seed gives the same data every time, so a test can expect exact results.

**Find a two-level nested object, a number sent as a string, and a unique id.**

- Nested two levels deep: `location.street` (an object inside `location`).
- Number sent as a string: `location.coordinates.latitude`, which looks like `"-69.8246"` in quotes.
- Unique id: `login.uuid`. The API has no numeric id, so I use this.

**Request results=20 with nat=us,gb,nl and print the postcode types.**

I saw two types: `int` and `String`. Some countries send the postcode as a number and others as text (for example UK codes have letters). That is why the model uses `.toString()` and stores the postcode as a `String`. `as String` or `as int` would crash for some people.

**Add gender=female to the seeded request. Is the filter respected together with a seed?**

Yes. All returned people were female, and repeating the request gave the same people. So a seed and a filter work together: same seed plus same filter gives the same list.

**There is no total in info. What does that mean for a Load more button?**

`info` only has seed, results, page and version. The server never gives a total and never says "no more people". So the button can't know when to stop, and the user can keep loading more pages. The app only has to handle a failed request (no internet or server down) by keeping the people already shown.


## Part 2

**`coordinates.latitude` arrives as `"-69.8246"`. What happens with `as double`? What is the right call?**

Using `as double` crashes at runtime with a `TypeError` because the JSON sends coordinates as strings in quotes, not numbers. Dart does not convert a `String` to a `double` with a cast. The right call is `double.parse(coordinates['latitude'] as String)`.

**The response also contains `login.password` and its hashes. Your model ignores them. Why is ignoring every key you do not need the right default?**

First, we should not keep sensitive data like passwords, salts or hashes in memory or save them into SQLite later when the app has no use for them. Second, ignoring extra keys keeps `Person` small and avoids breaking the app if the API changes or removes fields we never needed anyway.

## Part 3

**Retry keeps the seed and pull to refresh changes it. Why is that the right behaviour for each?**

When the user taps Retry after an error, they still want the list that failed to load, so keeping the same seed tries to fetch that exact list again. When the user pulls to refresh on an already loaded list, they are asking for new random people, so picking a new seed gives a fresh list instead of showing the same people again.

**Lab 11 needed a second request for details and this lab does not. What in the two APIs explains the difference?**

In Lab 11 the API had an endpoint for fetching a single item by id with full details. `randomuser.me` already returns every field we asked for in `inc` right inside the list response, and it has no endpoint to look up one generated user by `uuid` later anyway. So passing the `Person` object straight to the details screen avoids an extra network call and is the only way it can work.

## Part 4

**Sort these into belongs in `shared_preferences` or does not, with one reason each: the theme, a login token, 500 favourite people, the last seed.**

- **Theme**: Belongs in `shared_preferences` because it is a single small `bool` setting read at startup.
- **Login token**: Does **not** belong in `shared_preferences` because preferences are stored in plain text without encryption (a login token belongs in secure storage like Keystore/Keychain).
- **500 favourite people**: Does **not** belong in `shared_preferences` because it is a large list of structured records that we need to search, sort, update and delete individually (that belongs in SQLite).
- **Last seed**: Belongs in `shared_preferences` because it is one short `String` value used to restore the user's last list.

**Misspell the key in one getter only. Does the compiler complain? What does the user see?**

No, the compiler does not complain at all because keys are just plain `String` values. At runtime, the setter writes to the real key while the misspelled getter looks up a different key that was never saved, gets `null`, and falls back to the default value every time. The user sees their setting snap back to the default whenever the store is read again.

**With Device Explorer in Android Studio, find the file where your values are stored. What format is it, and what do your keys look like inside?**

On Android it is stored at `/data/data/com.example.people_book/shared_prefs/FlutterSharedPreferences.xml`. The format is XML, and the plugin adds `flutter.` in front of every key name, so they look like `flutter.dark_mode`, `flutter.page_size`, `flutter.nationalities` and `flutter.seed`.

**Uninstall the app and install it again. What happened to the settings?**

All settings were wiped back to their defaults (light theme, 20 per page, empty nationalities and a brand-new seed), because Android deletes the app's private `/data/data/com.example.people_book/` directory when the app is uninstalled.

## Part 5

**SQLite type chosen for `birthday` (T16)**

I stored `birthday` as `TEXT` using `birthday.toIso8601String()` and read it back with `DateTime.parse(row['birthday'] as String)`. SQLite has no built-in `DateTime` type, and ISO-8601 text is readable in App Inspection, preserves the exact timestamp, and parses back cleanly in Dart.

**Write `search` once with the text interpolated into the SQL string and search for `O'Brien`. What happens, and what does `whereArgs` do differently?**

If we interpolate the text directly, the query becomes `WHERE first_name LIKE '%O'Brien%' OR last_name LIKE '%O'Brien%'`. The apostrophe inside `O'Brien` closes the SQL string early, leaving `Brien%'` outside the quotes, so SQLite throws a `DatabaseException` syntax error (and in general this also opens the query to SQL injection). With `LIKE ?` and `whereArgs`, SQLite compiles the SQL structure first and binds `%O'Brien%` separately as pure text data, so the apostrophe is matched safely as a normal character.

**After T16, the app on a phone that already had the database fails with `no such column`. Why? Name two ways to fix it and say which one is acceptable for an app that real users have installed.**

`onCreate` runs only when `people_book.db` does not exist yet. On a phone that already created the database earlier, changing the `CREATE TABLE` string in code does not update the existing file on disk, so inserting the new fields fails with `no such column`. Two ways to fix it are:
1. Uninstall the app (or delete the `.db` file) so `onCreate` builds the table again from scratch.
2. Increase the database `version` number and add the missing columns with `ALTER TABLE` inside `onUpgrade`.

Only the second option (`version` + `onUpgrade`) is acceptable when real users have the app installed, because reinstalling deletes all of their saved data.

**Why does the table store the whole person and not only the uuid?**

`randomuser.me` cannot look up a single person by `uuid` later, and the favourites screen must work with no internet connection at all. Saving the whole flattened `Person` row in SQLite means the favourites list and the person's details screen have everything they need offline after a restart.

**Open the database with App Inspection in Android Studio and run `SELECT nat, COUNT(*) FROM favourites GROUP BY nat`. Paste the result.**

```text
nat | COUNT(*)
----+---------
BR  | 1
IR  | 1
US  | 2
```

## Checkpoint Questions

**1. Trace one person from the HTTP response to a favourites row, and back onto the screen after a restart with no network. Name every type it passes through (`String`, `Map`, `Person`, row, state) and the file where each step happens.**

1. **HTTP `String` to JSON `Map`** (`lib/data/people_api.dart`): `_client.get(uri)` returns the response body as a `String`, and `jsonDecode` converts it into a `Map<String, dynamic>`.
2. **JSON `Map` to `Person`** (`lib/models/people_page.dart`, `lib/models/person.dart`): `PeoplePage.fromJson` reads the `results` list of maps and calls `Person.fromJson` on each entry, flattening the nested maps into a `Person` inside `PeoplePage`.
3. **`Person` to list state and screen** (`lib/cubit/people_cubit.dart`, `lib/screens/people_screen.dart`, `lib/widgets/person_tile.dart`): `PeopleCubit.load()` emits a `PeopleLoaded` state holding `List<Person>`, and `PeopleScreen` renders each `Person` with `PersonTile`.
4. **`Person` to row `Map` to SQLite row** (`lib/cubit/favourites_cubit.dart`, `lib/models/person.dart`, `lib/data/favourites_db.dart`): When starred, `FavouritesCubit.toggle(person)` calls `FavouritesDb.add(person)`. `person.toMap()` turns the `Person` into a flat `Map<String, Object?>` with snake_case keys, `add` attaches `saved_at`, and `_db.insert` writes it as a row in the `favourites` table.
5. **SQLite row back to screen offline after restart** (`lib/main.dart`, `lib/data/favourites_db.dart`, `lib/models/person.dart`, `lib/cubit/favourites_cubit.dart`, `lib/screens/favourites_screen.dart`): On startup `main()` awaits `FavouritesDb.open()` and starts `FavouritesCubit..load()`. `FavouritesDb.all()` queries the table and gets each SQLite row as a `Map<String, Object?>`, `Person.fromMap` rebuilds each `Person`, `FavouritesCubit` emits `FavouritesLoaded` (with `List<Person>` and `Set<String>` uuids), and `FavouritesScreen` draws the saved people on screen with zero network calls.

**2. The app uses three places for data: the network, `shared_preferences` and SQLite. For each, name one thing this app keeps there and one reason it does not belong in the other two.**

- **Network (`randomuser.me`)**: Supplies fresh generated people pages. They do not belong in `shared_preferences` because preferences are not meant for large structured lists, and they do not belong in SQLite permanently because the user has not chosen to keep every browsed page.
- **`shared_preferences`**: Stores small settings such as `dark_mode`, `page_size`, `nationalities` and `seed`. They cannot go on the network because the API is read-only with no user account, and putting four simple key-value settings into a SQLite table would add schema and query boilerplate for no benefit.
- **SQLite (`people_book.db`)**: Stores the user's favourite people and their notes. They cannot stay only on the network because the API never stores user data, has no lookup-by-uuid endpoint and fails offline; they do not belong in `shared_preferences` because we need to sort by `saved_at`, search names with `LIKE`, count rows and update individual notes.

**3. What do `seed` and `page` do together, and why does the app save the seed?**

`seed` locks the random generator on the server to one deterministic list of people, and `page` selects which chunk of that list to fetch (`1`, `2`, `3`, ...). Without the same `seed`, `page=2` would just generate a brand-new random batch instead of continuing page 1. The app saves `seed` in `shared_preferences` so that retrying after a failure, changing page size, or restarting the app brings back the same people until the user pulls to refresh for a new seed.

**4. When does `onCreate` run and when does `onUpgrade` run? What does a user lose if your fix for a schema change is to reinstall the app?**

`onCreate` runs once when the database file is created for the very first time. `onUpgrade` runs when the database file already exists on the phone with a lower version number than the `version` passed to `openDatabase` (such as moving from version 1 to version 2). If you rely on reinstalling the app for schema changes, the user loses all of their saved favourites, custom notes and app settings.

**5. Why must every value in a query go through `?`, and why are preference keys constants? Give the bug each rule prevents.**

- Passing query values through `?` (`whereArgs`) makes SQLite treat user input strictly as data rather than executable SQL. It prevents query crashes or SQL injection when a name or note contains special characters like a single quote (for example searching for `O'Brien`).
- Defining preference keys as `static const` strings means the compiler checks the identifier in one place instead of relying on repeated string literals. It prevents a silent typo bug (like writing `'dark_mode'` in the setter and `'darkMode'` in the getter) where the compiler reports no error, the getter always reads `null`, and the app keeps resetting to the default value.
