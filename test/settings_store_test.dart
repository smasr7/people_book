import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('empty store returns default values and generates a seed once', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore(prefs);

    expect(store.darkMode, isFalse);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);

    final firstSeed = store.seed;
    expect(firstSeed, isNotEmpty);
    expect(store.seed, firstSeed);
  });

  test('second SettingsStore reads saved pageSize and nationalities', () async {
    SharedPreferences.setMockInitialValues({});
    final firstStore = SettingsStore(await SharedPreferences.getInstance());

    await firstStore.setPageSize(50);
    await firstStore.setNationalities(['us', 'gb']);

    final secondStore = SettingsStore(await SharedPreferences.getInstance());
    expect(secondStore.pageSize, 50);
    expect(secondStore.nationalities, ['us', 'gb']);
  });
}
