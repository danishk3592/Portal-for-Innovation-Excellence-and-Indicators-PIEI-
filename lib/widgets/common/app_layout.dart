import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app.dart';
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
    final isDark = ThemeNotifier.isDark(context);
    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.bg,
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

// ─── Sidebar ─────────────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  final String role;
  const _Sidebar({required this.role});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeNotifier.isDark(context);
    final items = _navItems(role);

    final sidebarBg = isDark ? AppTheme.darkSurface : AppTheme.primary;
    final divColor = isDark ? AppTheme.darkDivider : Colors.white24;
    final logoIconColor = isDark ? AppTheme.darkPrimary : Colors.white;
    final logoTextColor = isDark ? AppTheme.darkText : Colors.white;
    final subtitleColor = isDark
        ? AppTheme.darkMuted
        : Colors.white.withOpacity(0.6);
    final logoutColor = isDark ? AppTheme.darkMuted : Colors.white70;

    return Container(
      width: 220,
      color: sidebarBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.hub, color: logoIconColor, size: 28),
                const SizedBox(height: 8),
                Text(
                  'Innovation Portal',
                  style: TextStyle(
                    color: logoTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  _roleLabel(role),
                  style: TextStyle(color: subtitleColor, fontSize: 11),
                ),
              ],
            ),
          ),
          Divider(color: divColor, height: 1),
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
          Divider(color: divColor, height: 1),
          _NavItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            route: '/settings',
            role: role,
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Icon(Icons.logout, color: logoutColor, size: 20),
            title: Text(
              'Logout',
              style: TextStyle(color: logoutColor, fontSize: 13),
            ),
            dense: true,
            onTap: () => context.go('/'),
          ),
          const SizedBox(height: 8),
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
    final items = [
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
      items.add({
        'icon': Icons.people_outline,
        'label': 'User Management',
        'route': '/users',
      });
    }
    return items;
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
    final isDark = ThemeNotifier.isDark(context);
    final currentRoute = GoRouterState.of(context).uri.toString();
    final isActive = currentRoute.startsWith(route);

    final activeBg = isDark
        ? AppTheme.darkPrimary.withOpacity(0.2)
        : Colors.white.withOpacity(0.15);
    final activeBorder = isDark
        ? AppTheme.darkPrimary.withOpacity(0.5)
        : Colors.transparent;
    final activeColor = isDark ? AppTheme.darkText : Colors.white;
    final inactiveColor = isDark ? AppTheme.darkMuted : Colors.white70;

    return InkWell(
      onTap: () => context.go(route, extra: role),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? activeBorder : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isActive ? activeColor : inactiveColor, size: 18),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isActive ? activeColor : inactiveColor,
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

// ─── TopBar ──────────────────────────────────────────────────────────────────

class _TopBar extends StatefulWidget {
  final String title;
  final String role;
  const _TopBar({required this.title, required this.role});

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  final TextEditingController _searchController = TextEditingController();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  final List<Map<String, dynamic>> _allPages = [
    {
      'label': 'Dashboard',
      'route': '/dashboard',
      'icon': Icons.dashboard_outlined,
    },
    {
      'label': 'Innovations',
      'route': '/innovations',
      'icon': Icons.lightbulb_outline,
    },
    {
      'label': 'Add Innovation',
      'route': '/innovations/add',
      'icon': Icons.add_circle_outline,
    },
    {
      'label': 'Analytics',
      'route': '/analytics',
      'icon': Icons.bar_chart_outlined,
    },
    {
      'label': 'Leaderboard',
      'route': '/leaderboard',
      'icon': Icons.emoji_events_outlined,
    },
    {
      'label': 'Reports',
      'route': '/reports',
      'icon': Icons.description_outlined,
    },
    {
      'label': 'User Management',
      'route': '/users',
      'icon': Icons.people_outline,
    },
    {
      'label': 'Settings',
      'route': '/settings',
      'icon': Icons.settings_outlined,
    },
  ];

