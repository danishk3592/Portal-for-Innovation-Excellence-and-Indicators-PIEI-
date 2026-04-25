import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class InnovationsScreen extends StatefulWidget {
  final String role;
  const InnovationsScreen({super.key, required this.role});

  @override
  State<InnovationsScreen> createState() => _InnovationsScreenState();
}

class _InnovationsScreenState extends State<InnovationsScreen> {
  String selectedStatus = 'All Status';
  String selectedType = 'All Types';
  String selectedDept = 'All Departments';
  TextEditingController searchController = TextEditingController();
  int currentPage = 1;
  int itemsPerPage = 3;

  // Dummy "current faculty department" — will come from auth/DB later
  final String facultyDept = 'Engineering';
  // Dummy "current student name" — will come from auth/DB later
  final String studentName = 'Alex P.';

  final List<Map<String, String>> allSubmissions = [
    {
      'title': 'AI-Driven Crop Analysis',
      'id': '#INV-2023-001',
      'type': 'Research',
      'submittedBy': 'Dr. J. Smith',
      'department': 'Agriculture',
      'date': 'Oct 24, 2023',
      'funding': '\$125,000',
      'status': 'Approved',
      'submitterRole': 'faculty',
    },
    {
      'title': 'Smart Campus Energy Grid',
      'id': '#INV-2023-045',
      'type': 'Product',
      'submittedBy': 'Sarah Chen',
      'department': 'Engineering',
      'date': 'Oct 22, 2023',
      'funding': '\$50,000',
      'status': 'Pending',
      'submitterRole': 'student',
    },
    {
      'title': 'Biodegradable Plastic',
      'id': '#INV-2023-089',
      'type': 'Research',
      'submittedBy': 'M. Johnson',
      'department': 'Engineering',
      'date': 'Oct 20, 2023',
      'funding': '\$75,000',
      'status': 'Rejected',
      'submitterRole': 'student',
    },
    {
      'title': 'Community Outreach App',
      'id': '#INV-2023-102',
      'type': 'Service',
      'submittedBy': 'Alex P.',
      'department': 'Sociology',
      'date': 'Oct 18, 2023',
      'funding': '\$15,000',
      'status': 'Pending',
      'submitterRole': 'student',
    },
    {
      'title': 'Robotics Arm Prototype',
      'id': '#INV-2023-110',
      'type': 'Product',
      'submittedBy': 'Prof. R. Kumar',
      'department': 'Engineering',
      'date': 'Oct 15, 2023',
      'funding': '\$90,000',
      'status': 'Approved',
      'submitterRole': 'faculty',
    },
    {
      'title': 'NLP Research Paper',
      'id': '#INV-2023-118',
      'type': 'Research',
      'submittedBy': 'Alex P.',
      'department': 'Sociology',
      'date': 'Oct 10, 2023',
      'funding': '\$5,000',
      'status': 'Approved',
      'submitterRole': 'student',
    },
  ];

  List<Map<String, String>> get roleFilteredSubmissions {
    if (widget.role == 'admin') {
      return allSubmissions;
    } else if (widget.role == 'faculty') {
      return allSubmissions
          .where(
            (s) =>
                s['department'] == facultyDept ||
                s['submittedBy'] == 'Dr. J. Smith',
          )
          .toList();
    } else {
      return allSubmissions
          .where((s) => s['submittedBy'] == studentName)
          .toList();
    }
  }

  List<Map<String, String>> get filteredList {
    return roleFilteredSubmissions.where((s) {
      if (searchController.text.isNotEmpty &&
          !s['title']!.toLowerCase().contains(
            searchController.text.toLowerCase(),
          )) {
        return false;
      }
      if (selectedStatus != 'All Status' && s['status'] != selectedStatus) {
        return false;
      }
      if (selectedType != 'All Types' && s['type'] != selectedType) {
        return false;
      }
      if (selectedDept != 'All Departments' &&
          s['department'] != selectedDept) {
        return false;
      }
      return true;
    }).toList();
  }

