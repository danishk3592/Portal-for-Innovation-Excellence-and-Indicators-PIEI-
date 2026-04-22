import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';

class AppLayout extends StatelessWidget {
  final Widget child;
  final String title;
  final String role;

  const AppLayout({
    super.key,
    required this.child,
    required this.title,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Row(
        children: [
          _Sidebar(role: role),
          Expanded(
            child: Column(
              children: [
                _TopBar(title: title, role: role),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final String role;
  const _Sidebar({required this.role});

  @override
  Widget build(BuildContext context) {
    final items = _navItems(role);

    return Container(
      width: 220,
      color: AppTheme.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.hub, color: Colors.white, size: 28),
                const SizedBox(height: 8),
                const Text(
                  'Innovation Portal',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  _roleLabel(role),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 8),
          ...items.map(
            (item) => _NavItem(
              icon: item['icon'] as IconData,
              label: item['label'] as String,
              route: item['route'] as String,
              role: role,
            ),
          ),
          const Spacer(),
          const Divider(color: Colors.white24, height: 1),
          _NavItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            route: '/settings',
            role: role,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Admin Console';
      case 'faculty':
        return 'Faculty Access';
      default:
        return 'Student View';
    }
  }

  List<Map<String, dynamic>> _navItems(String role) {
    final common = [
      {
        'icon': Icons.dashboard_outlined,
        'label': 'Dashboard',
        'route': '/dashboard',
      },
      {
        'icon': Icons.lightbulb_outline,
        'label': 'Innovations',
        'route': '/innovations',
      },
      {
        'icon': Icons.bar_chart_outlined,
        'label': 'Analytics',
        'route': '/analytics',
      },
      {
        'icon': Icons.emoji_events_outlined,
        'label': 'Leaderboard',
        'route': '/leaderboard',
      },
      {
        'icon': Icons.description_outlined,
        'label': 'Reports',
        'route': '/reports',
      },
    ];
    if (role == 'admin') {
      common.add({
        'icon': Icons.people_outline,
        'label': 'User Management',
        'route': '/users',
      });
    }
    return common;
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final String role;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    final isActive = currentRoute.startsWith(route);

    return InkWell(
      onTap: () => context.go(route, extra: role),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : Colors.white70,
              size: 18,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white70,
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  final String role;

  const _TopBar({required this.title, required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      color: AppTheme.card,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const Spacer(),
          Container(
            width: 220,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.bg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.divider),
            ),
            child: const TextField(
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle: TextStyle(fontSize: 13),
                prefixIcon: Icon(Icons.search, size: 18),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.secondary,
            child: Text(
              role[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
