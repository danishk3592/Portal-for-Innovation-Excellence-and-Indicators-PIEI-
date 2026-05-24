import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/innovation_service.dart';
import '../../core/services/report_service.dart';
import '../../core/services/user_service.dart';
import '../../widgets/common/app_layout.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../app.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:js' as js;

class ReportsScreen extends StatefulWidget {
  final String role;
  const ReportsScreen({super.key, required this.role});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // ── Config state ──────────────────────────────────────────────────────────
  late String selectedReportType;
  String selectedDateRange = 'Last 30 Days';
  bool growthRate = true;
  bool kpiSummary = true;
  bool rawData = false;
  bool trendComparison = false;

  // ── Certificate state ─────────────────────────────────────────────────────
  String _certAwardType = 'Innovation Excellence Award';
  List<Profile> _allProfiles = [];
  String? _certRecipientId;

  // ── Report list state ─────────────────────────────────────────────────────
  List<Report> _reports = [];
  bool _loadingReports = true;
  String _reportSearch = '';
  final TextEditingController _reportSearchController = TextEditingController();

  // ── Action state ──────────────────────────────────────────────────────────
  bool _isGenerating = false;
  bool _isPreviewing = false;

  // ── Chart state (real data from DB) ──────────────────────────────────────
  // List of (monthLabel, count) sorted oldest → newest, last 6 months
  List<_MonthPoint> _chartPoints = [];
  bool _chartLoading = true;

  List<String> get reportTypes {
    if (widget.role == 'admin') {
      return [
        'Academic Innovation Performance',
        'Department Comparison',
        'Annual Research Summary',
        'Grant Utilization Report',
      ];
    } else if (widget.role == 'faculty') {
      return [
        'Department Innovation Summary',
        'My Research Output',
        'Student Submissions Report',
      ];
    } else {
      return ['My Innovation Summary', 'My Submission History'];
    }
  }

  List<Report> get _visibleReports {
    if (_reportSearch.isEmpty) return _reports;
    final q = _reportSearch.toLowerCase();
    return _reports
        .where(
          (r) =>
              (r.name ?? '').toLowerCase().contains(q) ||
              (r.reportType ?? '').toLowerCase().contains(q),
        )
        .toList();
  }

