import 'dart:convert';
import 'dart:io';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final fixtureBytes = utf8.encode(
    File('test/fixtures/people.json').readAsStringSync(),
  );
  late SettingsStore settingsStore;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'seed': 'lab12'});
    settingsStore = SettingsStore(await SharedPreferences.getInstance());
  });

  blocTest<PeopleCubit, PeopleState>(
    'load() emits [PeopleLoading, PeopleLoaded]',
    build: () {
      final client = MockClient((_) async {
        return http.Response.bytes(
          fixtureBytes,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      return PeopleCubit(PeopleApi(client: client), settingsStore);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<PeopleLoading>(),
      isA<PeopleLoaded>()
          .having((s) => s.people.length, 'people.length', 3)
          .having((s) => s.seed, 'seed', 'lab12'),
    ],
  );
}
