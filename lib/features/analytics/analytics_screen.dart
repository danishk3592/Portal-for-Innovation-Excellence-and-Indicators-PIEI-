import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class AnalyticsScreen extends StatefulWidget {
  final String role;
  const AnalyticsScreen({super.key, required this.role});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);

    return AppLayout(
      title: 'Analytics',
      role: widget.role,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKpiRow(context),
          const SizedBox(height: 24),
          _buildChartsRow(context),
          const SizedBox(height: 24),
          if (widget.role == 'admin') _buildComparativeTable(context),
          if (widget.role == 'student') _buildPersonalStats(context),
        ],
      ),
    );
  }

  Widget _buildKpiRow(BuildContext context) {
    final t = TC.of(context);

    final List<Map<String, dynamic>> kpis;

    if (widget.role == 'admin') {
      kpis = [
        {
          'label': 'Total Papers',
          'value': '2,845',
          'trend': '+12%',
          'color': AppTheme.primary,
          'icon': Icons.article_outlined,
        },
        {
          'label': 'Patents Filed',
          'value': '142',
          'trend': '+5%',
          'color': AppTheme.secondary,
          'icon': Icons.military_tech_outlined,
        },
        {
          'label': 'Grants Won',
          'value': '\$12.4M',
          'trend': '+8%',
          'color': AppTheme.warning,
          'icon': Icons.attach_money,
        },
        {
          'label': 'Startups',
          'value': '38',
          'trend': '+24%',
          'color': AppTheme.accent,
          'icon': Icons.rocket_launch_outlined,
        },
        {
          'label': 'Awards',
          'value': '85',
          'trend': '0%',
          'color': t.muted,
          'icon': Icons.emoji_events_outlined,
        },
        {
          'label': 'Innovation Score',
          'value': '94.2',
          'trend': '+3%',
          'color': AppTheme.primary,
          'icon': Icons.star_outline,
        },
      ];
    } else if (widget.role == 'faculty') {
      kpis = [
        {
          'label': 'My Papers',
          'value': '12',
          'trend': '+20%',
          'color': AppTheme.primary,
          'icon': Icons.article_outlined,
        },
        {
          'label': 'My Patents',
          'value': '3',
          'trend': '+100%',
          'color': AppTheme.secondary,
          'icon': Icons.military_tech_outlined,
        },
        {
          'label': 'Dept Submissions',
          'value': '142',
          'trend': '+8%',
          'color': AppTheme.warning,
          'icon': Icons.people_outline,
        },
        {
          'label': 'Pending Reviews',
          'value': '28',
          'trend': '-5%',
          'color': AppTheme.danger,
          'icon': Icons.hourglass_empty_outlined,
        },
      ];
    } else {
      kpis = [
        {
          'label': 'My Submissions',
          'value': '12',
          'trend': '+10%',
          'color': AppTheme.primary,
          'icon': Icons.upload_file_outlined,
        },
        {
          'label': 'Approved',
          'value': '8',
          'trend': '+5%',
          'color': AppTheme.accent,
          'icon': Icons.check_circle_outline,
        },
        {
          'label': 'My Score',
          'value': '850',
          'trend': '+15%',
          'color': AppTheme.secondary,
          'icon': Icons.star_outline,
        },
        {
          'label': 'Global Rank',
          'value': '#42',
          'trend': '+3',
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    k['icon'] as IconData,
                    color: k['color'] as Color,
                    size: 18,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      k['trend'] as String,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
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

  Widget _buildChartsRow(BuildContext context) {
    final t = TC.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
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
                      ],
                    ),
                    Row(
                      children: [
                        _Legend(color: AppTheme.primary, label: 'Papers'),
                        const SizedBox(width: 12),
                        _Legend(color: AppTheme.secondary, label: 'Patents'),
                        if (widget.role != 'student') ...[
                          const SizedBox(width: 12),
                          _Legend(color: AppTheme.accent, label: 'Grants'),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: t.bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'fl_chart — Line chart\n(coming soon)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: t.muted, fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        if (widget.role != 'student')
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              'View All',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._getDeptData().map(
                      (d) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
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
                                  '${((d['pct'] as double) * 100).toInt()}%',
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
                                value: d['pct'] as double,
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
                            'Distribution Type',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: t.text,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _Legend(
                            color: AppTheme.primary,
                            label: 'Papers (45%)',
                          ),
                          _Legend(
                            color: AppTheme.secondary,
                            label: 'Patents (25%)',
                          ),
                          _Legend(
                            color: AppTheme.accent,
                            label: 'Grants (20%)',
                          ),
                          _Legend(
                            color: AppTheme.warning,
                            label: 'Startups (10%)',
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.primary, width: 16),
                      ),
                      child: Center(
                        child: Text(
                          '3,110',
                          style: TextStyle(
                            fontSize: 9,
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

  List<Map<String, dynamic>> _getDeptData() {
    if (widget.role == 'student') {
      return [
        {'name': 'Your Score', 'pct': 0.85, 'color': AppTheme.primary},
        {'name': 'Class Average', 'pct': 0.62, 'color': AppTheme.secondary},
        {'name': 'Top Student', 'pct': 0.98, 'color': AppTheme.accent},
      ];
    }
    return [
      {'name': 'Engineering', 'pct': 0.92, 'color': AppTheme.primary},
      {'name': 'Science', 'pct': 0.85, 'color': AppTheme.secondary},
      {'name': 'Business', 'pct': 0.64, 'color': AppTheme.warning},
      {'name': 'Arts', 'pct': 0.45, 'color': AppTheme.accent},
      {'name': 'Medicine', 'pct': 0.78, 'color': AppTheme.danger},
    ];
  }

  Widget _buildComparativeTable(BuildContext context) {
    final t = TC.of(context);

    final departments = [
      {
        'dept': 'Computer Science & Eng.',
        'papers': '432',
        'patents': '24',
        'grants': '\$4.2M',
        'startups': '12',
        'growth': '+18.5%',
        'positive': true,
      },
      {
        'dept': 'Biomedical Sciences',
        'papers': '385',
        'patents': '31',
        'grants': '\$6.8M',
        'startups': '8',
        'growth': '+12.2%',
        'positive': true,
      },
      {
        'dept': 'Mechanical Engineering',
        'papers': '210',
        'patents': '18',
        'grants': '\$2.1M',
        'startups': '5',
        'growth': '+4.1%',
        'positive': true,
      },
      {
        'dept': 'Business Administration',
        'papers': '145',
        'patents': '2',
        'grants': '\$0.9M',
        'startups': '15',
        'growth': '+9.3%',
        'positive': true,
      },
      {
        'dept': 'Physics & Astronomy',
        'papers': '198',
        'patents': '5',
        'grants': '\$3.5M',
        'startups': '1',
        'growth': '-1.2%',
        'positive': false,
      },
    ];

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
                  'Comparative Department Analysis',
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
                    'PAPERS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'PATENTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'GRANTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'STARTUPS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'GROWTH',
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
          ...departments.map(
            (d) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.div, width: 0.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      d['dept'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: t.text,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d['papers'] as String,
                      style: TextStyle(fontSize: 13, color: t.text),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d['patents'] as String,
                      style: TextStyle(fontSize: 13, color: t.text),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d['grants'] as String,
                      style: TextStyle(fontSize: 13, color: t.text),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d['startups'] as String,
                      style: TextStyle(fontSize: 13, color: t.text),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d['growth'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: (d['positive'] as bool)
                            ? AppTheme.accent
                            : AppTheme.danger,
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
              'Showing 5 of 12 departments',
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ),
        ],
      ),
    );
  }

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
          ...[
            {
              'title': 'AI-Driven Waste Management',
              'type': 'Project',
              'date': 'Oct 24, 2023',
              'status': 'Approved',
              'score': '92',
            },
            {
              'title': 'Sustainable Energy Paper',
              'type': 'Paper',
              'date': 'Oct 20, 2023',
              'status': 'Pending',
              'score': '-',
            },
            {
              'title': 'Neural Network Algorithm',
              'type': 'Patent',
              'date': 'Oct 15, 2023',
              'status': 'Rejected',
              'score': '-',
            },
          ].map((s) {
            final status = s['status']!;
            final statusColor = status == 'Approved'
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
                      s['title']!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: t.text,
                      ),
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
                        s['type']!,
                        style: TextStyle(fontSize: 11, color: t.primary),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      s['date']!,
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
                  SizedBox(
                    width: 60,
                    child: Text(
                      s['score']!,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: t.text,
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
    return Row(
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
    );
  }
}
