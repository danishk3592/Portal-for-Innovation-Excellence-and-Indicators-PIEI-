import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:innovation/core/services/auth_service.dart';
import 'package:innovation/core/services/settings_service.dart';
import 'package:innovation/features/settings/settings_screen.dart';
import 'core/constants/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/set_password_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/innovations/innovations_screen.dart';
import 'features/innovations/add_innovation_screen.dart';
import 'features/innovations/innovation_detail_screen.dart';
import 'features/analytics/analytics_screen.dart';
import 'features/leaderboard/leaderboard_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/users/user_management_screen.dart';

class ThemeNotifier extends InheritedNotifier<ValueNotifier<bool>> {
  const ThemeNotifier({
    super.key,
    required ValueNotifier<bool> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ValueNotifier<bool> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeNotifier>()!.notifier!;

  static bool isDark(BuildContext context) => of(context).value;
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ValueNotifier<bool> _isDark = ValueNotifier(false);
  late final GoRouter _router;

  // ── Router ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadThemePreference();

    // main.dart already handled the invite URL:
    // - exchanged token for session via getSessionFromUrl()
    // - rewrote browser URL to /#/set-password
    // So we always start at '/' — if the URL says /set-password,
    // go_router will route there correctly from the rewritten URL.
    _router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const LoginScreen()),
        GoRoute(
          path: '/set-password',
          builder: (_, _) => const SetPasswordScreen(),
        ),
        GoRoute(
          path: '/dashboard',
          builder: (_, state) {
            final role = state.extra as String?;
            if (role != null) return DashboardScreen(role: role);
            return _RoleAwareScreen(builder: (r) => DashboardScreen(role: r));
          },
        ),
        GoRoute(
          path: '/innovations',
          builder: (_, state) {
            final role = state.extra as String?;
            if (role != null) return InnovationsScreen(role: role);
            return _RoleAwareScreen(builder: (r) => InnovationsScreen(role: r));
          },
        ),
        GoRoute(
          path: '/innovations/add',
          builder: (_, state) {
            final extra = state.extra;
            // Edit mode: extra is a Map with 'role' and 'innovation'
            if (extra is Map<String, dynamic>) {
              final role = extra['role'] as String? ?? 'admin';
              final innovation = extra['innovation'];
              return AddInnovationScreen(role: role, innovation: innovation);
            }
            // Add mode: extra is just the role string
            final role = extra as String?;
            if (role != null) return AddInnovationScreen(role: role);
            return _RoleAwareScreen(
              builder: (r) => AddInnovationScreen(role: r),
            );
          },
        ),
        GoRoute(
          path: '/analytics',
          builder: (_, state) {
            final role = state.extra as String?;
            if (role != null) return AnalyticsScreen(role: role);
            return _RoleAwareScreen(builder: (r) => AnalyticsScreen(role: r));
          },
        ),
        GoRoute(
          path: '/leaderboard',
          builder: (_, state) {
            final role = state.extra as String?;
            if (role != null) return LeaderboardScreen(role: role);
            return _RoleAwareScreen(builder: (r) => LeaderboardScreen(role: r));
          },
        ),
        GoRoute(
          path: '/reports',
          builder: (_, state) {
            final role = state.extra as String?;
            if (role != null) return ReportsScreen(role: role);
            return _RoleAwareScreen(builder: (r) => ReportsScreen(role: r));
          },
        ),
        GoRoute(
          path: '/users',
          builder: (_, state) {
            final role = state.extra as String?;
            if (role != null) return UserManagementScreen(role: role);
            return _RoleAwareScreen(
              builder: (r) => UserManagementScreen(role: r),
            );
          },
        ),
        GoRoute(
          path: '/settings',
          builder: (_, state) {
            final role = state.extra as String?;
            if (role != null) return SettingsScreen(role: role);
            return _RoleAwareScreen(builder: (r) => SettingsScreen(role: r));
          },
        ),
        GoRoute(
          path: '/innovations/detail',
          builder: (_, s) {
            final e = s.extra as Map<String, dynamic>?;
            if (e == null) return const SizedBox.shrink();
            return InnovationDetailScreen(
              role: e['role'] as String? ?? 'admin',
              submission:
                  (e['submission'] as Map?)?.cast<String, String>() ?? {},
              innovationId: e['innovationId'] as int?,
            );
          },
        ),
      ],
    );
  }

  // ── Theme preference loading ────────────────────────────────────────────

  Future<void> _loadThemePreference() async {
    try {
      final uid = AuthService.currentUserId;
      if (uid == null) return;
      final prefs = await SettingsService.fetchPreferences(uid);
      if (prefs != null && mounted) {
        _isDark.value = prefs.darkMode;
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _isDark.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeNotifier(
      notifier: _isDark,
      child: ValueListenableBuilder<bool>(
        valueListenable: _isDark,
        builder: (context, dark, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Innovation Portal',
          routerConfig: _router,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        ),
      ),
    );
  }
}

// ── Role-aware wrapper ────────────────────────────────────────────────────────

class _RoleAwareScreen extends StatefulWidget {
  final Widget Function(String role) builder;
  const _RoleAwareScreen({required this.builder});

  @override
  State<_RoleAwareScreen> createState() => _RoleAwareScreenState();
}

class _RoleAwareScreenState extends State<_RoleAwareScreen> {
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    try {
      final profile = await AuthService.getMyProfile();
      if (mounted) setState(() => _role = profile?.role ?? 'student');
    } catch (_) {
      if (mounted) setState(() => _role = 'student');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_role == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return widget.builder(_role!);
  }
}
