import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'widgets/app_shell.dart';
import 'widgets/loading_overlay.dart';

class FundoraApp extends StatefulWidget {
  const FundoraApp({super.key});

  @override
  State<FundoraApp> createState() => _FundoraAppState();
}

class _FundoraAppState extends State<FundoraApp> {
  final AuthService _authService = AuthService();
  ThemeMode _themeMode = ThemeMode.light;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    });
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  void _handleAuthChanged() {
    setState(() {});
  }

  void _handleLogout() {
    _authService.logout();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final session = _authService.currentSession;

    final Widget screen;
    if (_isInitializing) {
      screen = const FundoraLoadingScreen(key: ValueKey('splash'));
    } else if (session != null) {
      screen = AppShell(
        key: const ValueKey('shell'),
        session: session,
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
        onLogout: _handleLogout,
      );
    } else {
      screen = LoginScreen(
        key: const ValueKey('login'),
        authService: _authService,
        onLoginSuccess: _handleAuthChanged,
      );
    }

    return MaterialApp(
      title: 'Fundora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: screen,
      ),
    );
  }
}
