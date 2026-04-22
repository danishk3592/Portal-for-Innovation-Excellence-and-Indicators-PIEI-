import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class UserManagementScreen extends StatefulWidget {
  final String role;
  const UserManagementScreen({super.key, required this.role});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final List<Map<String, String>> users = [
    {
      'name': 'Dr. Sarah Miller',
      'email': 's.miller@univ.edu',
      'role': 'Faculty',
      'dept': 'Computer Science',
      'status': 'Active',
    },
    {
      'name': 'Johnathan Doe',
      'email': 'j.doe@univ.edu',
      'role': 'Student',
      'dept': 'Management',
      'status': 'Active',
    },
    {
      'name': 'Marcus Vane',
      'email': 'm.vane@univ.edu',
      'role': 'Admin',
      'dept': 'Information Tech',
      'status': 'Inactive',
    },
    {
      'name': 'Emily Stone',
      'email': 'e.stone@univ.edu',
      'role': 'Faculty',
      'dept': 'Arts',
      'status': 'Active',
    },
    {
      'name': 'Alex Johnson',
      'email': 'a.johnson@univ.edu',
      'role': 'Student',
      'dept': 'Engineering',
      'status': 'Active',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'User Management',
      role: widget.role,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 20),
          _buildFiltersRow(),
          const SizedBox(height: 16),
          _buildUsersTable(),
          const SizedBox(height: 20),
          _buildBottomRow(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final cards = [
      {
        'label': 'Total Users',
        'value': '1,284',
        'icon': Icons.people_outline,
        'color': AppTheme.primary,
      },
      {
        'label': 'Active',
        'value': '1,150',
        'icon': Icons.check_circle_outline,
        'color': AppTheme.accent,
      },
      {
        'label': 'Faculty',
        'value': '120',
        'icon': Icons.school_outlined,
        'color': AppTheme.secondary,
      },
      {
        'label': 'Students',
        'value': '1,010',
        'icon': Icons.person_outline,
        'color': AppTheme.warning,
      },
      {
        'label': 'Admins',
        'value': '54',
        'icon': Icons.admin_panel_settings_outlined,
        'color': AppTheme.danger,
      },
    ];

    return Row(
      children: cards.map((c) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: c != cards.last ? 12 : 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  c['icon'] as IconData,
                  color: c['color'] as Color,
                  size: 20,
                ),
                const SizedBox(height: 8),
                Text(
                  c['value'] as String,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  c['label'] as String,
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFiltersRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search by name or email...',
              hintStyle: const TextStyle(fontSize: 13),
              prefixIcon: const Icon(Icons.search, size: 18),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildDropdown(['All Roles', 'Admin', 'Faculty', 'Student']),
        const SizedBox(width: 8),
        _buildDropdown([
          'All Departments',
          'Engineering',
          'Science',
          'Arts',
          'CS',
        ]),
        const SizedBox(width: 8),
        _buildDropdown(['All Status', 'Active', 'Inactive']),
        const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: () => _showAddUserDialog(context),
          icon: const Icon(Icons.person_add_outlined, size: 14),
          label: const Text('Add New User', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildDropdown(List<String> items) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.divider),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.first,
          items: items
              .map(
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(i, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: (_) {},
          icon: const Icon(Icons.keyboard_arrow_down, size: 16),
        ),
      ),
    );
  }

  Widget _buildUsersTable() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          // Select all row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.divider)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_box_outline_blank,
                  size: 18,
                  color: AppTheme.muted,
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'SELECT ALL',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.delete_outline, size: 14),
                  label: const Text(
                    'Bulk Delete',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.mail_outline, size: 14),
                  label: const Text(
                    'Invite Selection',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
                const Spacer(),
                Text(
                  'Showing 1-${users.length} of 1,284 users',
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: AppTheme.bg,
            child: const Row(
              children: [
                SizedBox(width: 30),
                Expanded(
                  flex: 2,
                  child: Text(
                    'USER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'EMAIL',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'ROLE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'DEPARTMENT',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'STATUS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    'ACTIONS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...users.map((u) => _buildUserRow(u)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Page 1 of 129',
                  style: TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
                Row(
                  children: [
                    _PageBtn(label: 'Previous', onTap: () {}),
                    _PageBtn(label: '1', onTap: () {}, isActive: true),
                    _PageBtn(label: '2', onTap: () {}),
                    _PageBtn(label: '3', onTap: () {}),
                    const Text('...', style: TextStyle(color: AppTheme.muted)),
                    _PageBtn(label: '129', onTap: () {}),
                    _PageBtn(label: 'Next', onTap: () {}),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(Map<String, String> u) {
    final isActive = u['status'] == 'Active';
    final roleColor = u['role'] == 'Admin'
        ? AppTheme.danger
        : u['role'] == 'Faculty'
        ? AppTheme.secondary
        : AppTheme.accent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.divider, width: 0.5)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 4),
          const Icon(
            Icons.check_box_outline_blank,
            size: 16,
            color: AppTheme.muted,
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppTheme.primary.withOpacity(0.15),
                  child: Text(
                    u['name']![0],
                    style: TextStyle(color: AppTheme.primary, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  u['name']!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              u['email']!,
              style: const TextStyle(fontSize: 12, color: AppTheme.muted),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: roleColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                u['role']!,
                style: TextStyle(
                  fontSize: 11,
                  color: roleColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(u['dept']!, style: const TextStyle(fontSize: 13)),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isActive
                    ? AppTheme.accent.withOpacity(0.1)
                    : AppTheme.muted.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                u['status']!,
                style: TextStyle(
                  fontSize: 11,
                  color: isActive ? AppTheme.accent : AppTheme.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 80,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  onPressed: () {},
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: const Icon(
                    Icons.person_remove_outlined,
                    size: 16,
                    color: AppTheme.danger,
                  ),
                  onPressed: () {},
                  tooltip: 'Remove',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quick permission overview
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 16,
                          color: AppTheme.primary,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Quick Permission Overview',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text(
                        'Manage All Roles',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PermissionColumn(
                      role: 'Administrator',
                      color: AppTheme.primary,
                      perms: [
                        'System Configuration',
                        'User Management',
                        'Financial Audits',
                      ],
                    ),
                    _PermissionColumn(
                      role: 'Faculty',
                      color: AppTheme.warning,
                      perms: [
                        'Course Creation',
                        'Grade Management',
                        'System Access (limited)',
                      ],
                    ),
                    _PermissionColumn(
                      role: 'Student',
                      color: AppTheme.accent,
                      perms: [
                        'Course Enrollment',
                        'View Grades',
                        'Administrative Rights (none)',
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // User reporting
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'User Reporting',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Generate a comprehensive audit trail of all user actions and changes within the last 30 days.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.download,
                      size: 14,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Export CSV Report',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white54),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showAddUserDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add New User'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                hint: const Text('Select Role'),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: ['Admin', 'Faculty', 'Student']
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (_) {},
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Add User'),
          ),
        ],
      ),
    );
  }
}

class _PermissionColumn extends StatelessWidget {
  final String role;
  final Color color;
  final List<String> perms;
  const _PermissionColumn({
    required this.role,
    required this.color,
    required this.perms,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                role,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
            ...perms.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(
                      p.contains('none') || p.contains('limited')
                          ? Icons.remove_circle_outline
                          : Icons.check_circle_outline,
                      size: 14,
                      color: p.contains('none') || p.contains('limited')
                          ? AppTheme.muted
                          : AppTheme.accent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        p
                            .replaceAll(' (none)', '')
                            .replaceAll(' (limited)', ''),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  const _PageBtn({
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primary : Colors.transparent,
          border: Border.all(
            color: isActive ? AppTheme.primary : AppTheme.divider,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, color: isActive ? Colors.white : null),
        ),
      ),
    );
  }
}
