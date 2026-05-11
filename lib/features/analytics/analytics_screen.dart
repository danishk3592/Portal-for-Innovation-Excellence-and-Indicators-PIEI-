import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/innovation_service.dart';
import '../../core/services/leaderboard_service.dart';
import '../../widgets/common/app_layout.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:js' as js;

class AnalyticsScreen extends StatefulWidget {
  final String role;
  const AnalyticsScreen({super.key, required this.role});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _loading = true;
  String? _error;

  // Status counts
  int _total = 0, _approved = 0, _pending = 0, _rejected = 0, _draft = 0;

  // Student
  double _myScore = 0;
  int _myRank = 0;
  List<Map<String, dynamic>> _mySubmissions = [];

  // Dept bars
  List<Map<String, dynamic>> _deptBars = [];

  // Monthly trend — last 6 months submission counts
  List<int> _monthlyTrend = List.filled(6, 0);

  // Touched pie index
  int _touchedPieIndex = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _fmtDate(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${m[d.month - 1]} ${d.day}, ${d.year}';
  }

  String _monthLabel(int monthsAgo) {
    final d = DateTime.now();
    final m = DateTime(d.year, d.month - monthsAgo);
    const labels = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return labels[m.month - 1];
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uid = AuthService.currentUserId;
      final profile = uid != null ? await AuthService.getMyProfile() : null;

      // ── Fetch relevant innovations ────────────────────────────────────────
      List<Innovation> innovations;
      if (widget.role == 'admin') {
        innovations = await InnovationService.fetchAll();
      } else if (widget.role == 'faculty' && profile?.department != null) {
        innovations = await InnovationService.fetchByDept(profile!.department!);
      } else if (widget.role == 'student' && uid != null) {
        innovations = await InnovationService.fetchMine(uid);
      } else {
        innovations = [];
      }

      // ── Status counts ─────────────────────────────────────────────────────
      final counts = <String, int>{};
      for (final i in innovations) {
        counts[i.status] = (counts[i.status] ?? 0) + 1;
      }
      _total = innovations.length;
      _approved = counts['approved'] ?? 0;
      _pending = counts['pending'] ?? 0;
      _rejected = counts['rejected'] ?? 0;
      _draft = counts['draft'] ?? 0;

      // ── Student personal history ──────────────────────────────────────────
      if (widget.role == 'student') {
        _mySubmissions = innovations
            .map(
              (inn) => {
                'title': inn.title,
                'type': inn.type ?? 'Research',
                'date': inn.createdAt != null ? _fmtDate(inn.createdAt!) : '—',
                'status': _cap(inn.status),
              },
            )
            .toList();
      }

      // ── Leaderboard (non-admin) ───────────────────────────────────────────
      if (uid != null && widget.role != 'admin') {
        final entry = await LeaderboardService.fetchForUser(uid);
        _myScore = entry?.totalPoints ?? 0;
        _myRank = entry?.rank ?? 0;
      }

      // ── Dept bars (admin always fetches all) ──────────────────────────────
      final allForDept = widget.role == 'admin'
          ? innovations
          : await InnovationService.fetchAll();
      final deptMap = <String, int>{};
      for (final inn in allForDept) {
        final d = inn.department ?? 'Unknown';
        deptMap[d] = (deptMap[d] ?? 0) + 1;
      }
      final sorted = deptMap.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final totalDept = sorted.fold<int>(0, (s, e) => s + e.value);
      final maxCount = sorted.isEmpty ? 1 : sorted.first.value;
      final colors = [
        AppTheme.primary,
        AppTheme.secondary,
        AppTheme.warning,
        AppTheme.accent,
        AppTheme.danger,
      ];
      _deptBars = sorted
          .take(5)
          .toList()
          .asMap()
          .entries
          .map(
            (e) => {
              'name': e.value.key,
              'pts': e.value.value,
              'pct': totalDept > 0 ? e.value.value / totalDept : 0.0,
              'barPct': maxCount > 0 ? e.value.value / maxCount : 0.0,
              'color': colors[e.key % colors.length],
            },
          )
          .toList();

      // ── Monthly trend — last 6 months ─────────────────────────────────────
      final now = DateTime.now();
      final monthly = List.filled(6, 0);
      for (final inn in innovations) {
        if (inn.createdAt != null) {
          final diff =
              (now.year - inn.createdAt!.year) * 12 +
              now.month -
              inn.createdAt!.month;
          if (diff >= 0 && diff < 6) monthly[5 - diff]++;
        }
      }
      _monthlyTrend = monthly;

      if (mounted) setState(() => _loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
  }

  // ── Export ─────────────────────────────────────────────────────────────────

  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  void _exportAnalytics() {
    final roleLabel = widget.role[0].toUpperCase() + widget.role.substring(1);

    // Dept table rows
    final deptRows = _deptBars.map((d) {
      final color = (d['color'] as Color).value
          .toRadixString(16)
          .padLeft(8, '0');
      final hex = '#${color.substring(2)}';
      final pct = ((d['pct'] as double) * 100).toStringAsFixed(1);
      return '<tr>'
          '<td style="padding:8px 16px;border-bottom:1px solid #e5e7eb">${d['name']}</td>'
          '<td style="padding:8px 16px;border-bottom:1px solid #e5e7eb;text-align:center">'
          '<span style="display:inline-block;width:10px;height:10px;border-radius:50%;background:$hex;margin-right:6px"></span>'
          '${d['pts']} submissions</td>'
          '<td style="padding:8px 16px;border-bottom:1px solid #e5e7eb;text-align:center">$pct%</td>'
          '</tr>';
    }).join();

    // Monthly trend bars
    final maxTrend = _monthlyTrend.isEmpty
        ? 1
        : _monthlyTrend.reduce((a, b) => a > b ? a : b);
    final trendBars = List.generate(6, (i) {
      final label = _monthLabel(5 - i);
      final count = _monthlyTrend[i];
      final pct = maxTrend > 0 ? (count / maxTrend * 100).round() : 0;
      return '<div style="display:flex;flex-direction:column;align-items:center;flex:1;gap:4px">'
          '<div style="background:#1e3a8a;border-radius:4px 4px 0 0;width:80%;height:${pct}px;min-height:4px"></div>'
          '<span style="font-size:11px;color:#6b7280">$label</span>'
          '<span style="font-size:11px;font-weight:600">$count</span>'
          '</div>';
    }).join();

    final approvedPct = _total > 0
        ? (_approved / _total * 100).toStringAsFixed(1)
        : '0.0';

    final html =
        '<!DOCTYPE html><html><head><meta charset="UTF-8">'
        '<title>Analytics Export</title>'
        '<style>'
        '@page{margin:2cm}'
        'body{font-family:-apple-system,sans-serif;color:#111827;margin:0;padding:0}'
        '.header{background:#1e3a8a;color:white;padding:32px 40px}'
        '.header h1{margin:0 0 4px;font-size:22px}'
        '.header p{margin:0;font-size:13px;opacity:.8}'
        '.body{padding:32px 40px}'
        '.kpi-row{display:flex;gap:16px;margin-bottom:28px}'
        '.kpi{flex:1;background:#f9fafb;border:1px solid #e5e7eb;border-radius:8px;padding:16px;text-align:center}'
        '.kpi .val{font-size:28px;font-weight:700;color:#1e3a8a}'
        '.kpi .lbl{font-size:12px;color:#6b7280;margin-top:4px}'
        'h3{font-size:14px;margin:0 0 12px}'
        'table{width:100%;border-collapse:collapse;margin-bottom:28px}'
        'th{background:#f9fafb;text-align:left;padding:10px 16px;font-size:11px;text-transform:uppercase;color:#6b7280}'
        '.trend{display:flex;align-items:flex-end;gap:8px;height:120px;border-bottom:2px solid #e5e7eb;padding-bottom:8px;margin-bottom:28px}'
        '.footer{border-top:1px solid #e5e7eb;padding-top:16px;font-size:11px;color:#9ca3af;text-align:center}'
        '@media print{body{-webkit-print-color-adjust:exact;print-color-adjust:exact}}'
        '</style></head><body>'
        '<div class="header"><h1>Analytics Report — Innovation Excellence Portal</h1>'
        '<p>Scope: $roleLabel &nbsp;·&nbsp; Exported ${_todayLabel()}</p></div>'
        '<div class="body">'
        '<h3>Overview</h3>'
        '<div class="kpi-row">'
        '<div class="kpi"><div class="val">$_total</div><div class="lbl">Total Submissions</div></div>'
        '<div class="kpi"><div class="val" style="color:#059669">$_approved</div><div class="lbl">Approved</div></div>'
        '<div class="kpi"><div class="val" style="color:#d97706">$_pending</div><div class="lbl">Pending</div></div>'
        '<div class="kpi"><div class="val" style="color:#dc2626">$_rejected</div><div class="lbl">Rejected</div></div>'
        '<div class="kpi"><div class="val" style="color:#6b7280">$_draft</div><div class="lbl">Draft</div></div>'
        '<div class="kpi"><div class="val">$approvedPct%</div><div class="lbl">Approval Rate</div></div>'
        '</div>'
        '<h3>Submission Trend (Last 6 Months)</h3>'
        '<div class="trend">$trendBars</div>'
        '<h3>Department Performance</h3>'
        '<table><tr><th>Department</th><th>Submissions</th><th>Share</th></tr>$deptRows</table>'
        '<div class="footer">Confidential &nbsp;·&nbsp; Innovation Excellence Portal &nbsp;·&nbsp; ${_todayLabel()}</div>'
        '</div>'
        '<script>window.onload=function(){window.print();}</script>'
        '</body></html>';

    js.context['__printHtml'] = html;
    js.context.callMethod('eval', [
      '(function(){'
          '  var blob=new Blob([window.__printHtml],{type:"text/html"});'
          '  var url=URL.createObjectURL(blob);'
          '  var iframe=document.createElement("iframe");'
          '  iframe.style.display="none";'
          '  iframe.src=url;'
          '  document.body.appendChild(iframe);'
          '  iframe.onload=function(){'
          '    iframe.contentWindow.print();'
          '    setTimeout(function(){'
          '      document.body.removeChild(iframe);'
          '      URL.revokeObjectURL(url);'
          '    },1000);'
          '  };'
          '  window.__printHtml=null;'
          '})()',
    ]);
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Analytics',
      role: widget.role,
      child: _loading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(60),
                child: CircularProgressIndicator(),
              ),
            )
          : _error != null
          ? _buildError(context)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildKpiRow(context),
                const SizedBox(height: 24),
                _buildChartsRow(context),
                const SizedBox(height: 24),
                if (widget.role == 'admin') _buildDeptTable(context),
                if (widget.role == 'student') _buildPersonalStats(context),
              ],
            ),
    );
  }

  // ── Error ──────────────────────────────────────────────────────────────────

  Widget _buildError(BuildContext context) {
    final t = TC.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.danger, size: 40),
            const SizedBox(height: 12),
            Text(
              'Failed to load analytics',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: t.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _error ?? '',
              style: TextStyle(fontSize: 12, color: t.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh, size: 14),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // ── KPI row ────────────────────────────────────────────────────────────────

  Widget _buildKpiRow(BuildContext context) {
    final t = TC.of(context);
    final List<Map<String, dynamic>> kpis;

    if (widget.role == 'admin') {
      kpis = [
        {
          'label': 'Total Submissions',
          'value': '$_total',
          'color': AppTheme.primary,
          'icon': Icons.article_outlined,
        },
        {
          'label': 'Approved',
          'value': '$_approved',
          'color': AppTheme.accent,
          'icon': Icons.check_circle_outline,
        },
        {
          'label': 'Pending',
          'value': '$_pending',
          'color': AppTheme.warning,
          'icon': Icons.hourglass_empty_outlined,
        },
        {
          'label': 'Rejected',
          'value': '$_rejected',
          'color': AppTheme.danger,
          'icon': Icons.cancel_outlined,
        },
        {
          'label': 'Departments',
          'value': '${_deptBars.length}',
          'color': AppTheme.secondary,
          'icon': Icons.account_tree_outlined,
        },
        {
          'label': 'Approval Rate',
          'value': _total > 0
              ? '${((_approved / _total) * 100).toStringAsFixed(1)}%'
              : '—',
          'color': AppTheme.primary,
          'icon': Icons.star_outline,
        },
      ];
    } else if (widget.role == 'faculty') {
      kpis = [
        {
          'label': 'Dept Submissions',
          'value': '$_total',
          'color': AppTheme.primary,
          'icon': Icons.article_outlined,
        },
        {
          'label': 'Approved',
          'value': '$_approved',
          'color': AppTheme.accent,
          'icon': Icons.check_circle_outline,
        },
        {
          'label': 'Pending Reviews',
          'value': '$_pending',
          'color': AppTheme.warning,
          'icon': Icons.hourglass_empty_outlined,
        },
        {
          'label': 'Rejected',
          'value': '$_rejected',
          'color': AppTheme.danger,
          'icon': Icons.cancel_outlined,
        },
      ];
    } else {
      kpis = [
        {
          'label': 'My Submissions',
          'value': '$_total',
          'color': AppTheme.primary,
          'icon': Icons.upload_file_outlined,
        },
        {
          'label': 'Approved',
          'value': '$_approved',
          'color': AppTheme.accent,
          'icon': Icons.check_circle_outline,
        },
        {
          'label': 'My Score',
          'value': _myScore > 0 ? _myScore.toStringAsFixed(0) : '—',
          'color': AppTheme.secondary,
          'icon': Icons.star_outline,
        },
        {
          'label': 'Global Rank',
          'value': _myRank > 0 ? '#$_myRank' : '—',
          'color': AppTheme.warning,
          'icon': Icons.leaderboard_outlined,
        },
      ];
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: kpis.length,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: kpis.length,
      itemBuilder: (_, i) {
        final k = kpis[i];
        return Container(
          padding: const EdgeInsets.all(14),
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
              Icon(k['icon'] as IconData, color: k['color'] as Color, size: 18),
              const Spacer(),
              Text(
                k['value'] as String,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: t.text,
                ),
              ),
              Text(
                k['label'] as String,
                style: TextStyle(fontSize: 10, color: t.muted),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Charts row ─────────────────────────────────────────────────────────────

  Widget _buildChartsRow(BuildContext context) {
    final t = TC.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Left: Line chart (monthly trend) ─────────────────────────────────
        Expanded(
          flex: 2,
          child: Container(
            height: 300,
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
                  widget.role == 'student'
                      ? 'My Innovation Trend'
                      : 'Submissions Over Last 6 Months',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: t.text,
                  ),
                ),
                Text(
                  'Monthly submission count',
                  style: TextStyle(fontSize: 12, color: t.muted),
                ),
                const SizedBox(height: 16),
                Expanded(child: _buildLineChart(context)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // ── Right: Pie + dept bars ────────────────────────────────────────────
        Expanded(
          child: Column(
            children: [
              // Status Pie Chart
              Container(
                padding: const EdgeInsets.all(20),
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
                    Text(
                      'Status Breakdown',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _total == 0
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                'No data yet',
                                style: TextStyle(color: t.muted, fontSize: 12),
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLegend(
                                      context,
                                      AppTheme.accent,
                                      'Approved ($_approved)',
                                    ),
                                    _buildLegend(
                                      context,
                                      AppTheme.warning,
                                      'Pending ($_pending)',
                                    ),
                                    _buildLegend(
                                      context,
                                      AppTheme.danger,
                                      'Rejected ($_rejected)',
                                    ),
                                    if (_draft > 0)
                                      _buildLegend(
                                        context,
                                        AppTheme.secondary,
                                        'Draft ($_draft)',
                                      ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 120,
                                width: 120,
                                child: _buildPieChart(context),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Dept Performance — fl_chart horizontal bars
              Container(
                padding: const EdgeInsets.all(20),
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
                    Text(
                      'Department Performance',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _deptBars.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                'No data yet',
                                style: TextStyle(color: t.muted, fontSize: 12),
                              ),
                            ),
                          )
                        : SizedBox(
                            height: _deptBars.length * 40.0,
                            child: _buildHorizontalBarChart(context),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── fl_chart: Line chart (monthly trend) ──────────────────────────────────

  Widget _buildLineChart(BuildContext context) {
    final t = TC.of(context);
    final maxY = (_monthlyTrend.reduce((a, b) => a > b ? a : b) + 2)
        .toDouble()
        .clamp(4.0, double.infinity);
    final spots = _monthlyTrend
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.toDouble()))
        .toList();

    if (_monthlyTrend.every((v) => v == 0)) {
      return Center(
        child: Text(
          'No submissions yet',
          style: TextStyle(color: t.muted, fontSize: 12),
        ),
      );
    }

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 5,
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: t.div, strokeWidth: 0.8),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: maxY > 5 ? (maxY / 4).ceilToDouble() : 1,
              getTitlesWidget: (v, _) => Text(
                '${v.toInt()}',
                style: TextStyle(fontSize: 9, color: t.muted),
              ),
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (v, _) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _monthLabel(5 - v.toInt()),
                  style: TextStyle(fontSize: 9, color: t.muted),
                ),
              ),
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => spots
                .map(
                  (s) => LineTooltipItem(
                    '${s.y.toInt()} submission${s.y != 1 ? 's' : ''}',
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.35,
            color: t.primary,
            barWidth: 2.5,
            dotData: FlDotData(
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: t.primary,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  t.primary.withOpacity(0.3),
                  t.primary.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  // ── fl_chart: Pie chart (status breakdown) ────────────────────────────────

  Widget _buildPieChart(BuildContext context) {
    final sections = <PieChartSectionData>[
      if (_approved > 0)
        PieChartSectionData(
          value: _approved.toDouble(),
          color: AppTheme.accent,
          radius: _touchedPieIndex == 0 ? 36 : 30,
          title: '',
          showTitle: false,
        ),
      if (_pending > 0)
        PieChartSectionData(
          value: _pending.toDouble(),
          color: AppTheme.warning,
          radius: _touchedPieIndex == 1 ? 36 : 30,
          title: '',
          showTitle: false,
        ),
      if (_rejected > 0)
        PieChartSectionData(
          value: _rejected.toDouble(),
          color: AppTheme.danger,
          radius: _touchedPieIndex == 2 ? 36 : 30,
          title: '',
          showTitle: false,
        ),
      if (_draft > 0)
        PieChartSectionData(
          value: _draft.toDouble(),
          color: AppTheme.secondary,
          radius: _touchedPieIndex == 3 ? 36 : 30,
          title: '',
          showTitle: false,
        ),
    ];

    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: 30,
            sectionsSpace: 2,
            pieTouchData: PieTouchData(
              touchCallback: (e, r) {
                setState(() {
                  if (!e.isInterestedForInteractions ||
                      r == null ||
                      r.touchedSection == null) {
                    _touchedPieIndex = -1;
                  } else {
                    _touchedPieIndex = r.touchedSection!.touchedSectionIndex;
                  }
                });
              },
            ),
          ),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$_total',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: TC.of(context).text,
              ),
            ),
            Text(
              'Total',
              style: TextStyle(fontSize: 9, color: TC.of(context).muted),
            ),
          ],
        ),
      ],
    );
  }

  // ── fl_chart: Horizontal bar chart (dept performance) ─────────────────────

  Widget _buildHorizontalBarChart(BuildContext context) {
    final t = TC.of(context);
    final maxVal = _deptBars
        .map((d) => d['pts'] as int)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxVal * 1.4,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: t.div, strokeWidth: 0.8),
        ),
        borderData: FlBorderData(show: false),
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
              reservedSize: 18,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= _deptBars.length) return const SizedBox();
                return Text(
                  '${_deptBars[i]['pts']}',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: t.text,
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
                if (i < 0 || i >= _deptBars.length) return const SizedBox();
                final name = _deptBars[i]['name'] as String;
                final short = name.length > 5
                    ? '${name.substring(0, 4)}..'
                    : name;
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    short,
                    style: TextStyle(fontSize: 8, color: t.muted),
                    textAlign: TextAlign.center,
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: _deptBars
            .asMap()
            .entries
            .map(
              (e) => BarChartGroupData(
                x: e.key,
                barRods: [
                  BarChartRodData(
                    toY: (e.value['pts'] as int).toDouble(),
                    color: e.value['color'] as Color,
                    width: 20,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxVal * 1.4,
                      color: t.div.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            )
            .toList(),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (g, _, rod, _) => BarTooltipItem(
              '${_deptBars[g.x]['name']}\n${rod.toY.toInt()} innovations',
              const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  // ── Legend helper ──────────────────────────────────────────────────────────

  Widget _buildLegend(BuildContext context, Color color, String label) {
    final t = TC.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, color: t.muted)),
        ],
      ),
    );
  }

  // ── Dept table (admin) ─────────────────────────────────────────────────────

  Widget _buildDeptTable(BuildContext context) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Department Performance',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: t.text,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _loading ? null : _exportAnalytics,
                  icon: const Icon(Icons.download, size: 14),
                  label: const Text('Export', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: t.div),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: t.bg,
            child: Row(
              children: [
                Expanded(
                  flex: 3,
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
                    'INNOVATIONS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'SHARE %',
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
          if (_deptBars.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'No data yet',
                  style: TextStyle(color: t.muted, fontSize: 13),
                ),
              ),
            )
          else
            ..._deptBars.map(
              (d) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: d['color'] as Color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              d['name'] as String,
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
                      child: Text(
                        '${d['pts']}',
                        style: TextStyle(fontSize: 13, color: t.text),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${((d['pct'] as double) * 100).toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Showing ${_deptBars.length} department(s)',
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
        ],
      ),
    );
  }

  // ── Personal stats (student) ───────────────────────────────────────────────

  Widget _buildPersonalStats(BuildContext context) {
    final t = TC.of(context);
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
          Text(
            'My Submission History',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: t.text,
            ),
          ),
          const SizedBox(height: 16),
          if (_mySubmissions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No submissions yet',
                  style: TextStyle(color: t.muted, fontSize: 13),
                ),
              ),
            )
          else
            ..._mySubmissions.map((s) {
              final status = s['status'] as String;
              final sc = status == 'Approved'
                  ? AppTheme.accent
                  : status == 'Pending'
                  ? AppTheme.warning
                  : AppTheme.danger;
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        s['title'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: t.text,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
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
                            s['type'] as String,
                            style: TextStyle(fontSize: 11, color: t.primary),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        s['date'] as String,
                        style: TextStyle(fontSize: 12, color: t.muted),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: sc.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: sc,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                status,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: sc,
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
            }),
        ],
      ),
    );
  }
}
