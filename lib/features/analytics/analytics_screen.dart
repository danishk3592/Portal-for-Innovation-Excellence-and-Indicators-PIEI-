import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/innovation_service.dart';
import '../../core/services/leaderboard_service.dart';
import '../../widgets/common/app_layout.dart';

class AnalyticsScreen extends StatefulWidget {
  final String role;
  const AnalyticsScreen({super.key, required this.role});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _loading = true;
  String? _error;

  // Counts from innovations table
  int _total = 0;
  int _approved = 0;
  int _pending = 0;
  int _rejected = 0;

  // From leaderboard
  double _myScore = 0;
  int _myRank = 0;
  List<Map<String, dynamic>> _deptBars = [];

  // Student personal history
  List<Map<String, dynamic>> _mySubmissions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uid = AuthService.currentUserId;
      final profile = uid != null ? await AuthService.getMyProfile() : null;

      // ── Status counts ────────────────────────────────────────────────────
      Map<String, int> counts = {};
      if (widget.role == 'admin') {
        counts = await InnovationService.fetchStatusCounts();
      } else if (widget.role == 'faculty' && profile?.department != null) {
        counts = await InnovationService.fetchStatusCounts(
          department: profile!.department,
        );
      } else if (widget.role == 'student' && uid != null) {
        final mine = await InnovationService.fetchMine(uid);
        for (final inn in mine) {
          counts[inn.status] = (counts[inn.status] ?? 0) + 1;
        }
        _mySubmissions = mine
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

      _total = counts.values.fold(0, (a, b) => a + b);
      _approved = counts['approved'] ?? 0;
      _pending = counts['pending'] ?? 0;
      _rejected = counts['rejected'] ?? 0;

      // ── My leaderboard entry ─────────────────────────────────────────────
      if (uid != null && widget.role != 'admin') {
        final entry = await LeaderboardService.fetchForUser(uid);
        _myScore = entry?.totalPoints ?? 0;
        _myRank = entry?.rank ?? 0;
      }

      // ── Dept aggregate bars ──────────────────────────────────────────────
      final deptSummary = await LeaderboardService.fetchDeptSummary();
      final colors = [
        AppTheme.primary,
        AppTheme.secondary,
        AppTheme.warning,
        AppTheme.accent,
        AppTheme.danger,
      ];
      final maxPts = deptSummary.isEmpty
          ? 1
          : (deptSummary.first['pts'] as int);
      _deptBars = deptSummary
          .take(5)
          .toList()
          .asMap()
          .entries
          .map(
            (e) => {
              'name': e.value['name'],
              'pts': e.value['pts'],
              'pct': maxPts > 0 ? (e.value['pts'] as int) / maxPts : 0.0,
              'color': colors[e.key % colors.length],
            },
          )
          .toList();

      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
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

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  // ── Build ─────────────────────────────────────────────────────────────────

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

  // ── KPI row ───────────────────────────────────────────────────────────────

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

  // ── Charts row ────────────────────────────────────────────────────────────

  Widget _buildChartsRow(BuildContext context) {
    final t = TC.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: trend chart placeholder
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
                      : widget.role == 'faculty'
                      ? 'Department Trend'
                      : 'Yearly Growth Trend',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: t.text,
                  ),
                ),
                Text(
                  widget.role == 'student'
                      ? 'Your personal performance over time'
                      : 'Performance metrics over last 5 years',
                  style: TextStyle(fontSize: 12, color: t.muted),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: t.bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.show_chart, size: 32, color: t.muted),
                          const SizedBox(height: 8),
                          Text(
                            'fl_chart integration coming soon',
                            style: TextStyle(color: t.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Right: dept bars + status donut
        Expanded(
          flex: 1,
          child: Column(
            children: [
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
                      widget.role == 'student'
                          ? 'Your Rank vs Others'
                          : 'Department Performance',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_deptBars.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            'No leaderboard data yet',
                            style: TextStyle(color: t.muted, fontSize: 12),
                          ),
                        ),
                      )
                    else
                      ..._deptBars.map(
                        (d) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      d['name'] as String,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: t.text,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '${d['pts']} pts',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: (d['pct'] as double).clamp(0.0, 1.0),
                                  backgroundColor: t.div,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    d['color'] as Color,
                                  ),
                                  minHeight: 6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Status breakdown with real numbers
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
                child: Row(
                  children: [
                    Expanded(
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
                          const SizedBox(height: 8),
                          _Legend(
                            color: AppTheme.accent,
                            label: 'Approved ($_approved)',
                          ),
                          _Legend(
                            color: AppTheme.warning,
                            label: 'Pending ($_pending)',
                          ),
                          _Legend(
                            color: AppTheme.danger,
                            label: 'Rejected ($_rejected)',
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.primary, width: 14),
                      ),
                      child: Center(
                        child: Text(
                          '$_total',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: t.text,
                          ),
                        ),
                      ),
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

  // ── Dept table (admin) ────────────────────────────────────────────────────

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
                  onPressed: () {},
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
          // Header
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
                    'TOTAL PTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'SHARE',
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
                  'No leaderboard data yet',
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

  // ── Personal stats (student) ──────────────────────────────────────────────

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
                    Expanded(
                      child: Text(
                        s['date'] as String,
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
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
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
}
