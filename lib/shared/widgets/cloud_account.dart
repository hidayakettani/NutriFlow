import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../app/app_state.dart';
import '../../core/services/cloud.dart';

class CloudAccount extends StatelessWidget {
  const CloudAccount({super.key, required this.state});
  final NutriFlowState state;
  @override
  Widget build(BuildContext context) {
    final api = state.library?.cloud;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.cloud_outlined),
        title: Text(api?.email ?? 'Cuenta y sincronización'),
        subtitle: Text(
          state.syncWarning ??
              (api == null
                  ? 'Conectá tu celular y tu compu'
                  : 'Sincronizar ahora o cerrar sesión'),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final next = await showDialog<NutriFlowState>(
            context: context,
            barrierDismissible: false,
            builder: (_) => _AccountDialog(state),
          );
          if (context.mounted && next != null) {
            next.navigateTo(AppDestination.settings);
            NutriFlowApp.switchLibrary(context, next);
          }
        },
      ),
    );
  }
}

class _AccountDialog extends StatefulWidget {
  const _AccountDialog(this.state);
  final NutriFlowState state;
  @override
  State<_AccountDialog> createState() => _DialogState();
}

class _DialogState extends State<_AccountDialog> {
  final email = TextEditingController(), password = TextEditingController();
  bool busy = false, copy = false, reset = false, visible = false;
  String message = '';
  late final library = widget.state.library!;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> run(String action) async {
    setState(() {
      busy = true;
      message = '';
    });
    Cloud? created;
    try {
      if (action == 'reset') {
        if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
            .hasMatch(email.text.trim())) {
          throw const CloudError('Ingresá un correo válido.');
        }
        created = Cloud();
        await created.requestReset(email.text);
        reset = false;
        message = 'Si existe la cuenta, te llegará un enlace. Abrilo en la compu con NutriFlow web en marcha. Después iniciá sesión acá.';
        return;
      }
      await widget.state.flushed;
      if (widget.state.storageError != null) {
        throw const CloudError('Primero resolvé el error de guardado local.');
      }
      NutriFlowState? next;
      if (action == 'logout') {
        next = await LocalLibrary(library.db).load();
        try {
          await library.cloud!.logout();
        } catch (_) {
          /* Local session cleared even offline. */
        }
      } else if (action == 'sync') {
        next = await library.synchronize();
        if (next == null) {
          message = 'Todo sincronizado.';
          return;
        }
      } else {
        final api = created = Cloud();
        if (!api.configured) {
          throw const CloudError(
            'Esta versión aún no está conectada a Supabase.',
          );
        }
        if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                .hasMatch(email.text.trim()) ||
            password.text.isEmpty) {
          throw const CloudError('Completá el correo y la contraseña.');
        }
        final connected = await api.login(
          email.text,
          password.text,
          register: action == 'register',
        );
        password.clear();
        if (!connected) {
          message =
              'Revisá la bandeja de entrada y el spam de ${email.text.trim()}. Si recibís un enlace, confirmá tu cuenta. Después elegí Iniciar sesión.';
          return;
        }
        final account = LocalLibrary(library.db, cloud: api);
        next = await account.load();
        try {
          next = await account.synchronize(seed: copy ? library : null) ?? next;
        } on CloudError catch (e) {
          if (e != Cloud.conflict) rethrow;
          next!.syncWarning = e.message;
        }
        created = null;
      }
      if (mounted) Navigator.pop(context, next);
    } on CloudError catch (e) {
      message = e.message;
    } on StaleLibrary {
      message = 'Otra pestaña guardó cambios. Volvé a abrir la app.';
    } catch (_) {
      message = 'No pudimos conectar. Revisá internet y volvé a intentar.';
    } finally {
      created?.client.close();
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signed = library.cloud != null;
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        title: Text(
          signed
              ? 'Sincronización'
              : reset
              ? 'Recuperar contraseña'
              : 'Mi cuenta',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!signed) ...[
                Text(
                  reset
                      ? 'Te enviaremos un enlace al correo de tu cuenta. Abrilo en la compu donde esté corriendo NutriFlow web.'
                      : 'La biblioteca local queda separada. Volvé a iniciar sesión al abrir la app.',
                ),
                TextField(
                  controller: email,
                  enabled: !busy,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                  ),
                ),
                if (!reset) ...[
                  TextField(
                    controller: password,
                    enabled: !busy,
                    obscureText: !visible,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      suffixIcon: IconButton(
                        tooltip: visible
                            ? 'Ocultar contraseña'
                            : 'Mostrar contraseña',
                        onPressed: busy
                            ? null
                            : () => setState(() => visible = !visible),
                        icon: Icon(
                          visible ? Icons.visibility_off : Icons.visibility,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() {
                            reset = true;
                            visible = false;
                            password.clear();
                            message = '';
                          }),
                    child: const Text('Olvidé mi contraseña'),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: copy,
                    onChanged: busy ? null : (v) => setState(() => copy = v!),
                    title: const Text(
                      'Copiar mis datos locales y fotos si la cuenta está vacía',
                    ),
                  ),
                ],
              ] else ...[
                Text(library.cloud!.email),
                const Text(
                  'Sincronizá antes de cambiar de dispositivo y al volver. Al cerrar sesión, la copia de tu cuenta queda guardada en este dispositivo.',
                ),
              ],
              if (message.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Semantics(liveRegion: true, child: Text(message)),
                ),
              if (busy) const LinearProgressIndicator(),
            ],
          ),
        ),
        actions: busy
            ? []
            : [
                TextButton(
                  onPressed: () {
                    if (reset) {
                      setState(() {
                        reset = false;
                        message = '';
                      });
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Volver'),
                ),
                if (!reset)
                  TextButton(
                    onPressed: () => run(signed ? 'logout' : 'register'),
                    child: Text(signed ? 'Cerrar sesión' : 'Crear cuenta'),
                  ),
                FilledButton(
                  onPressed: () => run(
                    signed
                        ? 'sync'
                        : reset
                        ? 'reset'
                        : 'login',
                  ),
                  child: Text(
                    signed
                        ? 'Sincronizar ahora'
                        : reset
                        ? 'Enviar enlace'
                        : 'Iniciar sesión',
                  ),
                ),
              ],
      ),
    );
  }
}
