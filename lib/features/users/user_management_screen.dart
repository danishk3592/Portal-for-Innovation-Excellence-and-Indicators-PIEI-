import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/user_service.dart';
import '../../widgets/common/app_layout.dart';

class UserManagementScreen extends StatefulWidget {
  final String role;
  const UserManagementScreen({super.key, required this.role});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  List<Profile> _users = [];
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';
  String _selectedRole = 'All Roles';
  String _selectedDept = 'All Departments';

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await UserService.fetchAll();
      if (mounted)
        setState(() {
          _users = data;
          _isLoading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
    }
  }

  List<Profile> get _filtered {
    return _users.where((u) {
      final roleMatch = _selectedRole == 'All Roles' || u.role == _selectedRole;
      final deptMatch =
          _selectedDept == 'All Departments' || u.department == _selectedDept;
      final searchMatch =
          _searchQuery.isEmpty ||
          (u.fullName?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
              false) ||
          (u.email?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
              false);
      return roleMatch && deptMatch && searchMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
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
          _buildContent(context),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    final t = TC.of(context);
    final total = _users.length;
    final admins = _users.where((u) => u.role == 'admin').length;
    final faculty = _users.where((u) => u.role == 'faculty').length;
    final students = _users.where((u) => u.role == 'student').length;

    final cards = [
      {
        'label': 'Total Users',
        'value': '$total',
        'icon': Icons.people_outline,
        'color': AppTheme.primary,
      },
      {
        'label': 'Admins',
        'value': '$admins',
        'icon': Icons.admin_panel_settings_outlined,
        'color': AppTheme.danger,
      },
      {
        'label': 'Faculty',
        'value': '$faculty',
        'icon': Icons.school_outlined,
        'color': AppTheme.secondary,
      },
      {
        'label': 'Students',
        'value': '$students',
        'icon': Icons.person_outline,
        'color': AppTheme.accent,
      },
    ];

    return Row(
      children: cards
          .map(
            (c) => Expanded(
              child: Container(
                margin: EdgeInsets.only(right: c != cards.last ? 12 : 0),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 8,
                    ),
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
            ),
          )
          .toList(),
    );
  }

  Widget _buildFiltersRow(BuildContext context) {
    final t = TC.of(context);
    return Row(
      children: [
        Expanded(
          child: TextField(
            style: TextStyle(color: t.text),
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search by name or email...',
              hintStyle: TextStyle(fontSize: 13, color: t.muted),
              prefixIcon: Icon(Icons.search, size: 18, color: t.muted),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: t.bg,
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildDropdown(
          context,
          ['All Roles', 'admin', 'faculty', 'student'],
          _selectedRole,
          (v) => setState(() => _selectedRole = v!),
        ),
        const SizedBox(width: 8),
        _buildDropdown(
          context,
          [
            'All Departments',
            'Engineering',
            'Computer Science',
            'Management',
            'Arts',
            'Administration',
          ],
          _selectedDept,
          (v) => setState(() => _selectedDept = v!),
        ),
        const SizedBox(width: 12),
        IconButton(
          icon: Icon(Icons.refresh, color: t.primary),
          onPressed: _fetchUsers,
        ),
        const SizedBox(width: 4),
        ElevatedButton.icon(
          onPressed: () => _showAddUserDialog(context),
          icon: const Icon(Icons.person_add_outlined, size: 14),
          label: const Text('Add New User', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    BuildContext context,
    List<String> items,
    String value,
    void Function(String?) onChanged,
  ) {
    final t = TC.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: t.div),
        borderRadius: BorderRadius.circular(8),
        color: t.bg,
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

  Widget _buildContent(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: AppTheme.danger, size: 48),
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppTheme.danger)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchUsers,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    final filtered = _filtered;
    final t = TC.of(context);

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
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: t.bg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: t.div)),
            ),
            child: Row(
              children: [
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
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Text('No users found', style: TextStyle(color: t.muted)),
              ),
            )
          else
            ...filtered.map((u) => _buildUserRow(context, u)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Showing ${filtered.length} of ${_users.length} users',
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(BuildContext context, Profile u) {
    final t = TC.of(context);
    final roleColor = u.role == 'admin'
        ? AppTheme.danger
        : u.role == 'faculty'
        ? AppTheme.secondary
        : AppTheme.accent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: t.primary.withOpacity(0.15),
                  child: Text(
                    (u.fullName?.isNotEmpty == true)
                        ? u.fullName![0].toUpperCase()
                        : '?',
                    style: TextStyle(color: t.primary, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    u.fullName ?? 'Unknown',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: t.text,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              u.email ?? '-',
              style: TextStyle(fontSize: 12, color: t.muted),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: roleColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  u.role ?? '-',
                  style: TextStyle(
                    fontSize: 11,
                    color: roleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              u.department ?? '-',
              style: TextStyle(fontSize: 13, color: t.text),
            ),
          ),
          SizedBox(
            width: 80,
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.edit_outlined, size: 16, color: t.muted),
                  onPressed: () => _showEditUserDialog(context, u),
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 16,
                    color: AppTheme.danger,
                  ),
                  onPressed: () => _confirmDelete(context, u),
                  tooltip: 'Delete',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    String selectedRole = 'student';
    String selectedDept = 'Engineering';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add New User'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Role',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: ['admin', 'faculty', 'student']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedRole = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedDept,
                  decoration: InputDecoration(
                    labelText: 'Department',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items:
                      [
                            'Engineering',
                            'Computer Science',
                            'Management',
                            'Arts',
                            'Administration',
                          ]
                          .map(
                            (d) => DropdownMenuItem(value: d, child: Text(d)),
                          )
                          .toList(),
                  onChanged: (v) => setDialogState(() => selectedDept = v!),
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
              onPressed: () async {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'User creation requires Supabase Admin API — coming soon',
                    ),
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

  void _showEditUserDialog(BuildContext context, Profile u) {
    final nameController = TextEditingController(text: u.fullName);
    String selectedRole = u.role ?? 'student';
    String selectedDept = u.department ?? 'Engineering';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit User'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Role',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: ['admin', 'faculty', 'student']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedRole = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedDept,
                  decoration: InputDecoration(
                    labelText: 'Department',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items:
                      [
                            'Engineering',
                            'Computer Science',
                            'Management',
                            'Arts',
                            'Administration',
                          ]
                          .map(
                            (d) => DropdownMenuItem(value: d, child: Text(d)),
                          )
                          .toList(),
                  onChanged: (v) => setDialogState(() => selectedDept = v!),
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
              onPressed: () async {
                await UserService.update(
                  uuid: u.id,
                  fullName: nameController.text,
                  role: selectedRole,
                  department: selectedDept,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  _fetchUsers();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User updated successfully!')),
                  );
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Profile u) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to remove ${u.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await UserService.delete(u.id);
              if (context.mounted) {
                Navigator.pop(context);
                _fetchUsers();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('User removed')));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
