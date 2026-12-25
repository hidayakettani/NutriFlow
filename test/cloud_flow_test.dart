import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:nutriflow/core/services/cloud.dart';

Cloud api(MockClientHandler handler) => Cloud(
  url: 'https://test.supabase.co',
  key: 'sb_publishable_test',
  client: MockClient(handler),
);

void main() {
  for (final (status, code, hint) in [
    (400, 'email_not_confirmed', 'Falta confirmar'),
    (400, 'invalid_credentials', 'no coinciden'),
    (403, 'email_address_not_authorized', 'administrador'),
    (429, 'over_email_send_rate_limit', 'límite de correos'),
    (422, 'weak_password', 'más larga'),
  ]) {
    test('Account guidance for $code', () async {
      final cloud = api(
        (_) async => http.Response(
          jsonEncode({'code': status, 'error_code': code, 'msg': 'PRIVATE'}),
          status,
        ),
      );
      await expectLater(
        cloud.login('p@example.com', 'test'),
        throwsA(
          isA<CloudError>().having(
            (e) => e.message,
            'hint',
            allOf(contains(hint), isNot(contains('PRIVATE'))),
          ),
        ),
      );
      expect(cloud.owner, isEmpty);
    });
  }
  test('Pending confirmation does not open a session', () async {
    final cloud = api((r) async {
      expect(r.url.path, '/auth/v1/signup');
      return http.Response('{"id":"pending"}', 200);
    });
    expect(await cloud.login('p@example.com', 'test', register: true), isFalse);
    expect(cloud.owner, isEmpty);
  });
  test(
    'Temporary refresh failure can be retried without an anonymous read',
    () async {
      var attempts = 0;
      final cloud = api((r) async {
        if (r.url.path == '/auth/v1/token') {
          expect(r.headers['Authorization'], isNull);
          if (attempts++ == 1) return http.Response('Unavailable', 503);
          return http.Response(
            jsonEncode({
              'user': {'id': 'one', 'email': 'p@example.com'},
              'access_token': 'token$attempts',
              'refresh_token': 'r',
            }),
            200,
          );
        }
        expect(r.headers['Authorization'], isNotNull);
        return r.headers['Authorization'] == 'Bearer token3'
            ? http.Response('[]', 200)
            : http.Response('{}', 401);
      });
      await cloud.login('p@example.com', 'test');
      await expectLater(cloud.pull(0), throwsA(isA<CloudError>()));
      expect(await cloud.pull(0), (0, null));
    },
  );
  test(
    'Photo retry verifies stored content before writing a snapshot',
    () async {
      var matches = false;
      final cloud = api((r) async {
        if (r.url.path.startsWith('/storage/')) {
          if (r.method == 'POST') {
            return http.Response('{"error":"Duplicate"}', 400);
          }
          return http.Response.bytes(matches ? [1, 2, 3] : [9], 200);
        }
        expect(matches, isTrue);
        return http.Response('1', 200);
      })..owner = 'one';
      final data = {
        'recipes': [
          {'photo': 'AQID'},
        ],
      };
      await expectLater(cloud.push(0, data), throwsA(isA<CloudError>()));
      matches = true;
      expect(await cloud.push(0, data), 1);
    },
  );
  test('History lists past plans once per day, newest first', () {
    final state = NutriFlowState(initialDate: DateTime(2026, 12, 23));
    expect(state.pastMenuDays, [
      DateTime(2026, 12, 22),
      DateTime(2026, 12, 21),
    ]);
    expect(
      state.menuTitles(state.pastMenuDays.last),
      contains('Salmón teriyaki'),
    );
  });
}
