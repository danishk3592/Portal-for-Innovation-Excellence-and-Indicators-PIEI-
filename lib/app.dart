import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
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
          builder: (context, state) =>
              AddInnovationScreen(role: state.extra as String? ?? 'student'),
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
      ],
    );

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Innovation Portal',
      routerConfig: router,
      theme: AppTheme.lightTheme(),
    );
  }
}
