import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:nutriflow/core/services/cloud.dart';
import 'package:sembast/sembast_memory.dart';

import 'local_library_test.dart' show sample;

void main() {
  test('two devices share opt-in recipes, photos and goals but preserve conflicting edits', () async {
    final factory = newDatabaseFactoryMemory();
    final phone = await factory.openDatabase('phone');
    final pc = await factory.openDatabase('pc');
    addTearDown(phone.close);
    addTearDown(pc.close);
    var rev = 0;
    Map? snapshot;
    final photos = <String, List<int>>{};
    final client = MockClient((req) async {
      http.Response ok(Object o) =>
          http.Response.bytes(utf8.encode(jsonEncode(o)), 200);
      if (req.url.path.startsWith('/auth/')) {
        return ok({
          'access_token': 'test',
          'refresh_token': 'test',
          'user': {'id': 'one', 'email': 'p@example.com'},
        });
      }
      expect(req.headers['Authorization'], 'Bearer test');
      if (req.url.path.startsWith('/storage/')) {
        final name = req.url.pathSegments.last;
        if (req.method == 'POST') {
          photos[name] = req.bodyBytes;
          return ok({});
        }
        return http.Response.bytes(photos[name]!, 200);
      }
      if (req.method == 'POST') {
        final data = jsonDecode(req.body);
        expect(data['expected_revision'], rev);
        snapshot = data['snapshot'];
        return ok(++rev);
      }
      return ok([
        if (snapshot != null) {'payload': snapshot, 'revision': rev},
      ]);
    });
    Future<Cloud> connect() async {
      final c = Cloud(
        url: 'https://test.supabase.co',
        key: 'sb_publishable_test',
        client: client,
      );
      await c.login('p@example.com', 'test');
      return c;
    }

    final local = LocalLibrary(phone);
    final original = await local.load();
    original.updateProfileName('Local');
    await original.saveRecipe(sample(bytes: Uint8List.fromList([1, 2, 3])));
    final account = LocalLibrary(phone, cloud: await connect());
    await account.load();
    expect(await account.synchronize(), isNull);
    expect(rev, 0);
    final first = (await account.synchronize(seed: local))!;
    expect(photos.length, 1);
    expect(jsonEncode(snapshot), isNot(contains('AQID')));
    final other = LocalLibrary(pc, cloud: await connect());
    await other.load();
    final second = (await other.synchronize())!;
    expect(second.recipeById('local_test')!.photo, orderedEquals([1, 2, 3]));
    second.updateProfileName('Paula');
    second.setGoal(PersonalGoal.balanced);
    await second.flushed;
    await second.library!.synchronize();
    final restored = (await first.library!.synchronize())!;
    expect(restored.profileName, 'Paula');
    expect(restored.goal, PersonalGoal.balanced);
    expect((await local.load()).profileName, 'Local');
    restored.updateProfileName('A');
    second.updateProfileName('B');
    await Future.wait([restored.flushed, second.flushed]);
    await second.library!.synchronize();
    await expectLater(restored.library!.synchronize(), throwsA(Cloud.conflict));
    expect((await restored.library!.load()).profileName, 'A');
    expect(snapshot!['profile']['name'], 'B');
  });
}
