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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _roleFilter = 'All Roles';
  String _deptFilter = 'All Departments';
  String _statusFilter = 'All Status';
  final Set<String> _selectedEmails = {};
  static const int _pageSize = 5;
  int _currentPage = 1;

  final List<Map<String, String>> _allUsers = [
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
    {
      'name': 'Nina Patel',
      'email': 'n.patel@univ.edu',
      'role': 'Faculty',
      'dept': 'Engineering',
      'status': 'Active',
    },
    {
      'name': 'Carlos Rivera',
      'email': 'c.rivera@univ.edu',
      'role': 'Student',
      'dept': 'Computer Science',
      'status': 'Inactive',
    },
    {
      'name': 'Priya Sharma',
      'email': 'p.sharma@univ.edu',
      'role': 'Admin',
      'dept': 'Management',
      'status': 'Active',
    },
    {
      'name': 'Tom Walker',
      'email': 't.walker@univ.edu',
      'role': 'Student',
      'dept': 'Arts',
      'status': 'Active',
    },
    {
      'name': 'Linda Brooks',
      'email': 'l.brooks@univ.edu',
      'role': 'Faculty',
      'dept': 'Management',
      'status': 'Inactive',
    },
    {
      'name': 'Omar Hassan',
      'email': 'o.hassan@univ.edu',
      'role': 'Student',
      'dept': 'Engineering',
      'status': 'Active',
    },
    {
      'name': 'Yuki Tanaka',
      'email': 'y.tanaka@univ.edu',
      'role': 'Faculty',
      'dept': 'Computer Science',
      'status': 'Active',
    },
  ];

  List<Map<String, String>> get _filteredUsers {
    final q = _searchQuery.toLowerCase();
    return _allUsers.where((u) {
      final matchesSearch =
          q.isEmpty ||
          u['name']!.toLowerCase().contains(q) ||
          u['email']!.toLowerCase().contains(q);
      final matchesRole =
          _roleFilter == 'All Roles' || u['role'] == _roleFilter;
      final matchesDept =
          _deptFilter == 'All Departments' || u['dept'] == _deptFilter;
      final matchesStatus =
          _statusFilter == 'All Status' || u['status'] == _statusFilter;
      return matchesSearch && matchesRole && matchesDept && matchesStatus;
    }).toList();
  }

  int get _totalPages =>
      ((_filteredUsers.length) / _pageSize).ceil().clamp(1, 9999);

  List<Map<String, String>> get _pageUsers {
    final start = (_currentPage - 1) * _pageSize;
    final end = (start + _pageSize).clamp(0, _filteredUsers.length);
    if (start >= _filteredUsers.length) return [];
    return _filteredUsers.sublist(start, end);
  }

  bool get _allOnPageSelected =>
      _pageUsers.isNotEmpty &&
      _pageUsers.every((u) => _selectedEmails.contains(u['email']));

  void _toggleSelectAll() {
    setState(() {
      if (_allOnPageSelected) {
        for (final u in _pageUsers) {
          _selectedEmails.remove(u['email']);
        }
      } else {
        for (final u in _pageUsers) {
          _selectedEmails.add(u['email']!);
        }
      }
    });
  }

  void _bulkDelete() {
    if (_selectedEmails.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No users selected.')));
      return;
    }
    final count = _selectedEmails.length;
    setState(() {
      _allUsers.removeWhere((u) => _selectedEmails.contains(u['email']));
      _selectedEmails.clear();
      if (_currentPage > _totalPages) _currentPage = _totalPages;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$count user(s) deleted.'),
        backgroundColor: AppTheme.danger,
      ),
    );
  }

  void _inviteSelection() {
    if (_selectedEmails.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No users selected.')));
      return;
    }
    final count = _selectedEmails.length;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Invitation sent to $count user(s).'),
        backgroundColor: AppTheme.accent,
      ),
    );
  }

  void _goToPage(int page) =>
      setState(() => _currentPage = page.clamp(1, _totalPages));

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    return AppLayout(
      title: 'User Management',
      role: widget.role,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(context),
          const SizedBox(height: 20),
          _buildFiltersRow(context),
          const SizedBox(height: 16),
          _buildUsersTable(context),
          const SizedBox(height: 20),
          _buildBottomRow(context),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    final t = TC.of(context);
    final cards = [
      {
        'label': 'Total Users',
        'value': '1,284',
        'icon': Icons.people_outline,
        'color': t.primary,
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
              color: t.card,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8),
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
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: t.text,
                  ),
                ),
                Text(
                  c['label'] as String,
                  style: TextStyle(fontSize: 12, color: t.muted),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFiltersRow(BuildContext context) {
    final t = TC.of(context);
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            style: TextStyle(fontSize: 13, color: t.text),
            onChanged: (v) => setState(() {
              _searchQuery = v;
              _currentPage = 1;
            }),
            decoration: InputDecoration(
              hintText: 'Search by name or email...',
              hintStyle: TextStyle(fontSize: 13, color: t.muted),
              prefixIcon: Icon(Icons.search, size: 18, color: t.muted),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, size: 16, color: t.muted),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _currentPage = 1;
                        });
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: t.div),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildDropdown(
          context: context,
          value: _roleFilter,
          items: const ['All Roles', 'Admin', 'Faculty', 'Student'],
          onChanged: (v) => setState(() {
            _roleFilter = v!;
            _currentPage = 1;
          }),
        ),
        const SizedBox(width: 8),
        _buildDropdown(
          context: context,
          value: _deptFilter,
          items: const [
            'All Departments',
            'Engineering',
            'Computer Science',
            'Management',
            'Arts',
            'Information Tech',
          ],
          onChanged: (v) => setState(() {
            _deptFilter = v!;
            _currentPage = 1;
          }),
        ),
        const SizedBox(width: 8),
        _buildDropdown(
          context: context,
          value: _statusFilter,
          items: const ['All Status', 'Active', 'Inactive'],
          onChanged: (v) => setState(() {
            _statusFilter = v!;
            _currentPage = 1;
          }),
        ),
        const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: () => _showAddUserDialog(context),
          icon: const Icon(Icons.person_add_outlined, size: 14),
          label: const Text('Add New User', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required BuildContext context,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final t = TC.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: t.div),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: t.card,
          style: TextStyle(fontSize: 13, color: t.text),
          items: items
              .map(
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(i, style: TextStyle(fontSize: 13, color: t.text)),
                ),
              )
              .toList(),
          onChanged: onChanged,
          icon: Icon(Icons.keyboard_arrow_down, size: 16, color: t.muted),
        ),
      ),
    );
  }

  Widget _buildUsersTable(BuildContext context) {
    final t = TC.of(context);
    final page = _pageUsers;
    final filtered = _filteredUsers;

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          // Bulk action bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.div)),
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: _toggleSelectAll,
                  child: Icon(
                    _allOnPageSelected
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    size: 18,
                    color: _allOnPageSelected ? t.primary : t.muted,
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: _toggleSelectAll,
                  child: Text(
                    _allOnPageSelected ? 'DESELECT ALL' : 'SELECT ALL',
                    style: TextStyle(fontSize: 11, color: t.primary),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _bulkDelete,
                  icon: const Icon(Icons.delete_outline, size: 14),
                  label: const Text(
                    'Bulk Delete',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _inviteSelection,
                  icon: const Icon(Icons.mail_outline, size: 14),
                  label: const Text(
                    'Invite Selection',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: TextButton.styleFrom(foregroundColor: t.primary),
                ),
                const Spacer(),
                Text(
                  filtered.isEmpty
                      ? 'No users found'
                      : 'Showing ${(_currentPage - 1) * _pageSize + 1}–'
                            '${((_currentPage - 1) * _pageSize + page.length)} '
                            'of ${filtered.length} users',
                  style: TextStyle(fontSize: 12, color: t.muted),
                ),
              ],
            ),
          ),
          // Column headers
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: t.bg,
            child: Row(
              children: [
                const SizedBox(width: 30),
                Expanded(
                  flex: 2,
                  child: Text(
                    'USER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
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
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'ROLE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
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
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'STATUS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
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
                      color: t.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: t.div),
          if (page.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(Icons.person_search, size: 32, color: t.muted),
                  const SizedBox(height: 8),
                  Text(
                    'No users match the current filters.',
                    style: TextStyle(color: t.muted, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            ...page.map((u) => _buildUserRow(context, u)),
          // Pagination footer
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Page $_currentPage of $_totalPages',
                  style: TextStyle(fontSize: 12, color: t.muted),
                ),
                _buildPaginationRow(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationRow(BuildContext context) {
    final t = TC.of(context);
    final total = _totalPages;
    final current = _currentPage;
    final buttons = <Widget>[];

    buttons.add(
      _PageBtn(
        label: 'Previous',
        onTap: current > 1 ? () => _goToPage(current - 1) : null,
        isActive: false,
      ),
    );

    final pagesToShow = <int>[];
    if (total <= 5) {
      for (int i = 1; i <= total; i++) {
        pagesToShow.add(i);
      }
    } else {
      pagesToShow.addAll([1, 2, 3]);
      if (!pagesToShow.contains(current)) pagesToShow.add(current);
      pagesToShow.add(total);
    }
    pagesToShow.sort();

    int? prev;
    for (final p in pagesToShow) {
      if (prev != null && p - prev > 1) {
        buttons.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text('...', style: TextStyle(color: t.muted)),
          ),
        );
      }
      buttons.add(
        _PageBtn(
          label: '$p',
          isActive: p == current,
          onTap: () => _goToPage(p),
        ),
      );
      prev = p;
    }

    buttons.add(
      _PageBtn(
        label: 'Next',
        onTap: current < total ? () => _goToPage(current + 1) : null,
        isActive: false,
      ),
    );

    return Row(children: buttons);
  }

  Widget _buildUserRow(BuildContext context, Map<String, String> u) {
    final t = TC.of(context);
    final isActive = u['status'] == 'Active';
    final isSelected = _selectedEmails.contains(u['email']);
    final roleColor = u['role'] == 'Admin'
        ? AppTheme.danger
        : u['role'] == 'Faculty'
        ? AppTheme.secondary
        : AppTheme.accent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? t.primary.withOpacity(0.05) : null,
        border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => setState(() {
              if (isSelected) {
                _selectedEmails.remove(u['email']);
              } else {
                _selectedEmails.add(u['email']!);
              }
            }),
            child: Icon(
              isSelected ? Icons.check_box : Icons.check_box_outline_blank,
              size: 16,
              color: isSelected ? t.primary : t.muted,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: t.primary.withOpacity(0.15),
                  child: Text(
                    u['name']![0],
                    style: TextStyle(color: t.primary, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  u['name']!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: t.text,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              u['email']!,
              style: TextStyle(fontSize: 12, color: t.muted),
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
            child: Text(
              u['dept']!,
              style: TextStyle(fontSize: 13, color: t.text),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isActive
                    ? AppTheme.accent.withOpacity(0.1)
                    : t.muted.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                u['status']!,
                style: TextStyle(
                  fontSize: 11,
                  color: isActive ? AppTheme.accent : t.muted,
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
                  icon: Icon(Icons.edit_outlined, size: 16, color: t.muted),
                  onPressed: () {},
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: const Icon(
                    Icons.person_remove_outlined,
                    size: 16,
                    color: AppTheme.danger,
                  ),
                  onPressed: () {
                    setState(() {
                      _allUsers.removeWhere((x) => x['email'] == u['email']);
                      _selectedEmails.remove(u['email']);
                      if (_currentPage > _totalPages) {
                        _currentPage = _totalPages;
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${u['name']} removed.'),
                        backgroundColor: AppTheme.danger,
                      ),
                    );
                  },
                  tooltip: 'Remove',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomRow(BuildContext context) {
    final t = TC.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield_outlined, size: 16, color: t.primary),
                        const SizedBox(width: 6),
                        Text(
                          'Quick Permission Overview',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: t.text,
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
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: t.primary,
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
    final t = TC.of(context);
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    String? selectedRole;
    String? selectedDept;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: t.card,
          title: Text('Add New User', style: TextStyle(color: t.text)),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    style: TextStyle(color: t.text),
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      labelStyle: TextStyle(color: t.muted),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: t.div),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailController,
                    style: TextStyle(color: t.text),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: TextStyle(color: t.muted),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: t.div),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!v.contains('@')) return 'Enter a valid email';
                      if (_allUsers.any((u) => u['email'] == v.trim())) {
                        return 'Email already exists';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    hint: Text('Select Role', style: TextStyle(color: t.muted)),
                    dropdownColor: t.card,
                    style: TextStyle(fontSize: 13, color: t.text),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: t.div),
                      ),
                    ),
                    items: ['Admin', 'Faculty', 'Student']
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text(r, style: TextStyle(color: t.text)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setDialogState(() => selectedRole = v),
                    validator: (v) => v == null ? 'Please select a role' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedDept,
                    hint: Text(
                      'Select Department',
                      style: TextStyle(color: t.muted),
                    ),
                    dropdownColor: t.card,
                    style: TextStyle(fontSize: 13, color: t.text),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: t.div),
                      ),
                    ),
                    items:
                        [
                              'Computer Science',
                              'Engineering',
                              'Management',
                              'Arts',
                              'Information Tech',
                            ]
                            .map(
                              (d) => DropdownMenuItem(
                                value: d,
                                child: Text(d, style: TextStyle(color: t.text)),
                              ),
                            )
                            .toList(),
                    onChanged: (v) => setDialogState(() => selectedDept = v),
                    validator: (v) =>
                        v == null ? 'Please select a department' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final newUser = {
                  'name': nameController.text.trim(),
                  'email': emailController.text.trim(),
                  'role': selectedRole!,
                  'dept': selectedDept!,
                  'status': 'Active',
                };
                setState(() {
                  _allUsers.insert(0, newUser);
                  _currentPage = 1;
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${newUser['name']} added successfully.'),
                    backgroundColor: AppTheme.accent,
                  ),
                );
              },
              child: const Text('Add User'),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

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
    final t = TC.of(context);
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
                          ? t.muted
                          : AppTheme.accent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        p
                            .replaceAll(' (none)', '')
                            .replaceAll(' (limited)', ''),
                        style: TextStyle(fontSize: 11, color: t.text),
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
  final VoidCallback? onTap;
  final bool isActive;
  const _PageBtn({
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    final disabled = onTap == null;
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? t.primary : Colors.transparent,
          border: Border.all(
            color: isActive
                ? t.primary
                : disabled
                ? t.div.withOpacity(0.5)
                : t.div,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive
                ? Colors.white
                : disabled
                ? t.muted.withOpacity(0.4)
                : t.text,
          ),
        ),
      ),
    );
  }
}
