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