  List<Map<String, dynamic>> _getResults(String query) {
    if (query.isEmpty) return [];
    return _allPages
        .where(
          (p) => (p['label'] as String).toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
  }

  void _showOverlay(List<Map<String, dynamic>> results, bool isDark) {
    _removeOverlay();
    if (results.isEmpty) return;

    final cardColor = isDark ? AppTheme.darkCard : AppTheme.card;
    final borderColor = isDark ? AppTheme.darkDivider : AppTheme.divider;
    final textColor = isDark ? AppTheme.darkText : const Color(0xFF111827);
    final mutedColor = isDark ? AppTheme.darkMuted : AppTheme.muted;
    final iconColor = isDark ? AppTheme.darkPrimary : AppTheme.primary;

    _overlayEntry = OverlayEntry(
      builder: (ctx) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _removeOverlay,
        child: Stack(
          children: [
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: const Offset(0, 40),
              child: Material(
                elevation: 8,
                color: cardColor,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 220,
                  constraints: const BoxConstraints(maxHeight: 220),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderColor),
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    children: results.map((p) {
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          p['icon'] as IconData,
                          size: 16,
                          color: iconColor,
                        ),
                        title: Text(
                          p['label'] as String,
                          style: TextStyle(fontSize: 13, color: textColor),
                        ),
                        subtitle: Text(
                          p['route'] as String,
                          style: TextStyle(fontSize: 10, color: mutedColor),
                        ),
                        onTap: () {
                          _removeOverlay();
                          _searchController.clear();
                          GoRouter.of(
                            context,
                          ).go(p['route'] as String, extra: widget.role);
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _removeOverlay();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeNotifier.isDark(context);

    final barBg = isDark ? AppTheme.darkCard : AppTheme.card;
    final barBorder = isDark ? AppTheme.darkDivider : AppTheme.divider;
    final searchBg = isDark ? AppTheme.darkSurface : AppTheme.bg;
    final searchBord = isDark ? AppTheme.darkDivider : AppTheme.divider;
    final hintColor = isDark ? AppTheme.darkMuted : AppTheme.muted;
    final titleColor = isDark ? AppTheme.darkText : const Color(0xFF111827);
    final iconColor = isDark ? AppTheme.darkMuted : Colors.black54;

    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: barBg,
        border: Border(bottom: BorderSide(color: barBorder, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Text(
            widget.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
          const Spacer(),

          // Search
          CompositedTransformTarget(
            link: _layerLink,
            child: SizedBox(
              width: 220,
              height: 36,
              child: Container(
                decoration: BoxDecoration(
                  color: searchBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: searchBord),
                ),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(fontSize: 13, color: titleColor),
                  onChanged: (v) {
                    final results = _getResults(v);
                    if (v.isEmpty)
                      _removeOverlay();
                    else
                      _showOverlay(results, isDark);
                  },
                  onTapOutside: (_) {
                    _removeOverlay();
                    _searchController.clear();
                  },
                  decoration: InputDecoration(
                    hintText: 'Search pages...',
                    hintStyle: TextStyle(fontSize: 13, color: hintColor),
                    prefixIcon: Icon(Icons.search, size: 18, color: hintColor),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          IconButton(
            icon: Icon(Icons.notifications_outlined, color: iconColor),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No new notifications'),
                duration: Duration(seconds: 2),
              ),
            ),
          ),

          const SizedBox(width: 8),

          _ProfileMenu(role: widget.role),
        ],
      ),
    );
  }
}

// ─── Profile Menu ─────────────────────────────────────────────────────────────

class _ProfileMenu extends StatelessWidget {
  final String role;
  const _ProfileMenu({required this.role});

  String get _userName {
    switch (role) {
      case 'admin':
        return 'Admin Sarah';
      case 'faculty':
        return 'Dr. J. Smith';
      default:
        return 'Alex P.';
    }
  }

  String get _userEmail {
    switch (role) {
      case 'admin':
        return 'sarah@institute.edu';
      case 'faculty':
        return 'j.smith@institute.edu';
      default:
        return 'alex.p@institute.edu';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeNotifier.isDark(context);
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.card;
    final textColor = isDark ? AppTheme.darkText : const Color(0xFF111827);
    final mutedColor = isDark ? AppTheme.darkMuted : AppTheme.muted;
    final primaryColor = isDark ? AppTheme.darkPrimary : AppTheme.primary;
    final borderColor = isDark ? AppTheme.darkDivider : AppTheme.divider;

    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: borderColor),
      ),
      onSelected: (value) {
        if (value == 'settings' || value == 'profile') {
          context.go('/settings', extra: role);
          if (value == 'profile') {
            Future.delayed(const Duration(milliseconds: 300), () {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Opened Profile tab in Settings'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            });
          }
        } else if (value == 'logout') {
          context.go('/');
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: primaryColor,
                child: Text(
                  role[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _userName,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: textColor,
                    ),
                  ),
                  Text(
                    _userEmail,
                    style: TextStyle(fontSize: 11, color: mutedColor),
                  ),
                ],
              ),
            ],
          ),
        ),
        PopupMenuDivider(height: 1),
        PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 16, color: mutedColor),
              const SizedBox(width: 10),
              Text('Profile', style: TextStyle(fontSize: 13, color: textColor)),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 16, color: mutedColor),
              const SizedBox(width: 10),
              Text(
                'Settings',
                style: TextStyle(fontSize: 13, color: textColor),
              ),
            ],
          ),
        ),
        PopupMenuDivider(height: 1),
        PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              const Icon(Icons.logout, size: 16, color: AppTheme.danger),
              const SizedBox(width: 10),
              const Text(
                'Logout',
                style: TextStyle(fontSize: 13, color: AppTheme.danger),
              ),
            ],
          ),
        ),
      ],
      child: CircleAvatar(
        radius: 16,
        backgroundColor: primaryColor,
        child: Text(
          role[0].toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
