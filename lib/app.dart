import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';

/// Root OISHI application widget wiring theme, state scope, and initial route.
class OishiApp extends StatefulWidget {
  const OishiApp({super.key});

  @override
  State<OishiApp> createState() => _OishiAppState();
}

class _OishiAppState extends State<OishiApp> {
  final AppState _appState = AppState();

  @override
  void initState() {
    super.initState();
    _appState.loadPublicCatalog();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: 'OISHI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
      ),
    );
  }
}
