import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutriflow/core/services/cloud.dart';
import 'package:nutriflow/shared/widgets/reset_password.dart';

Cloud api(MockClientHandler handler) => Cloud(
  url: 'https://test.supabase.co',
  key: 'sb_publishable_test',
  client: MockClient(handler),
);

void main() {
  test('Recovery requests only the email address', () async {
    final cloud = api((req) async {
      expect(req.method, 'POST');
      expect(req.url.path, '/auth/v1/recover');
      expect(jsonDecode(req.body), {'email': 'p@example.com'});
      expect(req.headers['Authorization'], isNull);
      return http.Response('{}', 200);
    });
    await cloud.requestReset(' p@example.com ');
  });
  testWidgets('An expired link does not show password fields', (tester) async {
    final cloud = api((req) async => http.Response('{}', 401));
    await tester.pumpWidget(ResetPassword(token: 'stale', api: cloud));
    await tester.pumpAndSettle();
    expect(find.textContaining('venció'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
  testWidgets(
    'Confirm the account and validate both entries before an update',
    (tester) async {
      var writes = 0;
      final cloud = api((req) async {
        expect(req.headers['Authorization'], 'Bearer example');
        expect(req.url.path, '/auth/v1/user');
        if (req.method == 'PUT') {
          writes++;
          expect(jsonDecode(req.body), {'password': 'new-password'});
        }
        return http.Response('{"email":"p@example.com"}', 200);
      });
      await tester.pumpWidget(ResetPassword(token: 'example', api: cloud));
      await tester.pumpAndSettle();
      expect(find.text('p@example.com'), findsOneWidget);
      final fields = find.byType(TextField);
      await tester.enterText(fields.first, 'new-password');
      await tester.tap(find.text('Guardar contraseña'));
      await tester.pumpAndSettle();
      expect(writes, 0);
      await tester.enterText(fields.last, 'new-password');
      await tester.tap(find.text('Guardar contraseña'));
      await tester.pumpAndSettle();
      expect(writes, 1);
      expect(find.text('Contraseña actualizada'), findsOneWidget);
      await expectLater(cloud.changePassword('replay'), throwsA(Cloud.expired));
    },
  );
}
