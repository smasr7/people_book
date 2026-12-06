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
