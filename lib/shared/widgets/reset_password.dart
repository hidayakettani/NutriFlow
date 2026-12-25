import 'package:material_ui/material_ui.dart';

import '../../core/services/cloud.dart';
import '../../core/theme/app_theme.dart';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key, required this.token, this.api});
  final String token;
  final Cloud? api;
  @override
  State<ResetPassword> createState() => _ResetState();
}

class _ResetState extends State<ResetPassword> {
  late final api = widget.api ?? Cloud();
  final first = TextEditingController(), second = TextEditingController();
  bool busy = true, done = false, verified = false, visible = false;
  String message = '';
  static const invalid =
      'Este enlace venció o no es válido. Pedí uno nuevo desde Mi cuenta.';

  @override
  void initState() {
    super.initState();
    verify();
  }

  Future<void> verify() async {
    try {
      await api.recoveryEmail(widget.token);
      verified = true;
    } on CloudError catch (e) {
      message = e == Cloud.expired ? invalid : e.message;
    } catch (_) {
      message =
          'No pudimos verificar el enlace. Revisá tu conexión y pedí otro.';
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> save() async {
    if (busy || !verified || done) return;
    if (first.text.length < 8 || first.text != second.text) {
      setState(
        () => message = first.text.length < 8
            ? 'Usá al menos 8 caracteres.'
            : 'Las contraseñas no coinciden.',
      );
      return;
    }
    setState(() {
      busy = true;
      message = '';
    });
    try {
      await api.changePassword(first.text);
      if (!mounted) return;
      first.clear();
      second.clear();
      done = true;
      message = 'Ya podés cerrar esta pestaña e iniciar sesión en NutriFlow con tu nueva contraseña.';
    } on CloudError catch (e) {
      if (e == Cloud.expired) verified = false;
      message = verified ? e.message : invalid;
    } catch (_) {
      message = 'No pudimos confirmar el cambio. Revisá tu conexión.';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  void dispose() {
    first.dispose();
    second.dispose();
    api.client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'NutriFlow',
                        style: TextStyle(
                          fontFamily: 'PlayfairDisplay',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff193d28),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        done ? 'Contraseña actualizada' : 'Nueva contraseña',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (verified && !done) ...[
                        Text(api.email),
                        const Text('Si no es tu cuenta, cerrá esta pestaña.'),
                        for (final field in [first, second])
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: TextField(
                              controller: field,
                              obscureText: !visible,
                              enabled: !busy,
                              autocorrect: false,
                              enableSuggestions: false,
                              autofillHints: const [AutofillHints.newPassword],
                              decoration: InputDecoration(
                                labelText: field == first
                                    ? 'Nueva contraseña (mín. 8)'
                                    : 'Repetí la contraseña',
                              ),
                            ),
                          ),
                        TextButton(
                          onPressed: busy
                              ? null
                              : () => setState(() => visible = !visible),
                          child: Text(
                            visible
                                ? 'Ocultar contraseñas'
                                : 'Mostrar contraseñas',
                          ),
                        ),
                        FilledButton(
                          onPressed: busy ? null : save,
                          child: const Text('Guardar contraseña'),
                        ),
                      ],
                      if (busy) const LinearProgressIndicator(),
                      if (message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(message),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
