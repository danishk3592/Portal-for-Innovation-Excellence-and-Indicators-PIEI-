import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class AnalyticsScreen extends StatelessWidget {
  final String role;
  const AnalyticsScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Analytics',
      role: role,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKpiRow(),
          const SizedBox(height: 24),
          _buildChartsRow(),
          const SizedBox(height: 24),
          _buildComparativeTable(),
        ],
      ),
    );
  }

  Widget _buildKpiRow() {
    final kpis = [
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
        'color': AppTheme.muted,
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

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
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
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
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
                      style: TextStyle(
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
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                k['label'] as String,
                style: const TextStyle(fontSize: 10, color: AppTheme.muted),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChartsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Yearly trend chart placeholder
        Expanded(
          flex: 2,
          child: Container(
            height: 300,
            padding: const EdgeInsets.all(20),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Yearly Growth Trend',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Performance metrics over last 5 years',
                          style: TextStyle(fontSize: 12, color: AppTheme.muted),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _Legend(color: AppTheme.primary, label: 'Papers'),
                        const SizedBox(width: 12),
                        _Legend(color: AppTheme.secondary, label: 'Patents'),
                        const SizedBox(width: 12),
                        _Legend(color: AppTheme.accent, label: 'Grants'),
                        const SizedBox(width: 12),
                        _Legend(color: AppTheme.warning, label: 'Startups'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'fl_chart — Line chart\n(coming soon)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.muted, fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Right column — dept performance + distribution
        Expanded(
          flex: 1,
          child: Column(
            children: [
              // Dept performance
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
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
                        const Text(
                          'Department Performance',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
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
                    ...[
                      {
                        'name': 'Engineering',
                        'pct': 0.92,
                        'color': AppTheme.primary,
                      },
                      {
                        'name': 'Science',
                        'pct': 0.85,
                        'color': AppTheme.secondary,
                      },
                      {
                        'name': 'Business',
                        'pct': 0.64,
                        'color': AppTheme.warning,
                      },
                      {
                        'name': 'Arts & Humanities',
                        'pct': 0.45,
                        'color': AppTheme.accent,
                      },
                      {
                        'name': 'Medicine',
                        'pct': 0.78,
                        'color': AppTheme.danger,
                      },
                    ].map(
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
                                  style: const TextStyle(fontSize: 12),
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
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Distribution donut placeholder
              Container(
                height: 140,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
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
                          const Text(
                            'Distribution Type',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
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
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.primary, width: 20),
                      ),
                      child: const Center(
                        child: Text(
                          '3,110',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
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

  Widget _buildComparativeTable() {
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
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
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
                const Text(
                  'Comparative Department Analysis',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
          const Divider(height: 1),
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: AppTheme.bg,
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'DEPARTMENT',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'PAPERS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'PATENTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'GRANTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'STARTUPS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'GROWTH',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...departments.map(
            (d) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppTheme.divider, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      d['dept'] as String,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d['papers'] as String,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d['patents'] as String,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d['grants'] as String,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      d['startups'] as String,
                      style: const TextStyle(fontSize: 13),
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
              style: const TextStyle(fontSize: 12, color: AppTheme.muted),
            ),
          ),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.muted),
        ),
      ],
    );
  }
}
