import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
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
  String _selectedDept = 'All Departments';
  String _selectedStatus = 'All Status';

  bool _isLoading = true;
  Map<String, int> _counts = {};
  List<Map<String, dynamic>> _deptData = [];
  String _overallTrend = '';
  String _approvedTrend = '';
  List<Map<String, dynamic>> _recentSubmissions = [];

  int _touchedStatusBar = -1;
  int _touchedDeptBar = -1;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      String? dept;
      if (widget.role == 'faculty') {
        final profile = await AuthService.getMyProfile();
        dept = profile?.department;
      }

      // ── Scope counts correctly per role ───────────────────────────────────
      // Admin   → all innovations
      // Faculty → their department only
      // Student → their own submissions only (submittedByUuid filter)
      final counts = await InnovationService.fetchStatusCounts(
        department: widget.role == 'faculty' ? dept : null,
        submittedByUuid: widget.role == 'student'
            ? AuthService.currentUserId
            : null,
      );

      // Role-scoped innovations for recent submissions list
      final innovations = widget.role == 'admin'
          ? await InnovationService.fetchAll()
          : widget.role == 'faculty'
          ? await InnovationService.fetchByDept(dept ?? 'Unknown')
          : await InnovationService.fetchMine(AuthService.currentUserId ?? '');

      // ── FIX: Dept breakdown always uses ALL innovations so faculty/student
      // see the full multi-dept chart, not just their own slice ─────────────
      final allInn = widget.role == 'admin'
          ? innovations
          : await InnovationService.fetchAll();

      final deptMap = <String, int>{};
      for (final inn in allInn) {
        final d = inn.department ?? 'Other';
        deptMap[d] = (deptMap[d] ?? 0) + 1;
      }
      final sorted = deptMap.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final total = sorted.fold<int>(0, (s, e) => s + e.value);
      final colors = [
        AppTheme.primary,
        AppTheme.secondary,
        AppTheme.warning,
        AppTheme.accent,
        AppTheme.danger,
      ];
      final deptList = sorted
          .take(5)
          .toList()
          .asMap()
          .entries
          .map(
            (e) => {
              'name': e.value.key,
              'count': e.value.value,
              "pct": total > 0 ? e.value.value / total : 0.0,
              'color': colors[e.key % colors.length],
            },
          )
          .toList();

      // ── Real trend: this calendar month vs previous calendar month ────────
      final now = DateTime.now();
      final thisMonthStart = DateTime(now.year, now.month, 1);
      final lastMonthStart = DateTime(now.year, now.month - 1, 1);
      final lastMonthEnd = DateTime(
        now.year,
        now.month,
        1,
      ).subtract(const Duration(seconds: 1));

      // Fetch all scoped innovations once and bucket them
      final allScoped = widget.role == 'admin'
          ? await InnovationService.fetchAll()
          : widget.role == 'faculty'
          ? await InnovationService.fetchByDept(dept ?? 'Unknown')
          : await InnovationService.fetchMine(AuthService.currentUserId ?? '');

      int thisMonthCount = 0;
      int lastMonthCount = 0;
      int thisMonthApproved = 0;
      int lastMonthApproved = 0;

      for (final inn in allScoped) {
        final d = inn.createdAt;
        if (d == null) continue;
        if (d.isAfter(thisMonthStart)) {
          thisMonthCount++;
          if (inn.status == 'approved') thisMonthApproved++;
        } else if (d.isAfter(lastMonthStart) && d.isBefore(lastMonthEnd)) {
          lastMonthCount++;
          if (inn.status == 'approved') lastMonthApproved++;
        }
      }

      String calcTrend(int cur, int prev) {
        if (cur == 0 && prev == 0) return '';
        if (prev == 0) return cur > 0 ? '+100%' : '';
        final pct = ((cur - prev) / prev * 100).round();
        return pct >= 0 ? '+$pct%' : '$pct%';
      }

      final overallTrend = calcTrend(thisMonthCount, lastMonthCount);
      final approvedTrend = calcTrend(thisMonthApproved, lastMonthApproved);

      final recent = innovations
          .take(4)
          .map(
            (i) => {
              'title': i.title,
              'id': '#INN-\${i.innovationId}',
              'applicant':
                  i.submitterName ??
                  i.submittedBy?.substring(0, 8) ??
                  'Unknown',
              'department': i.department ?? '-',
              'date': i.createdAt?.toString().substring(0, 10) ?? '-',
              'status': i.status.isNotEmpty
                  ? i.status[0].toUpperCase() + i.status.substring(1)
                  : 'Unknown',
            },
          )
          .toList();

      if (mounted) {
        setState(() {
          _counts = counts;
          _deptData = deptList;
          _recentSubmissions = recent;
          _overallTrend = overallTrend;
          _approvedTrend = approvedTrend;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Dashboard error: \$e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredSubmissions {
    return _recentSubmissions.where((s) {
      final deptOk =
          _selectedDept == 'All Departments' ||
          s['department'] == _selectedDept;
      final statusOk =
          _selectedStatus == 'All Status' ||
          (s['status'] as String).toLowerCase() ==
              _selectedStatus.toLowerCase();
      return deptOk && statusOk;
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

  // ── KPI Row ───────────────────────────────────────────────────────────────

  Widget _buildKpiRow(BuildContext context) {
    final total = _counts.values.fold(0, (a, b) => a + b);

    // Use real trend values calculated in _fetchData
    final bool overallUp = _overallTrend.startsWith('+');
    final bool approvedUp = _approvedTrend.startsWith('+');

    final List<Map<String, dynamic>> kpis;
    if (widget.role == 'admin') {
      kpis = [
        {
          'title': 'Total Innovations',
          'value': '$total',
          'trend': _overallTrend,
          'isPositive': overallUp,
          'icon': Icons.article_outlined,
          'color': AppTheme.primary,
        },
        {
          'title': 'Approved',
          'value': '${_counts['approved'] ?? 0}',
          'trend': _approvedTrend,
          'isPositive': approvedUp,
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
          'trend': _overallTrend,
          'isPositive': overallUp,
          'icon': Icons.people_outline,
          'color': AppTheme.primary,
        },
        {
          'title': 'Approved',
          'value': '${_counts['approved'] ?? 0}',
          'trend': _approvedTrend,
          'isPositive': approvedUp,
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
    } else {
      kpis = [
        {
          'title': 'My Submissions',
          'value': '$total',
          'trend': _overallTrend,
          'isPositive': overallUp,
          'icon': Icons.upload_file_outlined,
          'color': AppTheme.primary,
        },
        {
          'title': 'Approved',
          'value': '${_counts['approved'] ?? 0}',
          'trend': _approvedTrend,
          'isPositive': approvedUp,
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
        itemBuilder: (_, _) => _loadingCard(context),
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
      itemBuilder: (context, i) {
        final k = kpis[i];
        return KpiCard(
          title: k['title'] as String,
          value: k['value'] as String,
          trend: k['trend'] as String,
          isPositive: k['isPositive'] as bool,
          icon: k['icon'] as IconData,
          iconColor: k['color'] as Color?,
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
        child: CircularProgressIndicator(color: t.primary, strokeWidth: 2),
      ),
    );
  }

  // ── Charts Row ────────────────────────────────────────────────────────────

  Widget _buildChartsRow(BuildContext context) {
    final t = TC.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left — Status bar chart
        Expanded(
          flex: 2,
          child: Container(
            height: 300,
            padding: const EdgeInsets.all(20),
            decoration: _cardDec(t),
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
                          'Innovation Status Overview',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: t.text,
                          ),
                        ),
                        Text(
                          'Breakdown by submission status',
                          style: TextStyle(color: t.muted, fontSize: 12),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.refresh, size: 18, color: t.muted),
                      onPressed: _fetchData,
                      tooltip: 'Refresh',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(child: _buildStatusBarChart(context)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Right — Dept bar chart
        Expanded(
          flex: 1,
          child: Container(
            height: 300,
            padding: const EdgeInsets.all(20),
            decoration: _cardDec(t),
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
                  'Innovations per department',
                  style: TextStyle(color: t.muted, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Expanded(child: _buildDeptBarChart(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Status bar chart (fl_chart) ───────────────────────────────────────────

  Widget _buildStatusBarChart(BuildContext context) {
    final t = TC.of(context);

    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: t.primary));
    }

    final bars = [
      {
        'label': 'Approved',
        'value': _counts['approved'] ?? 0,
        'color': AppTheme.accent,
      },
      {
        'label': 'Pending',
        'value': _counts['pending'] ?? 0,
        'color': AppTheme.warning,
      },
      {
        'label': 'Rejected',
        'value': _counts['rejected'] ?? 0,
        'color': AppTheme.danger,
      },
      {
        'label': 'Draft',
        'value': _counts['draft'] ?? 0,
        'color': AppTheme.secondary,
      },
    ];

    final maxVal = bars
        .map((b) => b['value'] as int)
        .fold(0, (a, b) => a > b ? a : b);
    if (maxVal == 0) {
      return Center(
        child: Text(
          'No innovation data yet',
          style: TextStyle(color: t.muted, fontSize: 13),
        ),
      );
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxVal * 1.4,
        barTouchData: BarTouchData(
          touchCallback: (event, response) => setState(() {
            _touchedStatusBar =
                (response?.spot != null &&
                    event is! FlTapUpEvent &&
                    event is! FlPanEndEvent)
                ? response!.spot!.touchedBarGroupIndex
                : -1;
          }),
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => t.card,
            tooltipBorder: BorderSide(color: t.div),
            getTooltipItem: (group, gi, rod, _) => BarTooltipItem(
              '${bars[gi]['label']}\n',
              TextStyle(
                color: t.text,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
              children: [
                TextSpan(
                  text: '${rod.toY.toInt()} innovations',
                  style: TextStyle(
                    color: bars[gi]['color'] as Color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= bars.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${bars[i]['value']}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: t.text,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= bars.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: bars[i]['color'] as Color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        bars[i]['label'] as String,
                        style: TextStyle(fontSize: 9, color: t.muted),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: t.div, strokeWidth: 0.8),
        ),
        borderData: FlBorderData(show: false),
        barGroups: bars.asMap().entries.map((e) {
          final isTouched = e.key == _touchedStatusBar;
          final color = e.value['color'] as Color;
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: (e.value['value'] as int).toDouble(),
                color: isTouched ? color : color.withOpacity(0.8),
                width: 40,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxVal * 1.4,
                  color: t.div.withOpacity(0.25),
                ),
              ),
            ],
            showingTooltipIndicators: isTouched ? [0] : [],
          );
        }).toList(),
      ),
      swapAnimationDuration: const Duration(milliseconds: 500),
      swapAnimationCurve: Curves.easeInOut,
    );
  }

  // ── Dept bar chart (fl_chart) ─────────────────────────────────────────────

  Widget _buildDeptBarChart(BuildContext context) {
    final t = TC.of(context);

    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: t.primary));
    }
    if (_deptData.isEmpty) {
      return Center(
        child: Text(
          'No data yet',
          style: TextStyle(color: t.muted, fontSize: 13),
        ),
      );
    }

    final maxVal = _deptData
        .map((d) => d['count'] as int)
        .fold(0, (a, b) => a > b ? a : b)
        .toDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxVal * 1.4,
        barTouchData: BarTouchData(
          touchCallback: (event, response) => setState(() {
            _touchedDeptBar =
                (response?.spot != null &&
                    event is! FlTapUpEvent &&
                    event is! FlPanEndEvent)
                ? response!.spot!.touchedBarGroupIndex
                : -1;
          }),
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => t.card,
            tooltipBorder: BorderSide(color: t.div),
            getTooltipItem: (group, gi, rod, _) => BarTooltipItem(
              '${_deptData[gi]['name']}\n',
              TextStyle(
                color: t.text,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
              children: [
                TextSpan(
                  text:
                      '${rod.toY.toInt()} innovations\n'
                      '${((_deptData[gi]["pct"] as double) * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: _deptData[gi]['color'] as Color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= _deptData.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${_deptData[i]['count']}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: t.text,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= _deptData.length) return const SizedBox();
                final name = _deptData[i]['name'] as String;
                final short = name.length > 5
                    ? '${name.substring(0, 4)}..'
                    : name;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    short,
                    style: TextStyle(fontSize: 9, color: t.muted),
                    textAlign: TextAlign.center,
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: t.div, strokeWidth: 0.8),
        ),
        borderData: FlBorderData(show: false),
        barGroups: _deptData.asMap().entries.map((e) {
          final isTouched = e.key == _touchedDeptBar;
          final color = e.value['color'] as Color;
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: (e.value['count'] as int).toDouble(),
                color: isTouched ? color : color.withOpacity(0.8),
                width: 28,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(5),
                ),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxVal * 1.4,
                  color: t.div.withOpacity(0.25),
                ),
              ),
            ],
            showingTooltipIndicators: isTouched ? [0] : [],
          );
        }).toList(),
      ),
      swapAnimationDuration: const Duration(milliseconds: 500),
      swapAnimationCurve: Curves.easeInOut,
    );
  }

  // ── Recent Submissions ────────────────────────────────────────────────────

  Widget _buildRecentSubmissions(BuildContext context) {
    final t = TC.of(context);
    final filtered = _filteredSubmissions;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDec(t),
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
                Expanded(flex: 3, child: _hdr('TITLE', t)),
                Expanded(flex: 2, child: _hdr('APPLICANT', t)),
                Expanded(flex: 2, child: _hdr('DEPARTMENT', t)),
                Expanded(flex: 1, child: _hdr('DATE', t)),
                Expanded(flex: 1, child: _hdr('STATUS', t)),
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

  // ── Helpers ───────────────────────────────────────────────────────────────

  BoxDecoration _cardDec(TC t) => BoxDecoration(
    color: t.card,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8),
    ],
  );

  Widget _hdr(String label, TC t) => Text(
    label,
    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.muted),
  );
}
