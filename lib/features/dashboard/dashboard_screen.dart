import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/constants/app_theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/innovation_service.dart';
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
  // Filter state
  String _selectedDept = 'All Departments';
  String _selectedStatus = 'All Status';

  // Real data from Supabase
  bool _isLoading = true;
  Map<String, int> _counts = {};
  List<Map<String, dynamic>> _recentSubmissions = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      // Fetch status counts based on role
      String? dept;
      if (widget.role == 'faculty') {
        final profile = await AuthService.getMyProfile();
        dept = profile?.department;
      }

      final counts = await InnovationService.fetchStatusCounts(
        department: widget.role == 'faculty' ? dept : null,
      );

      // Fetch recent submissions
      final innovations = widget.role == 'admin'
          ? await InnovationService.fetchAll()
          : widget.role == 'faculty'
          ? await InnovationService.fetchByDept(dept ?? '')
          : await InnovationService.fetchMine(AuthService.currentUserId ?? '');

      // Take only last 4 for dashboard
      final recent = innovations
          .take(4)
          .map(
            (i) => {
              'title': i.title,
              'id': '#INN-${i.innovationId}',
              'applicant': i.submittedBy ?? 'Unknown',
              'department': i.department ?? '-',
              'date': i.createdAt?.toString().substring(0, 10) ?? '-',
              'status': i.status[0].toUpperCase() + i.status.substring(1),
            },
          )
          .toList();

      if (mounted) {
        setState(() {
          _counts = counts;
          _recentSubmissions = recent;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Filtered submissions based on dropdowns
  List<Map<String, dynamic>> get _filteredSubmissions {
    return _recentSubmissions.where((s) {
      final deptMatch =
          _selectedDept == 'All Departments' ||
          s['department'] == _selectedDept;
      final statusMatch =
          _selectedStatus == 'All Status' ||
          s['status'].toLowerCase() == _selectedStatus.toLowerCase();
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
    final total =
        (_counts['approved'] ?? 0) +
        (_counts['pending'] ?? 0) +
        (_counts['rejected'] ?? 0) +
        (_counts['draft'] ?? 0);

    final List<Map<String, dynamic>> kpis;

    if (widget.role == 'admin') {
      kpis = [
        {
          'title': 'Total Innovations',
          'value': '$total',
          'trend': '+12%',
          'isPositive': true,
          'icon': Icons.article_outlined,
          'color': AppTheme.primary,
        },
        {
          'title': 'Approved',
          'value': '${_counts['approved'] ?? 0}',
          'trend': '+5%',
          'isPositive': true,
          'icon': Icons.check_circle_outline,
          'color': AppTheme.accent,
        },
        {
          'title': 'Pending Review',
          'value': '${_counts['pending'] ?? 0}',
          'trend': '',
          'isPositive': true,
          'icon': Icons.hourglass_empty_outlined,
          'color': AppTheme.warning,
        },
        {
          'title': 'Rejected',
          'value': '${_counts['rejected'] ?? 0}',
          'trend': '',
          'isPositive': false,
          'icon': Icons.cancel_outlined,
          'color': AppTheme.danger,
        },
      ];
    } else if (widget.role == 'faculty') {
      kpis = [
        {
          'title': 'Dept Innovations',
          'value': '$total',
          'trend': '+8%',
          'isPositive': true,
          'icon': Icons.people_outline,
          'color': AppTheme.primary,
        },
        {
          'title': 'Approved',
          'value': '${_counts['approved'] ?? 0}',
          'trend': '+5%',
          'isPositive': true,
          'icon': Icons.check_circle_outline,
          'color': AppTheme.accent,
        },
        {
          'title': 'Pending Review',
          'value': '${_counts['pending'] ?? 0}',
          'trend': '',
          'isPositive': true,
          'icon': Icons.hourglass_empty_outlined,
          'color': AppTheme.warning,
        },
        {
          'title': 'My Innovation Score',
          'value': '850',
          'trend': '+5%',
          'isPositive': true,
          'icon': Icons.star_outline,
          'color': AppTheme.secondary,
        },
      ];
    } else {
      kpis = [
        {
          'title': 'My Submissions',
          'value': '$total',
          'trend': '+10%',
          'isPositive': true,
          'icon': Icons.upload_file_outlined,
          'color': AppTheme.primary,
        },
        {
          'title': 'Approved',
          'value': '${_counts['approved'] ?? 0}',
          'trend': '+5%',
          'isPositive': true,
          'icon': Icons.check_circle_outline,
          'color': AppTheme.accent,
        },
        {
          'title': 'Pending Review',
          'value': '${_counts['pending'] ?? 0}',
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

    if (_isLoading) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.4,
        ),
        itemCount: 4,
        itemBuilder: (_, __) => _loadingCard(context),
      );
    }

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

  Widget _loadingCard(BuildContext context) {
    final t = TC.of(context);
    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Center(
        child: CircularProgressIndicator(
          color: AppTheme.primary,
          strokeWidth: 2,
        ),
      ),
    );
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
                        'fl_chart integration coming soon',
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
                    'Latest innovation entries',
                    style: TextStyle(color: t.muted, fontSize: 12),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildDropdown(
                    context,
                    [
                      'All Departments',
                      'Engineering',
                      'Computer Science',
                      'Management',
                      'Arts',
                    ],
                    _selectedDept,
                    (v) => setState(() => _selectedDept = v!),
                  ),
                  const SizedBox(width: 8),
                  _buildDropdown(
                    context,
                    ['All Status', 'Approved', 'Pending', 'Rejected'],
                    _selectedStatus,
                    (v) => setState(() => _selectedStatus = v!),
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
                    'TITLE',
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
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No submissions found',
                  style: TextStyle(color: t.muted),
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
        borderRadius: BorderRadius.circular(6),
        color: t.bg,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: t.card,
          style: TextStyle(fontSize: 12, color: t.text),
          items: items
              .map(
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(i, style: TextStyle(fontSize: 12, color: t.text)),
                ),
              )
              .toList(),
          onChanged: onChanged,
          icon: Icon(Icons.keyboard_arrow_down, size: 14, color: t.muted),
        ),
      ),
    );
  }

  Widget _buildSubmissionRow(BuildContext context, Map<String, dynamic> s) {
    final t = TC.of(context);
    final status = s['status'] as String;
    final statusColor = status.toLowerCase() == 'approved'
        ? AppTheme.accent
        : status.toLowerCase() == 'pending'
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
                  s['title'] as String,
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
              s['applicant'] as String,
              style: TextStyle(fontSize: 13, color: t.text),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: t.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  s['department'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    color: t.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              s['date'] as String,
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerLeft,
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
          ),
        ],
      ),
    );
  }
}