  Widget _buildMiniLineChart(TC t) {
    if (_chartLoading) {
      return Center(
        child: CircularProgressIndicator(color: t.primary, strokeWidth: 2),
      );
    }

    if (_chartPoints.isEmpty) {
      return Center(
        child: Text(
          'No submission data yet',
          style: TextStyle(color: t.muted, fontSize: 12),
        ),
      );
    }

    final isDark = ThemeNotifier.isDark(context);

    // Build FlSpots from real data
    final spots = _chartPoints
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.count.toDouble()))
        .toList();

    // Y-axis ceiling: highest count + small padding
    final maxY =
        (_chartPoints.map((p) => p.count).reduce((a, b) => a > b ? a : b) + 2)
            .toDouble();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(color: t.div, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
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
              reservedSize: 18,
              getTitlesWidget: (value, _) {
                final i = value.toInt();
                if (i < 0 || i >= _chartPoints.length) return const SizedBox();
                return Text(
                  _chartPoints[i].label,
                  style: TextStyle(fontSize: 9, color: t.muted),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => spots.map((s) {
              final i = s.x.toInt();
              final label = i < _chartPoints.length
                  ? _chartPoints[i].label
                  : '';
              return LineTooltipItem(
                '$label\n${s.y.toInt()} submissions',
                TextStyle(
                  color: isDark ? AppTheme.darkText : Colors.white,
                  fontSize: 11,
                ),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppTheme.primary,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: 3,
                color: AppTheme.primary,
                strokeWidth: 1.5,
                strokeColor: isDark ? AppTheme.darkCard : Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.primary.withOpacity(0.08),
            ),
          ),
        ],
        minX: 0,
        maxX: (_chartPoints.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    selectedReportType = reportTypes.first;
    _loadReports();
    _loadChartData();
    if (widget.role == 'admin') _loadProfiles();
  }

  @override
  void dispose() {
    _reportSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadReports() async {
    setState(() => _loadingReports = true);
    try {
      final data = await ReportService.fetchAll(
        scopeRole: widget.role == 'admin' ? null : widget.role,
      );
      if (mounted) setState(() => _reports = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load reports: $e'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingReports = false);
    }
  }

  Future<void> _loadProfiles() async {
    try {
      final profiles = await UserService.fetchAll();
      if (mounted) {
        setState(() {
          _allProfiles = profiles;
          if (profiles.isNotEmpty) _certRecipientId = profiles.first.id;
        });
      }
    } catch (_) {}
  }

  Future<void> _loadChartData() async {
    setState(() => _chartLoading = true);
    try {
      final uid = AuthService.currentUserId;
      final profile = uid != null ? await AuthService.getMyProfile() : null;

      // Map dropdown label → number of months to look back
      final monthsBack = switch (selectedDateRange) {
        'Last 30 Days' => 1,
        'Last 3 Months' => 3,
        'Last 6 Months' => 6,
        'This Year' => 12,
        _ => 6,
      };

      Map<String, int> rawCounts;
      if (widget.role == 'admin') {
        rawCounts = await InnovationService.fetchMonthlyCount(
          monthsBack: monthsBack,
        );
      } else if (widget.role == 'faculty' && profile?.department != null) {
        rawCounts = await InnovationService.fetchMonthlyCount(
          monthsBack: monthsBack,
          department: profile!.department,
        );
      } else if (widget.role == 'student' && uid != null) {
        rawCounts = await InnovationService.fetchMonthlyCount(
          monthsBack: monthsBack,
          submittedByUuid: uid,
        );
      } else {
        rawCounts = {};
      }

      // Build chart slots — weekly for 30-day view, monthly otherwise
      final now = DateTime.now();
      const abbrev = [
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
      final points = <_MonthPoint>[];

      if (selectedDateRange == 'Last 30 Days') {
        // Use day-level data for accurate weekly bucketing
        Map<String, int> dailyCounts;
        if (widget.role == 'admin') {
          dailyCounts = await InnovationService.fetchDailyCount(daysBack: 30);
        } else if (widget.role == 'faculty' && profile?.department != null) {
          dailyCounts = await InnovationService.fetchDailyCount(
            daysBack: 30,
            department: profile!.department,
          );
        } else if (widget.role == 'student' && uid != null) {
          dailyCounts = await InnovationService.fetchDailyCount(
            daysBack: 30,
            submittedByUuid: uid,
          );
        } else {
          dailyCounts = {};
        }

        // Sum daily counts into 4 weekly buckets
        for (int week = 3; week >= 0; week--) {
          int weekCount = 0;
          for (int day = 0; day < 7; day++) {
            final d = now.subtract(Duration(days: week * 7 + day));
            final key =
                '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
            weekCount += dailyCounts[key] ?? 0;
          }
          final label = 'W${4 - week}';
          points.add(_MonthPoint(label: label, count: weekCount));
        }
      } else {
        for (int i = monthsBack - 1; i >= 0; i--) {
          final dt = DateTime(now.year, now.month - i, 1);
          final key = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
          points.add(
            _MonthPoint(
              label: abbrev[dt.month - 1],
              count: rawCounts[key] ?? 0,
            ),
          );
        }
      }

      if (mounted) {
        setState(() {
          _chartPoints = points;
          _chartLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _chartLoading = false);
    }
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  void _onPreviewReport() {
    setState(() => _isPreviewing = true);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _isPreviewing = false);
      // Open a preview window (same as generate but watermarked PREVIEW)
      _printReportHtml(
        title: '$selectedReportType — PREVIEW',
        dateRange: selectedDateRange,
        role: widget.role,
        metrics: {
          if (growthRate) 'Growth Rate': 'Preview data',
          if (kpiSummary) 'KPI Summary': 'Preview data',
          if (rawData) 'Raw Data': 'Preview data',
          if (trendComparison) 'Trend Comparison': 'Preview data',
        },
        chartPoints: _chartPoints,
        todayLabel: _todayLabel(),
      );
    });
  }

  Future<void> _onGenerateReport() async {
    // Guard: prevent any re-entry while already generating
    if (_isGenerating) return;

    if (!growthRate && !kpiSummary && !rawData && !trendComparison) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one metric.'),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }
    final uid = AuthService.currentUserId;
    if (uid == null) return;

    // Lock immediately — before any async work — so no second tap can enter
    setState(() => _isGenerating = true);
    try {
      // 1. Check for duplicates directly from DB (not stale local list)
      //    Block if same report type AND same date range already exists today.
      final todayStr = DateTime.now().toLocal().toString().substring(0, 10);
      final freshReports = await ReportService.fetchAll(
        scopeRole: widget.role == 'admin' ? null : widget.role,
      );
      final existing = freshReports
          .where(
            (r) =>
                (r.reportType ?? '') == selectedReportType &&
                (r.dateRange ?? '') == selectedDateRange &&
                (r.createdAt?.toLocal().toString().substring(0, 10) ?? '') ==
                    todayStr,
          )
          .toList();

      if (existing.isNotEmpty && mounted) {
        // Hard block — same type + same date range already generated today.
        // Just update the local list so the user can see it in the table.
        setState(() => _reports = freshReports);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '"$selectedReportType ($selectedDateRange)" was already generated today. '
              'Find it in the reports list below.',
            ),
            backgroundColor: AppTheme.warning,
            duration: const Duration(seconds: 4),
          ),
        );
        if (mounted) setState(() => _isGenerating = false);
        return;
      }

      // 2. Save to DB as Processing, then immediately mark Ready
      final created = await ReportService.create(
        name: '$selectedReportType · $selectedDateRange',
        reportType: selectedReportType,
        dateRange: selectedDateRange,
        format: 'PDF',
        metrics: {
          'growthRate': growthRate,
          'kpiSummary': kpiSummary,
          'rawData': rawData,
          'trendComparison': trendComparison,
        },
        scopeRole: widget.role,
        generatedByUuid: uid,
      );
      await ReportService.markReady(reportId: created.reportId!, fileUrl: '');

      // 3. Refresh local list from DB so UI reflects the new record
      await _loadReports();

      // 4. Open browser print dialog (Save as PDF)
      _printReportHtml(
        title: selectedReportType,
        dateRange: selectedDateRange,
        role: widget.role,
        metrics: {
          if (growthRate)
            'Growth Rate':
                '${_chartPoints.isNotEmpty ? _chartPoints.last.count : 0} this month',
          if (kpiSummary) 'KPI Summary': 'See trend chart',
          if (rawData) 'Raw Data': 'Available on request',
          if (trendComparison)
            'Trend Comparison': '${_chartPoints.length} months of data',
        },
        chartPoints: _chartPoints,
        todayLabel: _todayLabel(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"$selectedReportType" saved! Print dialog opened.'),
            backgroundColor: AppTheme.accent,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      // Always unlock — runs even if an exception was thrown
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _onDeleteReport(Report report) async {
    final t = TC.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: t.card,
        title: Text('Delete Report', style: TextStyle(color: t.text)),
        content: Text(
          'Remove "${report.name}" from your reports?',
          style: TextStyle(color: t.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ReportService.delete(report.reportId!);
      await _loadReports();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${report.name}" deleted.'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    }
  }

  Future<void> _onGenerateCertificate() async {
    if (_certRecipientId == null) return;
    final uid = AuthService.currentUserId;
    if (uid == null) return;
    try {
      // Save cert record to DB
      await CertificateService.create(
        recipientId: _certRecipientId!,
        awardType: _certAwardType,
        issuedBy: uid,
      );

      // Find recipient name for the certificate
      final recipient = _allProfiles.firstWhere(
        (p) => p.id == _certRecipientId,
        orElse: () => Profile(id: _certRecipientId!, fullName: 'Recipient'),
      );

      // Open styled certificate in browser print dialog
      _printCertificateHtml(
        recipientName: recipient.fullName ?? 'Recipient',
        awardType: _certAwardType,
        todayLabel: _todayLabel(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Certificate issued & print dialog opened!'),
            backgroundColor: AppTheme.accent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    }
  }

  void _printReportHtml({
    required String title,
    required String dateRange,
    required String role,
    required Map<String, String> metrics,
    required List<_MonthPoint> chartPoints,
    required String todayLabel,
  }) {
    final metricsRows = metrics.entries
        .map(
          (e) =>
              '<tr>'
              '<td style="padding:8px 16px;border-bottom:1px solid #e5e7eb;font-weight:600;font-size:13px">${e.key}</td>'
              '<td style="padding:8px 16px;border-bottom:1px solid #e5e7eb;font-size:13px">${e.value}</td>'
              '</tr>',
        )
        .join();

    final maxCount = chartPoints.isEmpty
        ? 1
        : chartPoints.map((p) => p.count).reduce((a, b) => a > b ? a : b);

    final bars = chartPoints.map((p) {
      final pct = maxCount > 0 ? (p.count / maxCount * 100).round() : 0;
      return '<div style="display:flex;align-items:flex-end;flex-direction:column;'
          'gap:4px;flex:1;text-align:center">'
          '<div style="background:#1e3a8a;border-radius:4px 4px 0 0;width:100%;'
          'height:${pct}px;min-height:4px"></div>'
          '<span style="font-size:11px;color:#6b7280">${p.label}</span>'
          '<span style="font-size:11px;font-weight:600">${p.count}</span>'
          '</div>';
    }).join();

    final roleLabel = role[0].toUpperCase() + role.substring(1);
    final reportId =
        '#IEP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final htmlContent =
        '<!DOCTYPE html><html><head><meta charset="UTF-8">'
        '<title>$title</title>'
        '<style>'
        '@page{margin:2cm}'
        'body{font-family:-apple-system,sans-serif;color:#111827;margin:0;padding:0}'
        '.header{background:#1e3a8a;color:white;padding:32px 40px}'
        '.header h1{margin:0 0 4px;font-size:22px}'
        '.header p{margin:0;font-size:13px;opacity:.8}'
        '.body{padding:32px 40px}'
        '.meta{display:flex;gap:32px;margin-bottom:24px}'
        '.meta-item label{font-size:10px;text-transform:uppercase;color:#6b7280;font-weight:600;display:block}'
        '.meta-item p{margin:4px 0 0;font-size:14px;font-weight:600}'
        'table{width:100%;border-collapse:collapse;margin-bottom:24px}'
        'th{background:#f9fafb;text-align:left;padding:10px 16px;font-size:11px;text-transform:uppercase;color:#6b7280}'
        '.chart{display:flex;align-items:flex-end;gap:8px;height:120px;'
        'border-bottom:2px solid #e5e7eb;padding-bottom:8px;margin-bottom:24px}'
        '.footer{border-top:1px solid #e5e7eb;padding-top:16px;font-size:11px;color:#9ca3af;text-align:center}'
        '@media print{body{-webkit-print-color-adjust:exact;print-color-adjust:exact}}'
        '</style></head><body>'
        '<div class="header"><h1>$title</h1>'
        '<p>Innovation Excellence Portal &nbsp;·&nbsp; Generated $todayLabel</p></div>'
        '<div class="body">'
        '<div class="meta">'
        '<div class="meta-item"><label>Report Type</label><p>$title</p></div>'
        '<div class="meta-item"><label>Date Range</label><p>$dateRange</p></div>'
        '<div class="meta-item"><label>Scope</label><p>$roleLabel</p></div>'
        '<div class="meta-item"><label>Report ID</label><p>$reportId</p></div>'
        '</div>'
        '<h3 style="margin:0 0 12px;font-size:14px">Selected Metrics</h3>'
        '<table><tr><th>Metric</th><th>Value</th></tr>$metricsRows</table>'
        '<h3 style="margin:0 0 12px;font-size:14px">Submission Trend</h3>'
        '<div class="chart">$bars</div>'
        '<div class="footer">Confidential &nbsp;·&nbsp; Innovation Excellence Portal &nbsp;·&nbsp; $todayLabel</div>'
        '</div>'
        '<script>window.onload=function(){window.print();}</script>'
        '</body></html>';

    // Use Blob URL + hidden iframe to print without popup blocker issues
    js.context['__printHtml'] = htmlContent;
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

  void _printCertificateHtml({
    required String recipientName,
    required String awardType,
    required String todayLabel,
  }) {
    final htmlContent =
        '<!DOCTYPE html><html><head><meta charset="UTF-8">'
        '<title>Certificate of $awardType</title>'
        '<style>'
        '@page{margin:1.5cm;size:landscape}'
        'body{font-family:Georgia,serif;margin:0;padding:0;'
        'background:#fff;display:flex;align-items:center;justify-content:center;min-height:100vh}'
        '.cert{border:12px solid #1e3a8a;padding:60px 80px;text-align:center;max-width:800px;width:100%}'
        '.logo{font-size:13px;letter-spacing:3px;text-transform:uppercase;color:#6b7280;margin-bottom:8px}'
        '.org{font-size:22px;font-weight:bold;color:#1e3a8a;margin-bottom:32px}'
        '.presents{font-size:14px;color:#6b7280;margin-bottom:8px}'
        '.cert-title{font-size:36px;color:#1e3a8a;margin-bottom:24px;font-style:italic}'
        '.to{font-size:14px;color:#6b7280;margin-bottom:8px}'
        '.name{font-size:42px;color:#111827;border-bottom:2px solid #1e3a8a;'
        'display:inline-block;padding:0 40px;margin-bottom:24px}'
        '.desc{font-size:14px;color:#374151;max-width:500px;margin:0 auto 32px;line-height:1.8}'
        '.footer{display:flex;justify-content:space-between;margin-top:40px}'
        '.sig{text-align:center}'
        '.sig-line{border-top:1px solid #374151;width:180px;margin:0 auto 6px}'
        '.sig-label{font-size:11px;color:#6b7280}'
        '@media print{body{-webkit-print-color-adjust:exact;print-color-adjust:exact}}'
        '</style></head><body>'
        '<div class="cert">'
        '<div class="logo">Innovation Excellence Portal</div>'
        '<div class="org">Certificate of Achievement</div>'
        '<div class="presents">This is to certify that</div>'
        '<div class="name">$recipientName</div>'
        '<div class="cert-title">$awardType</div>'
        '<div class="desc">has demonstrated exceptional commitment to innovation, '
        'research excellence, and academic achievement at our institution.</div>'
        '<div class="footer">'
        '<div class="sig"><div class="sig-line"></div><div class="sig-label">Date: $todayLabel</div></div>'
        '<div class="sig"><div class="sig-line"></div><div class="sig-label">Administrator Signature</div></div>'
        '<div class="sig"><div class="sig-line"></div><div class="sig-label">Dean\'s Signature</div></div>'
        '</div>'
        '</div>'
        '<script>window.onload=function(){window.print();}</script>'
        '</body></html>';

    // Use Blob URL + hidden iframe to print without popup blocker issues
    js.context['__printHtml'] = htmlContent;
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

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Reports',
      role: widget.role,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.role != 'admin') _buildScopeBanner(context),
          if (widget.role != 'admin') const SizedBox(height: 16),
          _buildConfigCard(context),
          const SizedBox(height: 20),
          _buildPreviewCard(context),
          const SizedBox(height: 20),
          _buildRecentReports(context),
          if (widget.role == 'admin') ...[
            const SizedBox(height: 20),
            _buildCertificateGeneration(context),
          ],
        ],
      ),
    );
  }

  Widget _buildScopeBanner(BuildContext context) {
    final t = TC.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: t.primary.withOpacity(0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: t.primary, size: 16),
          const SizedBox(width: 10),
          Text(
            widget.role == 'student'
                ? 'You can generate and view reports for your own submissions only.'
                : 'You can generate and view reports scoped to your department.',
            style: TextStyle(
              fontSize: 12,
              color: t.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigCard(BuildContext context) {
    final t = TC.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDec(t),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Report Configuration',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: t.text,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _labeledField(
                  context,
                  'Report Type',
                  DropdownButtonFormField<String>(
                    initialValue: selectedReportType,
                    dropdownColor: t.card,
                    style: TextStyle(fontSize: 13, color: t.text),
                    decoration: _inputDec(t),
                    items: reportTypes
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text(
                              v,
                              style: TextStyle(fontSize: 13, color: t.text),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => selectedReportType = v!),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _labeledField(
                  context,
                  'Date Range',
                  DropdownButtonFormField<String>(
                    initialValue: selectedDateRange,
                    dropdownColor: t.card,
                    style: TextStyle(fontSize: 13, color: t.text),
                    decoration: _inputDec(t),
                    items:
                        [
                              'Last 30 Days',
                              'Last 3 Months',
                              'Last 6 Months',
                              'This Year',
                            ]
                            .map(
                              (v) => DropdownMenuItem(
                                value: v,
                                child: Text(
                                  v,
                                  style: TextStyle(fontSize: 13, color: t.text),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      setState(() => selectedDateRange = v!);
                      _loadChartData();
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Include Metrics',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: t.text,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _CheckboxTile(
                label: 'Growth Rate %',
                value: growthRate,
                onChanged: (v) => setState(() => growthRate = v!),
              ),
              const SizedBox(width: 16),
              _CheckboxTile(
                label: 'KPI Summary',
                value: kpiSummary,
                onChanged: (v) => setState(() => kpiSummary = v!),
              ),
              if (widget.role != 'student') ...[
                const SizedBox(width: 16),
                _CheckboxTile(
                  label: 'Raw Data Tables',
                  value: rawData,
                  onChanged: (v) => setState(() => rawData = v!),
                ),
                const SizedBox(width: 16),
                _CheckboxTile(
                  label: 'Trend Comparison',
                  value: trendComparison,
                  onChanged: (v) => setState(() => trendComparison = v!),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: _isPreviewing ? null : _onPreviewReport,
                child: _isPreviewing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Preview Report'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _isGenerating ? null : _onGenerateReport,
                icon: _isGenerating
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.download, size: 14),
                label: Text(_isGenerating ? 'Generating…' : 'Generate Report'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard(BuildContext context) {
    final t = TC.of(context);
    final scopeLabel = widget.role == 'admin'
        ? 'Institute-wide'
        : widget.role == 'faculty'
        ? 'Your Department'
        : 'Your Submissions';
    final metrics = <String>[];
    if (growthRate) metrics.add('Growth Rate %');
    if (kpiSummary) metrics.add('KPI Summary');
    if (rawData) metrics.add('Raw Data Tables');
    if (trendComparison) metrics.add('Trend Comparison');

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDec(t),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Document Preview',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: t.text,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Live Preview',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border.all(color: t.div),
              borderRadius: BorderRadius.circular(8),
              color: t.bg,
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
                        Row(
                          children: [
                            Icon(Icons.hub, color: t.primary, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Innovation Excellence Portal',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: t.primary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'OFFICIAL ACADEMIC REPORT',
                          style: TextStyle(
                            fontSize: 10,
                            color: t.muted,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Generated: ${_todayLabel()}',
                          style: TextStyle(fontSize: 11, color: t.muted),
                        ),
                        Text(
                          'Scope: $scopeLabel',
                          style: TextStyle(fontSize: 11, color: t.muted),
                        ),
                      ],
                    ),
                  ],
                ),
                Divider(height: 24, color: t.div),
                Text(
                  selectedReportType,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: t.text,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: t.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    selectedDateRange,
                    style: TextStyle(
                      fontSize: 11,
                      color: t.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (metrics.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    children: metrics
                        .map(
                          (m) => Chip(
                            label: Text(
                              m,
                              style: const TextStyle(fontSize: 11),
                            ),
                            padding: EdgeInsets.zero,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Growth Trends',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: t.text,
                      ),
                    ),
                    InkWell(
                      onTap: _loadChartData,
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.refresh, size: 16, color: t.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(height: 100, child: _buildMiniLineChart(t)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentReports(BuildContext context) {
    final t = TC.of(context);
    final reports = _visibleReports;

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
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recently Generated Reports',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: t.text,
                  ),
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 200,
                      child: TextField(
                        controller: _reportSearchController,
                        style: TextStyle(fontSize: 13, color: t.text),
                        onChanged: (v) => setState(() => _reportSearch = v),
                        decoration: InputDecoration(
                          hintText: 'Search reports...',
                          hintStyle: TextStyle(fontSize: 12, color: t.muted),
                          prefixIcon: Icon(
                            Icons.search,
                            size: 16,
                            color: t.muted,
                          ),
                          suffixIcon: _reportSearch.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear,
                                    size: 14,
                                    color: t.muted,
                                  ),
                                  onPressed: () {
                                    _reportSearchController.clear();
                                    setState(() => _reportSearch = '');
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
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
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(Icons.refresh, size: 18, color: t.muted),
                      onPressed: _loadReports,
                      tooltip: 'Refresh',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: t.div),
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: t.bg,
            child: Row(
              children: [
                Expanded(flex: 3, child: _hdr('REPORT NAME', t)),
                Expanded(flex: 1, child: _hdr('DATE RANGE', t)),
                Expanded(child: _hdr('DATE', t)),
                Expanded(child: _hdr('FORMAT', t)),
                Expanded(child: _hdr('STATUS', t)),
                SizedBox(width: 80, child: _hdr('ACTIONS', t)),
              ],
            ),
          ),
          Divider(height: 1, color: t.div),
          if (_loadingReports)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator(color: t.primary)),
            )
          else if (reports.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  _reportSearch.isEmpty
                      ? 'No reports yet. Generate your first report above.'
                      : 'No reports match "$_reportSearch".',
                  style: TextStyle(color: t.muted, fontSize: 13),
                ),
              ),
            )
          else
            ...reports.map((r) => _buildReportRow(context, r)),
        ],
      ),
    );
  }

  Widget _buildReportRow(BuildContext context, Report r) {
    final t = TC.of(context);
    final isReady = r.status == 'Ready';
    final myUuid = AuthService.currentUserId;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  r.reportType ?? r.name ?? 'Report',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: t.text,
                  ),
                ),
                if ((r.dateRange ?? '').isNotEmpty)
                  Text(
                    r.dateRange!,
                    style: TextStyle(fontSize: 11, color: t.muted),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              r.dateRange ?? '',
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
          Expanded(
            child: Text(
              r.createdAt != null
                  ? '${r.createdAt!.day}/${r.createdAt!.month}/${r.createdAt!.year}'
                  : '',
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: r.format == 'PDF'
                    ? AppTheme.danger.withOpacity(0.1)
                    : AppTheme.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                r.format,
                style: TextStyle(
                  fontSize: 11,
                  color: r.format == 'PDF' ? AppTheme.danger : AppTheme.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isReady ? AppTheme.accent : AppTheme.warning,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  r.status,
                  style: TextStyle(
                    fontSize: 12,
                    color: isReady ? AppTheme.accent : AppTheme.warning,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 80,
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.download,
                    size: 16,
                    color: isReady ? t.primary : t.muted,
                  ),
                  onPressed: isReady
                      ? () => _printReportHtml(
                          title: r.name ?? r.reportType ?? 'Report',
                          dateRange: r.dateRange ?? 'N/A',
                          role: widget.role,
                          metrics: {
                            'Report Type': r.reportType ?? '-',
                            'Date Range': r.dateRange ?? '-',
                            'Format': r.format ?? 'PDF',
                          },
                          chartPoints: _chartPoints,
                          todayLabel: _todayLabel(),
                        )
                      : null,
                  tooltip: isReady ? 'Download' : 'Not ready',
                ),
                if (widget.role == 'admin' || r.generatedByUuid == myUuid)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 16,
                      color: AppTheme.danger,
                    ),
                    onPressed: () => _onDeleteReport(r),
                    tooltip: 'Delete',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificateGeneration(BuildContext context) {
    final t = TC.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDec(t),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.workspace_premium_outlined,
                color: t.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Certificate Generation',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: t.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Recipient dropdown — populated from real profiles
              Expanded(
                child: _labeledField(
                  context,
                  'Select User / Recipient',
                  DropdownButtonFormField<String>(
                    initialValue: _certRecipientId,
                    dropdownColor: t.card,
                    style: TextStyle(fontSize: 13, color: t.text),
                    decoration: _inputDec(t),
                    items: _allProfiles
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(
                              '${p.fullName ?? 'Unknown'} (${p.role ?? ''})',
                              style: TextStyle(fontSize: 13, color: t.text),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _certRecipientId = v),
                    hint: Text(
                      'Select recipient',
                      style: TextStyle(color: t.muted),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Award type
              Expanded(
                child: _labeledField(
                  context,
                  'Award Type',
                  DropdownButtonFormField<String>(
                    initialValue: _certAwardType,
                    dropdownColor: t.card,
                    style: TextStyle(fontSize: 13, color: t.text),
                    decoration: _inputDec(t),
                    items:
                        [
                              'Innovation Excellence Award',
                              'Top Researcher Award',
                              'Best Patent Award',
                              'Grant Achievement Award',
                            ]
                            .map(
                              (v) => DropdownMenuItem(
                                value: v,
                                child: Text(
                                  v,
                                  style: TextStyle(fontSize: 13, color: t.text),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (v) => setState(() => _certAwardType = v!),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Padding(
                padding: const EdgeInsets.only(top: 22),
                child: ElevatedButton.icon(
                  onPressed: _certRecipientId != null
                      ? _onGenerateCertificate
                      : null,
                  icon: const Icon(Icons.workspace_premium_outlined, size: 14),
                  label: const Text('Generate Certificate'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _labeledField(BuildContext context, String label, Widget field) {
    final t = TC.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: t.text,
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }

  InputDecoration _inputDec(TC t) => InputDecoration(
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: t.div),
    ),
  );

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

// ── Data class for chart points ────────────────────────────────────────────

class _MonthPoint {
  final String label; // e.g. 'Jan', 'Feb'
  final int count; // number of submissions that month
  const _MonthPoint({required this.label, required this.count});
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _CheckboxTile extends StatelessWidget {
  final String label;
  final bool value;
  final void Function(bool?) onChanged;
  const _CheckboxTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(value: value, onChanged: onChanged),
        Text(label, style: TextStyle(fontSize: 13, color: t.text)),
      ],
    );
  }
}
