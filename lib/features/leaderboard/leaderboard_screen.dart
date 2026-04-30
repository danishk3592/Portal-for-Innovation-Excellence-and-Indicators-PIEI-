import 'package:flutter/material.dart';
import '../../app.dart';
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
  bool _loading = true;
  String? _error;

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
          SizedBox(
            width: 260,
            child: Column(
              children: [
                if (widget.role != 'admin' && _myEntry != null) ...[
                  _buildMyPosition(context),
                  const SizedBox(height: 16),
                ],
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

  Widget _buildMyPosition(BuildContext context) {
    final t = TC.of(context);
    final me = _myEntry!;
    final rank =
        me.rank ??
        (_allEntries.indexWhere((e) => e.userUuid == me.userUuid) + 1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [t.primary, AppTheme.secondary]),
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
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '#$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              Column(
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
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                '${me.totalPoints.toInt()} pts',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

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
      child: Row(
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
    );
  }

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
                      hintText: 'Search innovators...',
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
          // Column headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                SizedBox(width: 40, child: _hdr('RANK', t)),
                Expanded(flex: 2, child: _hdr('INNOVATOR', t)),
                Expanded(child: _hdr('DEPT', t)),
                SizedBox(width: 90, child: _hdr('SCORE', t)),
              ],
            ),
          ),
          Divider(height: 1, color: t.div),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 32, color: t.muted),
                  const SizedBox(height: 8),
                  Text(
                    _searchQuery.isEmpty
                        ? 'No leaderboard data yet.\nAdd innovations to see rankings.'
                        : 'No results for "$_searchQuery"',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: t.muted, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            ...filtered.asMap().entries.map((e) {
              final rank = e.value.rank ?? (e.key + 1);
              return _RankRow(
                rank: rank,
                entry: e.value,
                isCurrentUser: e.value.userUuid == myUuid,
              );
            }),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${_allEntries.length} innovators total',
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
        ],
      ),
    );
  }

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
                          style: TextStyle(fontSize: 11, color: t.muted),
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
                        minHeight: 6,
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

  Widget _buildAnnualExcellence(BuildContext context) {
    final t = TC.of(context);
    final top3 = _allEntries.take(3).toList();
    final labels = ['Top Researcher', 'Best Innovation', 'Highest Grant'];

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
                  color: t.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      labels[e.key].toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        color: t.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.value.fullName ?? 'Unknown',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Certificate download requires storage setup',
                                ),
                              ),
                            ),
                        icon: const Icon(Icons.download, size: 12),
                        label: const Text(
                          'Download PDF Certificate',
                          style: TextStyle(fontSize: 11),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                        ),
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
        Icon(Icons.emoji_events, color: color, size: rank == 1 ? 32 : 24),
        const SizedBox(height: 8),
        CircleAvatar(
          radius: rank == 1 ? 32 : 24,
          backgroundColor: isCurrentUser
              ? AppTheme.accent.withOpacity(0.2)
              : t.primary.withOpacity(0.15),
          child: Text(
            name[0].toUpperCase(),
            style: TextStyle(
              fontSize: rank == 1 ? 24 : 18,
              color: isCurrentUser ? AppTheme.accent : t.primary,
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
          style: TextStyle(fontSize: 11, color: t.muted),
        ),
        const SizedBox(height: 4),
        Text(
          '${entry.totalPoints.toInt()}',
          style: TextStyle(
            fontSize: rank == 1 ? 22 : 18,
            fontWeight: FontWeight.bold,
            color: t.primary,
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrentUser ? t.primary.withOpacity(0.07) : Colors.transparent,
        border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              '#$rank',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: rank <= 3 ? t.primary : t.muted,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: isCurrentUser
                      ? AppTheme.accent.withOpacity(0.2)
                      : t.primary.withOpacity(0.15),
                  child: Text(
                    name[0].toUpperCase(),
                    style: TextStyle(
                      color: isCurrentUser ? AppTheme.accent : t.primary,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                                fontWeight: FontWeight.w500,
                                color: t.text,
                              ),
                            ),
                          ),
                          if (isCurrentUser) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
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
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        entry.department ?? '',
                        style: TextStyle(fontSize: 11, color: t.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              entry.department ?? '',
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
          SizedBox(
            width: 90,
            child: Text(
              '${entry.totalPoints.toInt()} pts',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: t.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
