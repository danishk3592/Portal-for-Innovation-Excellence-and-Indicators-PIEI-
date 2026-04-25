import 'package:flutter/material.dart';
import 'package:innovation/app.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class ReportsScreen extends StatefulWidget {
  final String role;
  const ReportsScreen({super.key, required this.role});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String selectedReportType = 'Academic Innovation Performance';
  String selectedDateRange = 'Last 30 Days';
  bool growthRate = true;
  bool kpiSummary = true;
  bool rawData = false;
  bool trendComparison = false;

  String _certRecipient = 'Alex Rivera (Student - CS)';
  String _certAwardType = 'Innovation Excellence Award';
  String _reportSearch = '';
  final TextEditingController _reportSearchController = TextEditingController();
  bool _isGenerating = false;
  bool _isPreviewing = false;

  final List<Map<String, String>> allReports = [
    {
      'name': 'Quarterly Innovation Review',
      'by': 'Admin Sarah',
      'date': 'Oct 24, 2023',
      'format': 'PDF',
      'status': 'Ready',
      'owner': 'admin',
    },
    {
      'name': 'CS Dept. Publication Stats',
      'by': 'Prof. Jameson',
      'date': 'Oct 22, 2023',
      'format': 'XLSX',
      'status': 'Ready',
      'owner': 'faculty',
    },
    {
      'name': 'Annual Budgetary Forecast',
      'by': 'Admin Sarah',
      'date': 'Oct 20, 2023',
      'format': 'PDF',
      'status': 'Processing',
      'owner': 'admin',
    },
    {
      'name': 'My Innovation Summary',
      'by': 'Alex P.',
      'date': 'Oct 18, 2023',
      'format': 'PDF',
      'status': 'Ready',
      'owner': 'student',
    },
  ];

  List<Map<String, String>> get visibleReports {
    List<Map<String, String>> base;
    if (widget.role == 'admin') {
      base = allReports;
    } else if (widget.role == 'faculty') {
      base = allReports
          .where((r) => r['owner'] == 'faculty' || r['owner'] == 'admin')
          .toList();
    } else {
      base = allReports.where((r) => r['owner'] == 'student').toList();
    }
    if (_reportSearch.isEmpty) return base;
    final q = _reportSearch.toLowerCase();
    return base
        .where(
          (r) =>
              r['name']!.toLowerCase().contains(q) ||
              r['by']!.toLowerCase().contains(q),
        )
        .toList();
  }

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

  @override
  void initState() {
    super.initState();
    selectedReportType = reportTypes.first;
  }

  @override
  void dispose() {
    _reportSearchController.dispose();
    super.dispose();
  }

  void _onPreviewReport() {
    setState(() => _isPreviewing = true);
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() => _isPreviewing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Preview ready: $selectedReportType'),
          backgroundColor: AppTheme.primary,
        ),
      );
    });
  }

  void _onGenerateReport() {
    if (!growthRate && !kpiSummary && !rawData && !trendComparison) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one metric to include.'),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }
    setState(() => _isGenerating = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        allReports.insert(0, {
          'name': selectedReportType,
          'by': widget.role == 'admin'
              ? 'Admin Sarah'
              : widget.role == 'faculty'
              ? 'Prof. Jameson'
              : 'Alex P.',
          'date': _todayLabel(),
          'format': 'PDF',
          'status': 'Ready',
          'owner': widget.role,
        });
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"$selectedReportType" generated successfully.'),
          backgroundColor: AppTheme.accent,
        ),
      );
    });
  }

  void _onDownloadReport(Map<String, String> report) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Downloading "${report['name']}"… (connect storage to enable real download)',
        ),
        backgroundColor: AppTheme.primary,
      ),
    );
  }

  void _onDeleteReport(Map<String, String> report) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Report'),
        content: Text('Remove "${report['name']}" from your reports?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () {
              Navigator.pop(context);
              setState(() => allReports.remove(report));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('"${report['name']}" deleted.'),
                  backgroundColor: AppTheme.danger,
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _onGenerateCertificate() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Certificate "$_certAwardType" generated for $_certRecipient.',
        ),
        backgroundColor: AppTheme.accent,
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Report Type',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: selectedReportType,
                      dropdownColor: t.card,
                      style: TextStyle(fontSize: 13, color: t.text),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: t.div),
                        ),
                      ),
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
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date Range',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: selectedDateRange,
                      dropdownColor: t.card,
                      style: TextStyle(fontSize: 13, color: t.text),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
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
                                'Last 30 Days',
                                'Last 3 Months',
                                'Last 6 Months',
                                'This Year',
                                'Custom Range',
                              ]
                              .map(
                                (v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(
                                    v,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: t.text,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => setState(() => selectedDateRange = v!),
                    ),
                  ],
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
        ? 'Selected Departments: Computer Science, Engineering'
        : widget.role == 'faculty'
        ? 'Department: Engineering'
        : 'Submitted By: Alex P.';
    final metrics = <String>[];
    if (growthRate) metrics.add('Growth Rate %');
    if (kpiSummary) metrics.add('KPI Summary');
    if (rawData) metrics.add('Raw Data Tables');
    if (trendComparison) metrics.add('Trend Comparison');

    return Container(
      padding: const EdgeInsets.all(24),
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
                          'Report ID: #IEP-2024-0082',
                          style: TextStyle(fontSize: 11, color: t.muted),
                        ),
                        Text(
                          'Generated: ${_todayLabel()}',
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
                Text(
                  scopeLabel,
                  style: TextStyle(fontSize: 12, color: t.muted),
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    _PreviewStat(
                      label: 'TOTAL PROJECTS',
                      value: widget.role == 'student' ? '6' : '142',
                      sub: '↑ 12% vs LY',
                    ),
                    if (widget.role != 'student')
                      _PreviewStat(
                        label: 'FUNDING SECURED',
                        value: widget.role == 'faculty' ? '\$340K' : '\$2.4M',
                        sub: '↑ 8.4% vs LY',
                      ),
                    _PreviewStat(
                      label: widget.role == 'student'
                          ? 'APPROVED'
                          : 'PATENT FILINGS',
                      value: widget.role == 'student' ? '4' : '24',
                      sub: 'Steady',
                    ),
                  ],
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
                Text(
                  'Growth Trends (6 Months)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: t.text,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: t.div.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text(
                      'Chart preview',
                      style: TextStyle(color: t.muted, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentReports(BuildContext context) {
    final t = TC.of(context);
    final reports = visibleReports;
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
                SizedBox(
                  width: 200,
                  child: TextField(
                    controller: _reportSearchController,
                    style: TextStyle(fontSize: 13, color: t.text),
                    onChanged: (v) => setState(() => _reportSearch = v),
                    decoration: InputDecoration(
                      hintText: 'Search reports...',
                      hintStyle: TextStyle(fontSize: 12, color: t.muted),
                      prefixIcon: Icon(Icons.search, size: 16, color: t.muted),
                      suffixIcon: _reportSearch.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, size: 14, color: t.muted),
                              onPressed: () {
                                _reportSearchController.clear();
                                setState(() => _reportSearch = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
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
                    'REPORT NAME',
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
                    'GENERATED BY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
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
                  child: Text(
                    'FORMAT',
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
          if (reports.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'No reports found.',
                  style: TextStyle(color: t.muted, fontSize: 13),
                ),
              ),
            )
          else
            ...reports.map((r) {
              final isReady = r['status'] == 'Ready';
              return Container(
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
                      child: Text(
                        r['name']!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: t.text,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        r['by']!,
                        style: TextStyle(fontSize: 13, color: t.muted),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        r['date']!,
                        style: TextStyle(fontSize: 12, color: t.muted),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: r['format'] == 'PDF'
                              ? AppTheme.danger.withOpacity(0.1)
                              : AppTheme.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          r['format']!,
                          style: TextStyle(
                            fontSize: 11,
                            color: r['format'] == 'PDF'
                                ? AppTheme.danger
                                : AppTheme.accent,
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
                              color: isReady
                                  ? AppTheme.accent
                                  : AppTheme.warning,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            r['status']!,
                            style: TextStyle(
                              fontSize: 12,
                              color: isReady
                                  ? AppTheme.accent
                                  : AppTheme.warning,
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
                                ? () => _onDownloadReport(r)
                                : null,
                            tooltip: isReady ? 'Download' : 'Not ready',
                          ),
                          if (widget.role == 'admin' ||
                              r['owner'] == widget.role)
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
            }),
        ],
      ),
    );
  }

  Widget _buildCertificateGeneration(BuildContext context) {
    final t = TC.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select User / Recipient',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _certRecipient,
                      dropdownColor: t.card,
                      style: TextStyle(fontSize: 13, color: t.text),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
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
                                'Alex Rivera (Student - CS)',
                                'Dr. Sarah Miller (Faculty)',
                                'John Doe (Student - Eng)',
                              ]
                              .map(
                                (v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(
                                    v,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: t.text,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => setState(() => _certRecipient = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Award Type',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _certAwardType,
                      dropdownColor: t.card,
                      style: TextStyle(fontSize: 13, color: t.text),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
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
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: t.text,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => setState(() => _certAwardType = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Padding(
                padding: const EdgeInsets.only(top: 22),
                child: ElevatedButton.icon(
                  onPressed: _onGenerateCertificate,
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
}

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

class _PreviewStat extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  const _PreviewStat({
    required this.label,
    required this.value,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: t.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: t.text,
            ),
          ),
          const Text(
            '',
            style: TextStyle(fontSize: 11, color: AppTheme.accent),
          ),
        ],
      ),
    );
  }
}
