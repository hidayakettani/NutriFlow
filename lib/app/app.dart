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

  @override
  State<NutriFlowApp> createState() => _NutriFlowAppState();
}

class _NutriFlowAppState extends State<NutriFlowApp> {
  late final NutriFlowState _state;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _state = widget.state ?? NutriFlowState();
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
          home: AppShell(state: _state),
        );
      },
    );
  }
}
