import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class LeaderboardScreen extends StatelessWidget {
  final String role;
  const LeaderboardScreen({super.key, required this.role});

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

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Leaderboard',
      role: role,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              children: [
                _buildPodium(),
                const SizedBox(height: 24),
                _buildFullRanking(),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 260,
            child: Column(
              children: [
                _buildDeptPerformance(),
                const SizedBox(height: 16),
                _buildAnnualExcellence(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd place
          _PodiumCard(
            person: _leaders[1],
            rank: 2,
            height: 140,
            color: const Color(0xFFC0C0C0),
          ),
          const SizedBox(width: 16),
          // 1st place
          _PodiumCard(
            person: _leaders[0],
            rank: 1,
            height: 180,
            color: const Color(0xFFFFD700),
          ),
          const SizedBox(width: 16),
          // 3rd place
          _PodiumCard(
            person: _leaders[2],
            rank: 3,
            height: 120,
            color: const Color(0xFFCD7F32),
          ),
        ],
      ),
    );
  }

  Widget _buildFullRanking() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text(
                  'Full Ranking',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search innovators...',
                      hintStyle: const TextStyle(fontSize: 12),
                      prefixIcon: const Icon(Icons.search, size: 16),
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Header
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Text(
                    'RANK',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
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
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'ROLE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'METRICS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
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
                      color: AppTheme.muted,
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
                      color: AppTheme.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ..._leaders.asMap().entries.map(
            (e) => _RankRow(rank: e.key + 1, person: e.value),
          ),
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

  Widget _buildDeptPerformance() {
    final depts = [
      {'name': 'Research & Dev.', 'pts': 4820, 'color': AppTheme.primary},
      {'name': 'Engineering', 'pts': 4150, 'color': AppTheme.secondary},
      {'name': 'Product Design', 'pts': 3200, 'color': AppTheme.accent},
      {'name': 'Marketing Ops', 'pts': 1100, 'color': AppTheme.warning},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bar_chart, size: 16, color: AppTheme.primary),
              SizedBox(width: 6),
              Text(
                'Dept. Performance',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...depts.map(
            (d) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              d['name'] as String,
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              '${d['pts']} pts',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (d['pts'] as int) / 5000,
                            backgroundColor: AppTheme.divider,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              d['color'] as Color,
                            ),
                            minHeight: 6,
                          ),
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

  Widget _buildAnnualExcellence() {
    final awards = [
      {'label': 'Top Researcher', 'name': 'Michael Roberts'},
      {'label': 'Best Innovation', 'name': 'Elena Kostic'},
      {'label': 'Highest Grant', 'name': 'Robert Downey Jr'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Annual Excellence',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 12),
          ...awards.map(
            (a) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a['label']!.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    a['name']!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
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

class _PodiumCard extends StatelessWidget {
  final Map<String, dynamic> person;
  final int rank;
  final double height;
  final Color color;
  const _PodiumCard({
    required this.person,
    required this.rank,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Icon(Icons.emoji_events, color: color, size: rank == 1 ? 32 : 24),
        const SizedBox(height: 8),
        CircleAvatar(
          radius: rank == 1 ? 32 : 24,
          backgroundColor: AppTheme.primary.withOpacity(0.15),
          child: Text(
            person['name'].toString()[0],
            style: TextStyle(
              fontSize: rank == 1 ? 24 : 18,
              color: AppTheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          person['name'] as String,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: rank == 1 ? 14 : 12,
          ),
        ),
        Text(
          person['dept'] as String,
          style: const TextStyle(fontSize: 11, color: AppTheme.muted),
        ),
        const SizedBox(height: 4),
        Text(
          '${person['score']}',
          style: TextStyle(
            fontSize: rank == 1 ? 22 : 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  final int rank;
  final Map<String, dynamic> person;
  const _RankRow({required this.rank, required this.person});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.divider, width: 0.5)),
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
                color: rank <= 3 ? AppTheme.primary : AppTheme.muted,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppTheme.primary.withOpacity(0.15),
                  child: Text(
                    person['name'].toString()[0],
                    style: TextStyle(color: AppTheme.primary, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person['name'] as String,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      person['dept'] as String,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.muted,
                      ),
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
                style: TextStyle(fontSize: 11, color: AppTheme.secondary),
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
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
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
                      style: TextStyle(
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

class _MetricIcon extends StatelessWidget {
  final IconData icon;
  final String value;
  const _MetricIcon({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Row(
        children: [
          Icon(icon, size: 12, color: AppTheme.muted),
          Text(value, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}
