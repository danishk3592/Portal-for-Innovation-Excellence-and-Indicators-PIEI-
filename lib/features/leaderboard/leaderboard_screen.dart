import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/leaderboard_service.dart';
import '../../widgets/common/app_layout.dart';

class LeaderboardScreen extends StatefulWidget {
  final String role;
  const LeaderboardScreen({super.key, required this.role});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<LeaderboardEntry> _allEntries = [];
  List<Map<String, dynamic>> _deptSummary = [];
  LeaderboardEntry? _myEntry;
  Map<String, dynamic>? _myBreakdown;

  bool _loading = true;
  String? _error;

  // Touched bar index for fl_chart tooltip
  int _touchedBarIndex = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uid = AuthService.currentUserId;
      _allEntries = await LeaderboardService.fetchAll();
      _deptSummary = await LeaderboardService.fetchDeptSummary();
      if (uid != null && widget.role != 'admin') {
        _myEntry = await LeaderboardService.fetchForUser(uid);
        _myBreakdown = await LeaderboardService.fetchScoreBreakdown(uid);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<LeaderboardEntry> get _filtered {
    if (_searchQuery.isEmpty) return _allEntries;
    final q = _searchQuery.toLowerCase();
    return _allEntries
        .where(
          (e) =>
              (e.fullName ?? '').toLowerCase().contains(q) ||
              (e.department ?? '').toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);

    if (_loading) {
      return AppLayout(
        title: 'Leaderboard',
        role: widget.role,
        child: Center(child: CircularProgressIndicator(color: t.primary)),
      );
    }
    if (_error != null) {
      return AppLayout(
        title: 'Leaderboard',
        role: widget.role,
        child: _buildError(context),
      );
    }

    return AppLayout(
      title: 'Leaderboard',
      role: widget.role,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Left column ──────────────────────────────────────
          Expanded(
            flex: 2,
            child: Column(
              children: [
                if (_allEntries.length >= 3) _buildPodium(context),
                if (_allEntries.length >= 3) const SizedBox(height: 24),
                _buildFullRanking(context),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // ── Right column ─────────────────────────────────────
          SizedBox(
            width: 280,
            child: Column(
              children: [
                if (widget.role != 'admin' && _myEntry != null) ...[
                  _buildMyPosition(context),
                  const SizedBox(height: 16),
                ],
                // Score breakdown chart — only for non-admin
                if (widget.role != 'admin' &&
                    _myBreakdown != null &&
                    (_myBreakdown!['byType'] as Map).isNotEmpty) ...[
                  _buildScoreBreakdownChart(context),
                  const SizedBox(height: 16),
                ],
                _buildScoringGuide(context),
                const SizedBox(height: 16),
                _buildDeptPerformance(context),
                const SizedBox(height: 16),
                _buildAnnualExcellence(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── My Position ───────────────────────────────────────────────────────────

  Widget _buildMyPosition(BuildContext context) {
    final t = TC.of(context);
    final me = _myEntry!;
    final rank =
        me.rank ??
        (_allEntries.indexWhere((e) => e.userUuid == me.userUuid) + 1);
    final breakdown = _myBreakdown;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [t.primary, AppTheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person_outline, color: Colors.white70, size: 14),
              SizedBox(width: 6),
              Text(
                'Your Position',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '#$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      me.fullName ?? 'You',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      me.department ?? '',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${me.totalPoints.toInt()} pts',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  if (breakdown != null)
                    Text(
                      '${breakdown['approved']} approved',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Score Breakdown Bar Chart (fl_chart) ──────────────────────────────────

  Widget _buildScoreBreakdownChart(BuildContext context) {
    final t = TC.of(context);
    final byType = Map<String, int>.from(_myBreakdown!['byType'] as Map);

    // Build bar chart data
    final labels = byType.keys.toList();
    final values = byType.values.toList();
    final maxVal = values.isEmpty ? 10 : values.reduce((a, b) => a > b ? a : b);

    final barColors = [
      t.primary,
      AppTheme.secondary,
      AppTheme.accent,
      AppTheme.warning,
      AppTheme.danger,
      const Color(0xFF8B5CF6),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.bar_chart_outlined, size: 16, color: t.primary),
              const SizedBox(width: 6),
              Text(
                'Your Score Breakdown',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: t.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Points earned by innovation type',
            style: TextStyle(fontSize: 11, color: t.muted),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: BarChart(
              BarChartData(
                maxY: maxVal.toDouble() * 1.3,
                barTouchData: BarTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (response?.spot != null &&
                          event is! FlTapUpEvent &&
                          event is! FlPanEndEvent) {
                        _touchedBarIndex = response!.spot!.touchedBarGroupIndex;
                      } else {
                        _touchedBarIndex = -1;
                      }
                    });
                  },
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => t.card,
                    tooltipBorder: BorderSide(color: t.div),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${labels[groupIndex]}\n',
                        TextStyle(
                          color: t.text,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                        children: [
                          TextSpan(
                            text: '${rod.toY.toInt()} pts',
                            style: TextStyle(
                              color: barColors[groupIndex % barColors.length],
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= labels.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            labels[i].length > 7
                                ? '${labels[i].substring(0, 6)}.'
                                : labels[i],
                            style: TextStyle(fontSize: 9, color: t.muted),
                          ),
                        );
                      },
                      reservedSize: 24,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: TextStyle(fontSize: 9, color: t.muted),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: t.div, strokeWidth: 0.5),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(labels.length, (i) {
                  final isTouched = i == _touchedBarIndex;
                  final color = barColors[i % barColors.length];
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: values[i].toDouble(),
                        color: isTouched ? color : color.withOpacity(0.75),
                        width: 22,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxVal.toDouble() * 1.3,
                          color: t.div.withOpacity(0.3),
                        ),
                      ),
                    ],
                    showingTooltipIndicators: isTouched ? [0] : [],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Scoring Guide ─────────────────────────────────────────────────────────

  Widget _buildScoringGuide(BuildContext context) {
    final t = TC.of(context);
    final rules = [
      {'type': 'Startup', 'pts': '60', 'color': AppTheme.accent},
      {'type': 'Patent', 'pts': '55', 'color': AppTheme.secondary},
      {'type': 'Grant', 'pts': '50', 'color': AppTheme.warning},
      {'type': 'Product', 'pts': '45', 'color': t.primary},
      {'type': 'Research', 'pts': '40', 'color': AppTheme.primary},
      {'type': 'Service', 'pts': '35', 'color': AppTheme.muted},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.info_outline, size: 14, color: t.primary),
              const SizedBox(width: 6),
              Text(
                'Scoring Guide',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: t.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '+1pt per \$1,000 funding (max 100)',
            style: TextStyle(fontSize: 10, color: t.muted),
          ),
          const SizedBox(height: 12),
          ...rules.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: r['color'] as Color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      r['type'] as String,
                      style: TextStyle(fontSize: 12, color: t.text),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: (r['color'] as Color).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${r['pts']} pts',
                      style: TextStyle(
                        fontSize: 11,
                        color: r['color'] as Color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 16, color: t.div),
          Row(
            children: [
              Icon(Icons.hourglass_empty_outlined, size: 12, color: t.muted),
              const SizedBox(width: 6),
              Text(
                'Pending submission',
                style: TextStyle(fontSize: 11, color: t.muted),
              ),
              const Spacer(),
              Text(
                '5 pts',
                style: TextStyle(
                  fontSize: 11,
                  color: t.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Podium ────────────────────────────────────────────────────────────────

  Widget _buildPodium(BuildContext context) {
    final t = TC.of(context);
    final top = _allEntries.take(3).toList();
    final myUuid = AuthService.currentUserId;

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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Top Innovators',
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
                  color: AppTheme.warning.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.emoji_events, color: AppTheme.warning, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Hall of Fame',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _PodiumCard(
                entry: top[1],
                rank: 2,
                color: const Color(0xFFC0C0C0),
                isCurrentUser: top[1].userUuid == myUuid,
              ),
              const SizedBox(width: 16),
              _PodiumCard(
                entry: top[0],
                rank: 1,
                color: const Color(0xFFFFD700),
                isCurrentUser: top[0].userUuid == myUuid,
              ),
              const SizedBox(width: 16),
              _PodiumCard(
                entry: top[2],
                rank: 3,
                color: const Color(0xFFCD7F32),
                isCurrentUser: top[2].userUuid == myUuid,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Full Ranking Table ────────────────────────────────────────────────────

  Widget _buildFullRanking(BuildContext context) {
    final t = TC.of(context);
    final filtered = _filtered;
    final myUuid = AuthService.currentUserId;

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
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  'Full Ranking',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: t.text,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(fontSize: 13, color: t.text),
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search by name or department...',
                      hintStyle: TextStyle(fontSize: 12, color: t.muted),
                      prefixIcon: Icon(Icons.search, size: 16, color: t.muted),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, size: 16, color: t.muted),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: t.div),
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
                  onPressed: _load,
                  tooltip: 'Refresh',
                ),
              ],
            ),
          ),
          Divider(height: 1, color: t.div),
          // Headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                SizedBox(width: 46, child: _hdr('RANK', t)),
                Expanded(flex: 3, child: _hdr('INNOVATOR', t)),
                Expanded(flex: 2, child: _hdr('DEPARTMENT', t)),
                Expanded(child: _hdr('ROLE', t)),
                SizedBox(width: 90, child: _hdr('SCORE', t)),
              ],
            ),
          ),
          Divider(height: 1, color: t.div),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 36, color: t.muted),
                  const SizedBox(height: 10),
                  Text(
                    _searchQuery.isEmpty
                        ? 'No leaderboard data yet.\nSubmit and get innovations approved to appear here.'
                        : 'No results for "$_searchQuery"',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: t.muted, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            ...filtered.asMap().entries.map(
              (e) => _RankRow(
                rank: e.value.rank ?? (e.key + 1),
                entry: e.value,
                isCurrentUser: e.value.userUuid == myUuid,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              '${_allEntries.length} participants',
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
        ],
      ),
    );
  }

  // ── Dept Performance (horizontal bar chart) ───────────────────────────────

  Widget _buildDeptPerformance(BuildContext context) {
    final t = TC.of(context);
    final colors = [
      t.primary,
      AppTheme.secondary,
      AppTheme.accent,
      AppTheme.warning,
      AppTheme.danger,
    ];
    final maxPts = _deptSummary.isEmpty
        ? 1
        : (_deptSummary.first['pts'] as int).clamp(1, 999999);

    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.bar_chart, size: 16, color: t.primary),
              const SizedBox(width: 6),
              Text(
                'Dept. Performance',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: t.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_deptSummary.isEmpty)
            Text('No data yet', style: TextStyle(color: t.muted, fontSize: 12))
          else
            ..._deptSummary.take(5).toList().asMap().entries.map((e) {
              final pts = e.value['pts'] as int;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.value['name'] as String,
                          style: TextStyle(fontSize: 12, color: t.text),
                        ),
                        Text(
                          '$pts pts',
                          style: TextStyle(
                            fontSize: 11,
                            color: t.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pts / maxPts,
                        backgroundColor: t.div,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors[e.key % colors.length],
                        ),
                        minHeight: 7,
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

  // ── Annual Excellence ─────────────────────────────────────────────────────

  Widget _buildAnnualExcellence(BuildContext context) {
    final t = TC.of(context);
    final top3 = _allEntries.take(3).toList();
    final labels = ['Top Innovator', 'Rising Star', 'Best Grant'];
    final icons = [
      Icons.emoji_events,
      Icons.trending_up,
      Icons.monetization_on_outlined,
    ];
    final colors = [AppTheme.warning, AppTheme.secondary, AppTheme.accent];

    return Container(
      padding: const EdgeInsets.all(16),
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
            'Annual Excellence',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: t.text,
            ),
          ),
          const SizedBox(height: 12),
          if (top3.isEmpty)
            Text('No data yet', style: TextStyle(color: t.muted, fontSize: 12))
          else
            ...top3.asMap().entries.map(
              (e) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors[e.key].withOpacity(0.07),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors[e.key].withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(icons[e.key], color: colors[e.key], size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            labels[e.key].toUpperCase(),
                            style: TextStyle(
                              fontSize: 9,
                              color: colors[e.key],
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e.value.fullName ?? 'Unknown',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: t.text,
                            ),
                          ),
                          Text(
                            '${e.value.totalPoints.toInt()} pts · ${e.value.department ?? ''}',
                            style: TextStyle(fontSize: 10, color: t.muted),
                          ),
                        ],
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

  Widget _buildError(BuildContext context) {
    final t = TC.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 40, color: AppTheme.danger),
          const SizedBox(height: 12),
          Text(
            'Failed to load leaderboard',
            style: TextStyle(fontWeight: FontWeight.bold, color: t.text),
          ),
          const SizedBox(height: 6),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.danger, fontSize: 12),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _hdr(String label, TC t) => Text(
    label,
    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: t.muted),
  );
}

// ── _PodiumCard ───────────────────────────────────────────────────────────────

class _PodiumCard extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final Color color;
  final bool isCurrentUser;

  const _PodiumCard({
    required this.entry,
    required this.rank,
    required this.color,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    final name = entry.fullName ?? '?';

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isCurrentUser)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.accent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'YOU',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        const SizedBox(height: 4),
        Icon(Icons.emoji_events, color: color, size: rank == 1 ? 34 : 26),
        const SizedBox(height: 8),
        CircleAvatar(
          radius: rank == 1 ? 34 : 26,
          backgroundColor: isCurrentUser
              ? AppTheme.accent.withOpacity(0.2)
              : t.primary.withOpacity(0.15),
          child: Text(
            name[0].toUpperCase(),
            style: TextStyle(
              fontSize: rank == 1 ? 26 : 20,
              color: isCurrentUser ? AppTheme.accent : t.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: rank == 1 ? 14 : 12,
            color: t.text,
          ),
        ),
        Text(
          entry.department ?? '',
          style: TextStyle(fontSize: 10, color: t.muted),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${entry.totalPoints.toInt()} pts',
            style: TextStyle(
              fontSize: rank == 1 ? 15 : 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

// ── _RankRow ──────────────────────────────────────────────────────────────────

class _RankRow extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;
  final bool isCurrentUser;

  const _RankRow({
    required this.rank,
    required this.entry,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    final name = entry.fullName ?? 'Unknown';
    final roleColor = entry.role == 'faculty'
        ? AppTheme.secondary
        : AppTheme.accent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrentUser ? t.primary.withOpacity(0.07) : Colors.transparent,
        border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
      ),
      child: Row(
        children: [
          // Rank badge
          SizedBox(
            width: 46,
            child: rank <= 3
                ? Icon(
                    Icons.emoji_events,
                    size: 20,
                    color: rank == 1
                        ? const Color(0xFFFFD700)
                        : rank == 2
                        ? const Color(0xFFC0C0C0)
                        : const Color(0xFFCD7F32),
                  )
                : Text(
                    '#$rank',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: t.muted,
                    ),
                  ),
          ),
          // Avatar + name
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: isCurrentUser
                      ? AppTheme.accent.withOpacity(0.2)
                      : t.primary.withOpacity(0.15),
                  child: Text(
                    name[0].toUpperCase(),
                    style: TextStyle(
                      color: isCurrentUser ? AppTheme.accent : t.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: t.text,
                              ),
                            ),
                          ),
                          if (isCurrentUser) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.accent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'YOU',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Department
          Expanded(
            flex: 2,
            child: Text(
              entry.department ?? '',
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
          // Role chip
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: roleColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                entry.role == 'faculty' ? 'Faculty' : 'Student',
                style: TextStyle(
                  fontSize: 10,
                  color: roleColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          // Score
          SizedBox(
            width: 90,
            child: Text(
              '${entry.totalPoints.toInt()} pts',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: entry.totalPoints > 0 ? t.primary : t.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
