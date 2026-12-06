import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  test('status 200 with error field throws ApiException', () async {
    final client = MockClient((_) async {
      return http.Response('{"error": "down"}', 200);
    });
    final api = PeopleApi(client: client);

    await expectLater(
      api.getPeople(seed: 'lab12'),
      throwsA(
        isA<ApiException>().having((e) => e.message, 'message', 'down'),
      ),
    );
  });
}
