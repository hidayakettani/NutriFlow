import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../features/dashboard/presentation/widgets/app_shell.dart';
import 'app_state.dart';

/// Root widget for the NutriFlow application supporting Light and Dark themes.
class NutriFlowApp extends StatefulWidget {
  const NutriFlowApp({super.key, this.state});

  /// Optional injected state controller for deterministic widget testing.
  final NutriFlowState? state;
  static void switchLibrary(BuildContext context, NutriFlowState next) {
    final root = context.findAncestorStateOfType<_NutriFlowAppState>()!;
    root._switch(next);
  }

  @override
  State<NutriFlowApp> createState() => _NutriFlowAppState();
}

class _NutriFlowAppState extends State<NutriFlowApp> {
  late NutriFlowState _state;
  late bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _state = widget.state ?? NutriFlowState();
  }

  void _switch(NutriFlowState next) {
    final old = _state;
    final disposeOld = _ownsState;
    setState(() {
      _state = next;
      _ownsState = true;
    });
    if (disposeOld) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        old.dispose();
      });
    }
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _state.themeMode,
          builder: (context, child) => Column(
            children: [
              if (_state.storageError != null)
                Material(
                  child: SafeArea(
                    bottom: false,
                    child: ListTile(
                      title: Text(_state.storageError!),
                      trailing: IconButton(
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Reintentar',
                        onPressed: _state.retrySave,
                      ),
                    ),
                  ),
                ),
              Expanded(child: child!),
            ],
          ),
          home: AppShell(key: ObjectKey(_state), state: _state),
        );
      },
    );
  }
}
