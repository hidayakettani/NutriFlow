import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/app_state.dart';
import 'core/storage/open.dart';
import 'core/services/recovery_stub.dart'
    if (dart.library.js_interop) 'core/services/recovery_web.dart';
import 'shared/widgets/reset_password.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final recovery = takeRecovery();
  if (recovery != null) {
    runApp(ResetPassword(token: recovery));
    return;
  }
  try {
    final library = LocalLibrary(await openCookbook());
    runApp(NutriFlowApp(state: await library.load()));
  } catch (_) {
    // Never replace an unreadable library with a fresh demo.
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No pudimos abrir tu recetario. Revisá el almacenamiento y volvé a abrir la app. No borres los datos.',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
