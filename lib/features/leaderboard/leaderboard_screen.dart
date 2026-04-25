import 'package:flutter/material.dart';
import 'package:innovation/app.dart';
import '../../core/constants/app_theme.dart';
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

  String get currentUserName {
    if (widget.role == 'faculty') return 'John Doe';
    if (widget.role == 'student') return 'Michael Roberts';
    return '';
  }

  final List<Map<String, dynamic>> _leaders = const [
    {
      'name': 'Dr. Alice Smith',
      'dept': 'R&D',
      'role': 'Scientist',
      'score': 985,
      'papers': 12,
      'patents': 4,
      'grants': 2,
      'badge': 'Top Innovator',
    },
    {
      'name': 'John Doe',
      'dept': 'Engineering',
      'role': 'Architect',
      'score': 942,
      'papers': 8,
      'patents': 6,
      'grants': 1,
      'badge': 'Patent Expert',
    },
    {
      'name': 'Sarah Chen',
      'dept': 'Product',
      'role': 'Designer',
      'score': 910,
      'papers': 5,
      'patents': 2,
      'grants': 4,
      'badge': 'Grant Master',
    },
    {
      'name': 'Michael Roberts',
      'dept': 'CS',
      'role': 'Researcher',
      'score': 875,
      'papers': 10,
      'patents': 1,
      'grants': 3,
      'badge': '',
    },
    {
      'name': 'Elena Kostic',
      'dept': 'Medicine',
      'role': 'Scientist',
      'score': 860,
      'papers': 7,
      'patents': 3,
      'grants': 2,
      'badge': '',
    },
  ];

  List<Map<String, dynamic>> get _filteredLeaders {
    if (_searchQuery.isEmpty) return _leaders;
    final q = _searchQuery.toLowerCase();
    return _leaders.where((l) {
      return (l['name'] as String).toLowerCase().contains(q) ||
          (l['dept'] as String).toLowerCase().contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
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
                _buildPodium(context),
                const SizedBox(height: 24),
                _buildFullRanking(context),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 260,
            child: Column(
              children: [
                if (widget.role != 'admin') _buildMyPosition(context),
                if (widget.role != 'admin') const SizedBox(height: 16),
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
    final myIndex = _leaders.indexWhere((l) => l['name'] == currentUserName);
    if (myIndex == -1) return const SizedBox();
    final me = _leaders[myIndex];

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
                '#${myIndex + 1}',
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
                    me['name'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    me['dept'] as String,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                '${me['score']} pts',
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
            person: _leaders[1],
            rank: 2,
            color: const Color(0xFFC0C0C0),
            isCurrentUser: _leaders[1]['name'] == currentUserName,
          ),
          const SizedBox(width: 16),
          _PodiumCard(
            person: _leaders[0],
            rank: 1,
            color: const Color(0xFFFFD700),
            isCurrentUser: _leaders[0]['name'] == currentUserName,
          ),
          const SizedBox(width: 16),
          _PodiumCard(
            person: _leaders[2],
            rank: 3,
            color: const Color(0xFFCD7F32),
            isCurrentUser: _leaders[2]['name'] == currentUserName,
          ),
        ],
      ),
    );
  }

  Widget _buildFullRanking(BuildContext context) {
    final t = TC.of(context);
    final filtered = _filteredLeaders;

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
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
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
              ],
            ),
          ),
          Divider(height: 1, color: t.div),
          // Column headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Text(
                    'RANK',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'INNOVATOR',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'ROLE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'METRICS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    'SCORE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    'BADGE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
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
                    'No results for "$_searchQuery"',
                    style: TextStyle(color: t.muted, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            ...filtered.map((person) {
              final originalRank =
                  _leaders.indexWhere((l) => l['name'] == person['name']) + 1;
              return _RankRow(
                rank: originalRank,
                person: person,
                isCurrentUser: person['name'] == currentUserName,
              );
            }),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextButton(
              onPressed: () {},
              child: const Text('View All 124 Innovators'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeptPerformance(BuildContext context) {
    final t = TC.of(context);
    final depts = [
      {'name': 'Research & Dev.', 'pts': 4820, 'color': t.primary},
      {'name': 'Engineering', 'pts': 4150, 'color': AppTheme.secondary},
      {'name': 'Product Design', 'pts': 3200, 'color': AppTheme.accent},
      {'name': 'Marketing Ops', 'pts': 1100, 'color': AppTheme.warning},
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
          ...depts.map(
            (d) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        d['name'] as String,
                        style: TextStyle(fontSize: 12, color: t.text),
                      ),
                      Text(
                        '${d['pts']} pts',
                        style: TextStyle(fontSize: 11, color: t.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (d['pts'] as int) / 5000,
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
    );
  }

  Widget _buildAnnualExcellence(BuildContext context) {
    final t = TC.of(context);
    final awards = [
      {'label': 'Top Researcher', 'name': 'Michael Roberts'},
      {'label': 'Best Innovation', 'name': 'Elena Kostic'},
      {'label': 'Highest Grant', 'name': 'Dr. Alice Smith'},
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
          Text(
            'Annual Excellence',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: t.text,
            ),
          ),
          const SizedBox(height: 12),
          ...awards.map(
            (a) => Container(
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
                    a['label']!.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      color: t.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    a['name']!,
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
                      onPressed: () {},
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
}

// ── _PodiumCard ───────────────────────────────────────────────────────────────

class _PodiumCard extends StatelessWidget {
  final Map<String, dynamic> person;
  final int rank;
  final Color color;
  final bool isCurrentUser;

  const _PodiumCard({
    required this.person,
    required this.rank,
    required this.color,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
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
            person['name'].toString()[0],
            style: TextStyle(
              fontSize: rank == 1 ? 24 : 18,
              color: isCurrentUser ? AppTheme.accent : t.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          person['name'] as String,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: rank == 1 ? 14 : 12,
            color: t.text,
          ),
        ),
        Text(
          person['dept'] as String,
          style: TextStyle(fontSize: 11, color: t.muted),
        ),
        const SizedBox(height: 4),
        Text(
          '${person['score']}',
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
  final Map<String, dynamic> person;
  final bool isCurrentUser;

  const _RankRow({
    required this.rank,
    required this.person,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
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
                    person['name'].toString()[0],
                    style: TextStyle(
                      color: isCurrentUser ? AppTheme.accent : t.primary,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          person['name'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: t.text,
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
                      person['dept'] as String,
                      style: TextStyle(fontSize: 11, color: t.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                person['role'] as String,
                style: const TextStyle(fontSize: 11, color: AppTheme.secondary),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _MetricIcon(
                  icon: Icons.article_outlined,
                  value: '${person['papers']}',
                ),
                _MetricIcon(
                  icon: Icons.military_tech_outlined,
                  value: '${person['patents']}',
                ),
                _MetricIcon(
                  icon: Icons.attach_money,
                  value: '${person['grants']}',
                ),
              ],
            ),
          ),
          SizedBox(
            width: 60,
            child: Text(
              '${person['score']}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: t.text,
              ),
            ),
          ),
          SizedBox(
            width: 80,
            child: (person['badge'] as String).isNotEmpty
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.warning.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      person['badge'] as String,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppTheme.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }
}

// ── _MetricIcon ───────────────────────────────────────────────────────────────

class _MetricIcon extends StatelessWidget {
  final IconData icon;
  final String value;
  const _MetricIcon({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Row(
        children: [
          Icon(icon, size: 12, color: t.muted),
          Text(value, style: TextStyle(fontSize: 11, color: t.text)),
        ],
      ),
    );
  }
}