  Map<String, String> get summaryNumbers {
    final base = roleFilteredSubmissions;
    final total = base.length;
    final approved = base.where((s) => s['status'] == 'Approved').length;
    final pending = base.where((s) => s['status'] == 'Pending').length;
    final rejected = base.where((s) => s['status'] == 'Rejected').length;
    return {
      'total': total.toString(),
      'approved': approved.toString(),
      'pending': pending.toString(),
      'rejected': rejected.toString(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    final start = (currentPage - 1) * itemsPerPage;
    final end = start + itemsPerPage;
    final paginatedList = filteredList.sublist(
      start,
      end > filteredList.length ? filteredList.length : end,
    );

    final title = widget.role == 'admin'
        ? 'Manage Innovations'
        : widget.role == 'faculty'
        ? 'Department Innovations'
        : 'My Innovations';

    return AppLayout(
      title: title,
      role: widget.role,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(context),
          const SizedBox(height: 20),
          _buildFiltersRow(context),
          const SizedBox(height: 16),
          _buildTable(context, paginatedList),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    final t = TC.of(context);
    final nums = summaryNumbers;

    final totalLabel = widget.role == 'admin'
        ? 'Total Submissions'
        : widget.role == 'faculty'
        ? 'Dept Submissions'
        : 'My Submissions';

    final cards = [
      {
        'label': totalLabel,
        'value': nums['total']!,
        'sub': 'All time',
        'color': AppTheme.primary,
        'icon': Icons.description_outlined,
      },
      {
        'label': 'Approved',
        'value': nums['approved']!,
        'sub': 'Accepted',
        'color': AppTheme.accent,
        'icon': Icons.check_circle_outline,
      },
      {
        'label': 'Pending Review',
        'value': nums['pending']!,
        'sub': 'Awaiting review',
        'color': AppTheme.warning,
        'icon': Icons.hourglass_empty_outlined,
      },
      {
        'label': 'Rejected',
        'value': nums['rejected']!,
        'sub': 'Not accepted',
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
            controller: searchController,
            onChanged: (_) => setState(() => currentPage = 1),
            decoration: InputDecoration(
              hintText: 'Search innovations...',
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
        if (widget.role == 'admin') ...[
          _buildDropdown(
            context,
            [
              'All Departments',
              'Engineering',
              'Agriculture',
              'Chemistry',
              'Sociology',
              'Science',
              'Arts',
              'Business',
            ],
            selectedDept,
            (v) => setState(() {
              selectedDept = v!;
              currentPage = 1;
            }),
          ),
          const SizedBox(width: 8),
        ],
        _buildDropdown(
          context,
          ['All Types', 'Research', 'Product', 'Service'],
          selectedType,
          (v) => setState(() {
            selectedType = v!;
            currentPage = 1;
          }),
        ),
        const SizedBox(width: 8),
        _buildDropdown(
          context,
          ['All Status', 'Approved', 'Pending', 'Rejected'],
          selectedStatus,
          (v) => setState(() {
            selectedStatus = v!;
            currentPage = 1;
          }),
        ),
        const SizedBox(width: 12),
        if (widget.role == 'admin') ...[
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.download, size: 14),
            label: const Text('Export', style: TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 8),
        ],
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
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: items
              .map(
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(i, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: onChanged,
          icon: const Icon(Icons.keyboard_arrow_down, size: 16),
        ),
      ),
    );
  }

  Widget _buildTable(
    BuildContext context,
    List<Map<String, String>> paginatedList,
  ) {
    final t = TC.of(context);
    final totalPages = (filteredList.length / itemsPerPage).ceil();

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
          // HEADER
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.div)),
            ),
            child: Row(
              children: [
                const Expanded(flex: 3, child: _TableHeader('TITLE')),
                const Expanded(flex: 1, child: _TableHeader('TYPE')),
                const Expanded(flex: 2, child: _TableHeader('SUBMITTED BY')),
                const Expanded(flex: 1, child: _TableHeader('DEPT')),
                const Expanded(flex: 1, child: _TableHeader('DATE')),
                if (widget.role != 'student')
                  const Expanded(flex: 1, child: _TableHeader('FUNDING')),
                const SizedBox(width: 110, child: _TableHeader('STATUS')),
                const SizedBox(width: 90, child: _TableHeader('ACTIONS')),
              ],
            ),
          ),

          // ROWS
          if (paginatedList.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'No innovations found',
                  style: TextStyle(color: t.muted, fontSize: 13),
                ),
              ),
            )
          else
            ...paginatedList.map((s) => _buildTableRow(context, s)),

          // FOOTER
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  filteredList.isEmpty
                      ? 'No entries'
                      : 'Showing ${(currentPage - 1) * itemsPerPage + 1}'
                            '-${(currentPage * itemsPerPage > filteredList.length ? filteredList.length : currentPage * itemsPerPage)}'
                            ' of ${filteredList.length} entries',
                  style: TextStyle(fontSize: 12, color: t.muted),
                ),
                const Spacer(),
                _PageButton(
                  label: 'Previous',
                  enabled: currentPage > 1,
                  onTap: () => setState(() => currentPage--),
                ),
                ...List.generate(totalPages, (i) {
                  final page = i + 1;
                  final isActive = page == currentPage;
                  return GestureDetector(
                    onTap: () => setState(() => currentPage = page),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isActive ? AppTheme.primary : Colors.transparent,
                        border: Border.all(
                          color: isActive ? AppTheme.primary : t.div,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$page',
                        style: TextStyle(
                          fontSize: 12,
                          color: isActive ? Colors.white : null,
                          fontWeight: isActive ? FontWeight.w600 : null,
                        ),
                      ),
                    ),
                  );
                }),
                _PageButton(
                  label: 'Next',
                  enabled: currentPage < totalPages,
                  onTap: () => setState(() => currentPage++),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, Map<String, String> s) {
    final t = TC.of(context);

    final status = s['status']!;
    final statusColor = status == 'Approved'
        ? AppTheme.accent
        : status == 'Pending'
        ? AppTheme.warning
        : AppTheme.danger;

    final typeColor = s['type'] == 'Research'
        ? AppTheme.secondary
        : s['type'] == 'Product'
        ? AppTheme.accent
        : AppTheme.warning;

    final canApproveReject =
        widget.role == 'admin' ||
        (widget.role == 'faculty' && s['submitterRole'] == 'student');

    return InkWell(
      onTap: () => context.go(
        '/innovations/detail',
        extra: {'submission': s, 'role': widget.role},
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
        ),
        child: Row(
          children: [
            // TITLE
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s['title']!,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: t.text,
                    ),
                  ),
                  Text(
                    'ID: ${s['id']}',
                    style: TextStyle(fontSize: 11, color: t.muted),
                  ),
                ],
              ),
            ),

            // TYPE
            Expanded(
              flex: 1,
              child: _Chip(label: s['type']!, color: typeColor),
            ),

            // SUBMITTED BY
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  s['submittedBy']!,
                  style: TextStyle(fontSize: 13, color: t.text),
                ),
              ),
            ),

            // DEPARTMENT
            Expanded(
              flex: 1,
              child: _Chip(label: s['department']!, color: AppTheme.primary),
            ),

            // DATE
            Expanded(
              flex: 1,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  s['date']!,
                  style: TextStyle(fontSize: 12, color: t.muted),
                ),
              ),
            ),

            // FUNDING — admin and faculty only
            if (widget.role != 'student')
              Expanded(
                flex: 1,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    s['funding']!,
                    style: TextStyle(fontSize: 12, color: t.text),
                  ),
                ),
              ),

            // STATUS
            SizedBox(
              width: 110,
              child: _StatusBadge(status: status, color: statusColor),
            ),

            // ACTIONS
            SizedBox(
              width: 90,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    onPressed: () => context.go(
                      '/innovations/detail',
                      extra: {'submission': s, 'role': widget.role},
                    ),
                    tooltip: 'View',
                  ),
                  if (widget.role == 'admin')
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      onPressed: () {},
                      tooltip: 'Edit',
                    ),
                  if (canApproveReject && widget.role != 'admin')
                    IconButton(
                      icon: Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: AppTheme.accent,
                      ),
                      onPressed: () => _showQuickAction(context, s),
                      tooltip: 'Review',
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickAction(BuildContext context, Map<String, String> s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Review: ${s['title']}'),
        content: const Text('Choose an action for this submission:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Submission rejected')),
              );
            },
            style: OutlinedButton.styleFrom(foregroundColor: AppTheme.danger),
            child: const Text('Reject'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Submission approved')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accent),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }
}

// ── Supporting widgets ──────────────────────────────────────────────────────

class _TableHeader extends StatelessWidget {
  final String label;
  const _TableHeader(this.label);

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: t.muted,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        constraints: const BoxConstraints(minWidth: 70),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final Color color;
  const _StatusBadge({required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        constraints: const BoxConstraints(minWidth: 90),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              status,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  const _PageButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: enabled ? t.div : t.div.withOpacity(0.4)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, color: enabled ? null : t.muted),
        ),
      ),
    );
  }
}
