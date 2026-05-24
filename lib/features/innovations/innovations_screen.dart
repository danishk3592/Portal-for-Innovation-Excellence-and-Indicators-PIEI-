import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/innovation_service.dart';
import '../../widgets/common/app_layout.dart';

class InnovationsScreen extends StatefulWidget {
  final String role;
  const InnovationsScreen({super.key, required this.role});

  @override
  State<InnovationsScreen> createState() => _InnovationsScreenState();
}

class _InnovationsScreenState extends State<InnovationsScreen> {
  String _selectedStatus = 'All Status';
  String _selectedType = 'All Types';
  String _selectedDept = 'All Departments';
  String _searchQuery = '';

  List<Innovation> _innovations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      List<Innovation> data;
      if (widget.role == 'admin') {
        data = await InnovationService.fetchAll();
      } else if (widget.role == 'faculty') {
        final profile = await AuthService.getMyProfile();
        data = await InnovationService.fetchByDept(profile?.department ?? '');
      } else {
        final uid = AuthService.currentUserId;
        data = uid != null ? await InnovationService.fetchMine(uid) : [];
      }
      if (mounted) {
        setState(() {
          _innovations = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  // Apply local filters + search on top of fetched data
  List<Innovation> get _filtered {
    return _innovations.where((s) {
      final statusMatch =
          _selectedStatus == 'All Status' ||
          s.status.toLowerCase() == _selectedStatus.toLowerCase();
      final typeMatch = _selectedType == 'All Types' || s.type == _selectedType;
      final deptMatch =
          _selectedDept == 'All Departments' || s.department == _selectedDept;
      final searchMatch =
          _searchQuery.isEmpty ||
          s.title.toLowerCase().contains(_searchQuery.toLowerCase());
      return statusMatch && typeMatch && deptMatch && searchMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Manage Innovations',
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
    final total = _innovations.length;
    final approved = _innovations
        .where((i) => i.status.toLowerCase() == 'approved')
        .length;
    final pending = _innovations
        .where((i) => i.status.toLowerCase() == 'pending')
        .length;
    final rejected = _innovations
        .where((i) => i.status.toLowerCase() == 'rejected')
        .length;

    final cards = [
      {
        'label': 'Total Submissions',
        'value': '$total',
        'sub': 'All time',
        'color': AppTheme.primary,
        'icon': Icons.description_outlined,
      },
      {
        'label': 'Approved',
        'value': '$approved',
        'sub': 'Successfully reviewed',
        'color': AppTheme.accent,
        'icon': Icons.check_circle_outline,
      },
      {
        'label': 'Pending Review',
        'value': '$pending',
        'sub': 'Awaiting decision',
        'color': AppTheme.warning,
        'icon': Icons.hourglass_empty_outlined,
      },
      {
        'label': 'Rejected',
        'value': '$rejected',
        'sub': 'Not approved',
        'color': AppTheme.danger,
        'icon': Icons.cancel_outlined,
      },
    ];

    return Row(
      children: cards.map((c) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: c != cards.last ? 16 : 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.card,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (c['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    c['icon'] as IconData,
                    color: c['color'] as Color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c['value'] as String,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: t.text,
                        ),
                      ),
                      Text(
                        c['label'] as String,
                        style: TextStyle(fontSize: 11, color: t.muted),
                      ),
                      Text(
                        c['sub'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          color: c['color'] as Color,
                        ),
                      ),
                    ],
                  ),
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
            style: TextStyle(color: t.text),
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search innovations...',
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
          [
            'All Departments',
            'Engineering',
            'Computer Science',
            'Management',
            'Arts',
            'Administration',
            'Information Tech',
          ],
          _selectedDept,
          (v) => setState(() => _selectedDept = v!),
        ),
        const SizedBox(width: 8),
        _buildDropdown(
          context,
          [
            'All Types',
            'Research',
            'Patent',
            'Grant',
            'Startup',
            'Product',
            'Service',
          ],
          _selectedType,
          (v) => setState(() => _selectedType = v!),
        ),
        const SizedBox(width: 8),
        _buildDropdown(
          context,
          ['All Status', 'Approved', 'Pending', 'Rejected', 'Draft'],
          _selectedStatus,
          (v) => setState(() => _selectedStatus = v!),
        ),
        const SizedBox(width: 12),
        IconButton(
          icon: Icon(Icons.refresh, color: t.primary),
          tooltip: 'Refresh',
          onPressed: _fetchData,
        ),
        const SizedBox(width: 4),
        if (widget.role != 'admin')
          ElevatedButton.icon(
            onPressed: () => context.go('/innovations/add', extra: widget.role),
            icon: const Icon(Icons.add, size: 14),
            label: const Text('Add Innovation', style: TextStyle(fontSize: 12)),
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
      return Container(
        height: 300,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.primary),
            const SizedBox(height: 16),
            Text(
              'Loading innovations...',
              style: TextStyle(color: TC.of(context).muted),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Container(
        height: 300,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.danger, size: 48),
            const SizedBox(height: 12),
            Text(
              'Failed to load data',
              style: TextStyle(
                color: TC.of(context).text,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _error!,
              style: const TextStyle(color: AppTheme.danger, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchData,
              icon: const Icon(Icons.refresh, size: 14),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    return _buildTable(context);
  }

  Widget _buildTable(BuildContext context) {
    final t = TC.of(context);
    final filtered = _filtered;

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.div)),
            ),
            child: Row(
              children: [
                // Header
                Expanded(flex: 4, child: _headerText('TITLE', t)),
                Expanded(
                  flex: 2,
                  child: _headerText(
                    'TYPE',
                    t,
                    alignment: Alignment.centerLeft,
                  ),
                ),
                Expanded(flex: 2, child: _headerText('SUBMITTED BY', t)),
                Expanded(
                  flex: 2,
                  child: _headerText('DEPT', t, alignment: Alignment.center),
                ),
                Expanded(
                  flex: 2,
                  child: _headerText('DATE', t, alignment: Alignment.center),
                ),
                if (widget.role == 'admin')
                  Expanded(
                    flex: 2,
                    child: _headerText(
                      'FUNDING',
                      t,
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                Expanded(
                  flex: 2,
                  child: _headerText('STATUS', t, alignment: Alignment.center),
                ),
                SizedBox(
                  width: 90,
                  child: _headerText(
                    'ACTIONS',
                    t,
                    alignment: Alignment.centerRight,
                  ),
                ),
              ],
            ),
          ),

          // Empty state
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.lightbulb_outline, size: 48, color: t.muted),
                  const SizedBox(height: 12),
                  Text(
                    'No innovations found',
                    style: TextStyle(
                      color: t.text,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Try adjusting your filters or add a new innovation',
                    style: TextStyle(color: t.muted, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            ...filtered.map((s) => _buildTableRow(context, s)),

          // Footer
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  'Showing ${filtered.length} of ${_innovations.length} entries',
                  style: TextStyle(fontSize: 12, color: t.muted),
                ),
                const Spacer(),
                if (_selectedStatus != 'All Status' ||
                    _selectedType != 'All Types' ||
                    _selectedDept != 'All Departments' ||
                    _searchQuery.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _selectedStatus = 'All Status';
                      _selectedType = 'All Types';
                      _selectedDept = 'All Departments';
                      _searchQuery = '';
                    }),
                    icon: const Icon(Icons.clear, size: 12),
                    label: const Text(
                      'Clear Filters',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerText(
    String label,
    TC t, {
    Alignment alignment = Alignment.centerLeft,
  }) {
    return Align(
      alignment: alignment,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: t.muted,
        ),
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, Innovation s) {
    final t = TC.of(context);
    final status = s.status;
    final statusColor = status.toLowerCase() == 'approved'
        ? AppTheme.accent
        : status.toLowerCase() == 'pending'
        ? AppTheme.warning
        : status.toLowerCase() == 'rejected'
        ? AppTheme.danger
        : t.muted;

    final typeColor = s.type == 'Research'
        ? AppTheme.secondary
        : s.type == 'Patent'
        ? AppTheme.accent
        : AppTheme.warning;

    return InkWell(
      onTap: () => context.go(
        '/innovations/detail',
        extra: {
          'submission': {
            'title': s.title,
            'description': s.description ?? '',
            'id': '#INV-${s.innovationId}',
            'type': s.type ?? 'Research',
            'department': s.department ?? '',
            'date': s.createdAt?.toString().substring(0, 10) ?? '',
            'funding': '\$${s.fundingAmount.toStringAsFixed(0)}',
            'status': status[0].toUpperCase() + status.substring(1),
            'submittedBy': s.submittedBy ?? '',
            'submitterRole': s.submitterRole ?? '',
          },
          'role': widget.role,
          'innovationId': s.innovationId,
        },
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: t.text,
                    ),
                  ),
                  Text(
                    'ID: #INV-${s.innovationId}',
                    style: TextStyle(fontSize: 11, color: t.muted),
                  ),
                ],
              ),
            ),
            // TYPE — wrap chip in Align to prevent stretching
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    s.type ?? 'Research',
                    style: TextStyle(
                      fontSize: 11,
                      color: typeColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            // SUBMITTED BY
            Expanded(
              flex: 2,
              child: Text(
                s.submitterName ?? s.submittedBy?.substring(0, 8) ?? 'Unknown',
                style: TextStyle(fontSize: 13, color: t.text),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            // DEPT — wrap chip in Align
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: t.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    s.department ?? '-',
                    style: TextStyle(
                      fontSize: 11,
                      color: t.primary,
                      fontWeight: FontWeight.w500,
                    ),
                    softWrap: true,
                    maxLines: 2,
                  ),
                ),
              ),
            ),
            // DATE
            Expanded(
              flex: 2,
              child: Text(
                s.createdAt?.toString().substring(0, 10) ?? '-',
                style: TextStyle(fontSize: 12, color: t.muted),
              ),
            ),
            // FUNDING (admin only)
            if (widget.role == 'admin')
              Expanded(
                flex: 2,
                child: Text(
                  '\$${s.fundingAmount.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 12, color: t.text),
                ),
              ),
            // STATUS — Align to left
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        status[0].toUpperCase() + status.substring(1),
                        style: TextStyle(
                          fontSize: 11,
                          color: statusColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // ACTIONS — more breathing room
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 95),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _actionIcon(
                    icon: Icons.visibility_outlined,
                    tooltip: 'View',
                    color: t.muted,
                    onTap: () => context.go(
                      '/innovations/detail',
                      extra: {
                        'submission': {
                          'title': s.title,
                          'description': s.description ?? '',
                          'id': '#INV-${s.innovationId}',
                          'type': s.type ?? 'Research',
                          'department': s.department ?? '',
                          'date':
                              s.createdAt?.toString().substring(0, 10) ?? '',
                          'funding': '\$${s.fundingAmount.toStringAsFixed(0)}',
                          'status':
                              status[0].toUpperCase() + status.substring(1),
                          'submittedBy': s.submittedBy ?? '',
                          'submitterRole': s.submitterRole ?? '',
                        },
                        'role': widget.role,
                        'innovationId': s.innovationId,
                      },
                    ),
                  ),

                  if (widget.role == 'admin' || widget.role == 'faculty')
                    _actionIcon(
                      icon: Icons.edit_outlined,
                      tooltip: 'Edit',
                      onTap: () => context.go(
                        '/innovations/add',
                        extra: {'role': widget.role, 'innovation': s},
                      ),
                    ),

                  if (widget.role == 'admin')
                    _actionIcon(
                      icon: Icons.delete_outline,
                      tooltip: 'Delete',
                      color: AppTheme.danger,
                      onTap: () => _confirmDelete(context, s),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Innovation s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Innovation'),
        content: Text(
          'Are you sure you want to delete "${s.title}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await InnovationService.delete(s.innovationId!);
              _fetchData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

Widget _actionIcon({
  required IconData icon,
  required VoidCallback onTap,
  String? tooltip,
  Color? color,
}) {
  return Tooltip(
    message: tooltip ?? '',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Icon(icon, size: 16, color: color),
      ),
    ),
  );
}
