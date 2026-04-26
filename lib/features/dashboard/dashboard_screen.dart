import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';
import '../../widgets/common/kpi_card.dart';

class DashboardScreen extends StatelessWidget {
  final String role;
  const DashboardScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Dashboard',
      role: role,
      child: _DashboardContent(role: role),
    );
  }
}

class _DashboardContent extends StatefulWidget {
  final String role;
  const _DashboardContent({required this.role});

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  String _selectedDept = 'All Departments';
  String _selectedStatus = 'All Status';

  // Full dummy submissions list
  final List<Map<String, String>> _allSubmissions = [
    {
      'title': 'AI-Driven Crop Monitoring System',
      'id': '#INN-2024-001',
      'applicant': 'Sarah Johnson',
      'department': 'Engineering',
      'date': 'Oct 24, 2023',
      'status': 'Approved',
    },
    {
      'title': 'Sustainable Polymer Research',
      'id': '#INN-2024-002',
      'applicant': 'David Chen',
      'department': 'Science',
      'date': 'Oct 23, 2023',
      'status': 'Pending',
    },
    {
      'title': 'Urban Mobility Solutions',
      'id': '#INN-2024-003',
      'applicant': 'Marcus Johnson',
      'department': 'Business',
      'date': 'Oct 21, 2023',
      'status': 'Rejected',
    },
    {
      'title': 'Abstract Art Cognition Study',
      'id': '#INN-2024-004',
      'applicant': 'Emily Stone',
      'department': 'Arts',
      'date': 'Oct 20, 2023',
      'status': 'Approved',
    },
    {
      'title': 'Neural Network Optimization',
      'id': '#INN-2024-005',
      'applicant': 'Alex Kim',
      'department': 'Engineering',
      'date': 'Oct 18, 2023',
      'status': 'Pending',
    },
    {
      'title': 'Quantum Computing Research',
      'id': '#INN-2024-006',
      'applicant': 'Dr. Priya Sharma',
      'department': 'Science',
      'date': 'Oct 16, 2023',
      'status': 'Approved',
    },
    {
      'title': 'Smart Supply Chain App',
      'id': '#INN-2024-007',
      'applicant': 'James Park',
      'department': 'Business',
      'date': 'Oct 14, 2023',
      'status': 'Rejected',
    },
    {
      'title': 'Digital Art Exhibition Platform',
      'id': '#INN-2024-008',
      'applicant': 'Zara Ahmed',
      'department': 'Arts',
      'date': 'Oct 12, 2023',
      'status': 'Pending',
    },
  ];

  // Filtered list based on selected dept and status
  List<Map<String, String>> get _filteredSubmissions {
    return _allSubmissions.where((s) {
      final deptMatch =
          _selectedDept == 'All Departments' ||
          s['department'] == _selectedDept;
      final statusMatch =
          _selectedStatus == 'All Status' || s['status'] == _selectedStatus;
      return deptMatch && statusMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildKpiRow(context),
        const SizedBox(height: 24),
        _buildChartsRow(context),
        const SizedBox(height: 24),
        _buildRecentSubmissions(context),
      ],
    );
  }

