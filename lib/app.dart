import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:innovation/features/settings/settings_screen.dart';
import 'core/constants/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/innovations/innovations_screen.dart';
import 'features/innovations/add_innovation_screen.dart';
import 'features/innovations/innovation_detail_screen.dart';
import 'features/analytics/analytics_screen.dart';
import 'features/leaderboard/leaderboard_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/users/user_management_screen.dart';

// ─── Global theme notifier ──────────────────────────────────────────────────
// Any screen can call: ThemeNotifier.of(context).toggle()
class ThemeNotifier extends InheritedNotifier<ValueNotifier<bool>> {
  const ThemeNotifier({
    super.key,
    required ValueNotifier<bool> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ValueNotifier<bool> of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<ThemeNotifier>()!
        .notifier!;
  }

  static bool isDark(BuildContext context) => of(context).value;
}

// ─── App ────────────────────────────────────────────────────────────────────
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ValueNotifier<bool> _isDark = ValueNotifier(false);

  static final _router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) =>
            DashboardScreen(role: state.extra as String? ?? 'student'),
      ),
      GoRoute(
        path: '/innovations',
        builder: (context, state) =>
            InnovationsScreen(role: state.extra as String? ?? 'student'),
      ),
      GoRoute(
        path: '/innovations/add',
        builder: (context, state) => () {
          final extra = state.extra;
          if (extra is Map) {
            return AddInnovationScreen(
              role: extra['role'] as String? ?? 'student',
              innovation: extra['innovation'],
            );
          }
          return AddInnovationScreen(role: extra as String? ?? 'student');
        }(),
      ),
      GoRoute(
        path: '/innovations/detail',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return InnovationDetailScreen(
            role: extra['role'] as String,
            submission: extra['submission'] as Map<String, String>,
          );
        },
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) =>
            AnalyticsScreen(role: state.extra as String? ?? 'student'),
      ),
      GoRoute(
        path: '/leaderboard',
        builder: (context, state) =>
            LeaderboardScreen(role: state.extra as String? ?? 'student'),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) =>
            ReportsScreen(role: state.extra as String? ?? 'student'),
      ),
      GoRoute(
        path: '/users',
        builder: (context, state) =>
            UserManagementScreen(role: state.extra as String? ?? 'admin'),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) {
          final role = (state.extra as String?) ?? 'admin';
          return SettingsScreen(role: role);
        },
      ),
    ],
  );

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
        builder: (context, dark, _) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Innovation Portal',
            routerConfig: _router,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          );
        },
      ),
    );
  }
}
