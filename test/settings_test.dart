import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutriflow/app/app.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:sembast/sembast_memory.dart';

void main() {
  testWidgets(
    'Phone settings support theme changes and local account validation',
    (tester) async {
      tester.view.physicalSize = const Size(412, 870);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = (await tester.runAsync(
        () => newDatabaseFactoryMemory().openDatabase('settings'),
      ))!;
      addTearDown(db.close);
      final state = NutriFlowState(library: LocalLibrary(db));
      state.navigateTo(AppDestination.settings);
      await tester.pumpWidget(NutriFlowApp(state: state));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.textContaining('Todavía no hay sincronización'),
        findsNothing,
      );
      final initial = state.isDarkMode;
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      expect(state.isDarkMode, !initial);
      await tester.tap(find.text('Cuenta y sincronización'));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.first, 'paula');
      await tester.enterText(fields.last, 'sample');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Completá el correo y la contraseña.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await state.flushed;
      state.dispose();
    },
  );
}