  Widget _buildKpiRow(BuildContext context) {
    final kpis = _getKpis(widget.role);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.4,
      ),
      itemCount: kpis.length,
      itemBuilder: (context, index) {
        final kpi = kpis[index];
        return KpiCard(
          title: kpi['title'] as String,
          value: kpi['value'] as String,
          trend: kpi['trend'] as String,
          isPositive: kpi['isPositive'] as bool,
          icon: kpi['icon'] as IconData,
          iconColor: kpi['color'] as Color?,
        );
      },
    );
  }

  List<Map<String, dynamic>> _getKpis(String role) {
    if (role == 'admin') {
      return [
        {
          'title': 'Total Research Papers',
          'value': '1,245',
          'trend': '+12%',
          'isPositive': true,
          'icon': Icons.article_outlined,
          'color': AppTheme.primary,
        },
        {
          'title': 'Total Patents Filed',
          'value': '89',
          'trend': '+5%',
          'isPositive': true,
          'icon': Icons.military_tech_outlined,
          'color': AppTheme.secondary,
        },
        {
          'title': 'Total Grants Received',
          'value': '\$12.5M',
          'trend': '+8%',
          'isPositive': true,
          'icon': Icons.attach_money,
          'color': AppTheme.warning,
        },
        {
          'title': 'Innovation Score',
          'value': '850',
          'trend': '+15%',
          'isPositive': true,
          'icon': Icons.star_outline,
          'color': AppTheme.accent,
        },
      ];
    } else if (role == 'faculty') {
      return [
        {
          'title': 'My Published Papers',
          'value': '12',
          'trend': '+20%',
          'isPositive': true,
          'icon': Icons.article_outlined,
          'color': AppTheme.primary,
        },
        {
          'title': 'My Patents Filed',
          'value': '3',
          'trend': '+100%',
          'isPositive': true,
          'icon': Icons.military_tech_outlined,
          'color': AppTheme.secondary,
        },
        {
          'title': 'My Grants Received',
          'value': '\$150K',
          'trend': '+15%',
          'isPositive': true,
          'icon': Icons.attach_money,
          'color': AppTheme.warning,
        },
        {
          'title': 'My Innovation Score',
          'value': '850',
          'trend': '+5%',
          'isPositive': true,
          'icon': Icons.star_outline,
          'color': AppTheme.accent,
        },
      ];
    } else {
      return [
        {
          'title': 'My Submissions',
          'value': '12',
          'trend': '+10%',
          'isPositive': true,
          'icon': Icons.upload_file_outlined,
          'color': AppTheme.primary,
        },
        {
          'title': 'Approved Submissions',
          'value': '8',
          'trend': '+5%',
          'isPositive': true,
          'icon': Icons.check_circle_outline,
          'color': AppTheme.accent,
        },
        {
          'title': 'Pending Review',
          'value': '2',
          'trend': '0%',
          'isPositive': true,
          'icon': Icons.hourglass_empty_outlined,
          'color': AppTheme.warning,
        },
        {
          'title': 'My Innovation Score',
          'value': '850',
          'trend': '+15%',
          'isPositive': true,
          'icon': Icons.star_outline,
          'color': AppTheme.secondary,
        },
      ];
    }
  }

  Widget _buildChartsRow(BuildContext context) {
    final t = TC.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Container(
            height: 280,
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Innovation Trends',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: t.text,
                          ),
                        ),
                        Text(
                          'Submissions over time (2019–2025)',
                          style: TextStyle(color: t.muted, fontSize: 12),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download, size: 14),
                      label: const Text(
                        'Export Report',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: t.bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'Chart coming soon\n(fl_chart integration)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: t.muted),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 1,
          child: Container(
            height: 280,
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
                Text(
                  'Department Comparison',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: t.text,
                  ),
                ),
                Text(
                  'Contribution by Faculty',
                  style: TextStyle(color: t.muted, fontSize: 12),
                ),
                const SizedBox(height: 16),
                ..._deptData().map((dept) => _buildDeptBar(context, dept)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _deptData() => [
    {'name': 'Engineering', 'percent': 0.45, 'color': AppTheme.primary},
    {'name': 'Science', 'percent': 0.32, 'color': AppTheme.secondary},
    {'name': 'Arts', 'percent': 0.15, 'color': AppTheme.warning},
    {'name': 'Business', 'percent': 0.08, 'color': AppTheme.accent},
  ];

  Widget _buildDeptBar(BuildContext context, Map<String, dynamic> dept) {
    final t = TC.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dept['name'] as String,
                style: TextStyle(fontSize: 12, color: t.muted),
              ),
              Text(
                '${((dept['percent'] as double) * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: dept['percent'] as double,
              backgroundColor: t.div,
              valueColor: AlwaysStoppedAnimation<Color>(dept['color'] as Color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSubmissions(BuildContext context) {
    final t = TC.of(context);
    final filtered = _filteredSubmissions;

    return Container(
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Submissions',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: t.text,
                    ),
                  ),
                  Text(
                    filtered.isEmpty
                        ? 'No results match your filters'
                        : 'Showing ${filtered.length} of ${_allSubmissions.length} entries',
                    style: TextStyle(color: t.muted, fontSize: 12),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildDropdown(
                    context,
                    value: _selectedDept,
                    items: [
                      'All Departments',
                      'Engineering',
                      'Science',
                      'Business',
                      'Arts',
                    ],
                    onChanged: (v) => setState(() => _selectedDept = v!),
                  ),
                  const SizedBox(width: 8),
                  _buildDropdown(
                    context,
                    value: _selectedStatus,
                    items: ['All Status', 'Approved', 'Pending', 'Rejected'],
                    onChanged: (v) => setState(() => _selectedStatus = v!),
                  ),
                  if (_selectedDept != 'All Departments' ||
                      _selectedStatus != 'All Status') ...[
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _selectedDept = 'All Departments';
                        _selectedStatus = 'All Status';
                      }),
                      icon: const Icon(Icons.clear, size: 12),
                      label: const Text(
                        'Clear',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'SUBMISSION TITLE',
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
                    'APPLICANT',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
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
                  flex: 1,
                  child: Text(
                    'DATE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'STATUS',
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
          Divider(color: t.div),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No submissions match your filters',
                  style: TextStyle(color: t.muted, fontSize: 13),
                ),
              ),
            )
          else
            ...filtered.map((s) => _buildSubmissionRow(context, s)),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    BuildContext context, {
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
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
          icon: Icon(Icons.keyboard_arrow_down, size: 16, color: t.muted),
          items: items
              .map(
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(i, style: TextStyle(fontSize: 13, color: t.text)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSubmissionRow(BuildContext context, Map<String, String> s) {
    final t = TC.of(context);
    final status = s['status']!;
    final statusColor = status == 'Approved'
        ? AppTheme.accent
        : status == 'Pending'
        ? AppTheme.warning
        : AppTheme.danger;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s['title']!,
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
          Expanded(
            flex: 2,
            child: Text(
              s['applicant']!,
              style: TextStyle(fontSize: 13, color: t.text),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: t.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                s['department']!,
                style: TextStyle(
                  fontSize: 11,
                  color: t.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              s['date']!,
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                    status,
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
        ],
      ),
    );
  }
}
