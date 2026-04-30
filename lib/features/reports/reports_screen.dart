import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/report_service.dart';
import '../../core/services/user_service.dart';
import '../../widgets/common/app_layout.dart';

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

  @override
  void initState() {
    super.initState();
    selectedReportType = reportTypes.first;
    _loadReports();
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

  // ── Actions ───────────────────────────────────────────────────────────────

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

  Future<void> _onGenerateReport() async {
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

    setState(() => _isGenerating = true);
    try {
      final created = await ReportService.create(
        name: selectedReportType,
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

      // Simulate processing → ready after 2 s
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;

      await ReportService.markReady(reportId: created.reportId!, fileUrl: '');

      await _loadReports();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"$selectedReportType" generated successfully!'),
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
    } finally {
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
      await CertificateService.create(
        recipientId: _certRecipientId!,
        awardType: _certAwardType,
        issuedBy: uid,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Certificate "$_certAwardType" issued successfully!'),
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
                    value: selectedReportType,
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
                    value: selectedDateRange,
                    dropdownColor: t.card,
                    style: TextStyle(fontSize: 13, color: t.text),
                    decoration: _inputDec(t),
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
                                  style: TextStyle(fontSize: 13, color: t.text),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (v) => setState(() => selectedDateRange = v!),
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
                      'Chart available after data integration',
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
                Expanded(flex: 1, child: _hdr('TYPE', t)),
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
            child: Text(
              r.name ?? r.reportType ?? 'Report',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: t.text,
              ),
            ),
          ),
          Expanded(
            child: Text(
              r.reportType ?? '',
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
                      ? () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'File download requires storage setup',
                            ),
                          ),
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
                    value: _certRecipientId,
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
                    value: _certAwardType,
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
