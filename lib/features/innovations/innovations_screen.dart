import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class InnovationsScreen extends StatefulWidget {
  final String role;
  const InnovationsScreen({super.key, required this.role});

  @override
  State<InnovationsScreen> createState() => _InnovationsScreenState();
}

class _InnovationsScreenState extends State<InnovationsScreen> {
  String selectedStatus = 'All Status';
  String selectedType = 'All Types';
  String selectedDept = 'All Departments';

  final List<Map<String, String>> submissions = [
    {
      'title': 'AI-Driven Crop Analysis',
      'id': '#INV-2023-001',
      'type': 'Research',
      'submittedBy': 'Dr. J. Smith',
      'department': 'Agriculture',
      'date': 'Oct 24, 2023',
      'funding': '\$125,000',
      'status': 'Approved',
    },
    {
      'title': 'Smart Campus Energy Grid',
      'id': '#INV-2023-045',
      'type': 'Product',
      'submittedBy': 'Sarah Chen',
      'department': 'Engineering',
      'date': 'Oct 22, 2023',
      'funding': '\$50,000',
      'status': 'Pending',
    },
    {
      'title': 'Biodegradable Plastic',
      'id': '#INV-2023-089',
      'type': 'Research',
      'submittedBy': 'M. Johnson',
      'department': 'Chemistry',
      'date': 'Oct 20, 2023',
      'funding': '\$75,000',
      'status': 'Rejected',
    },
    {
      'title': 'Community Outreach App',
      'id': '#INV-2023-102',
      'type': 'Service',
      'submittedBy': 'Alex P.',
      'department': 'Sociology',
      'date': 'Oct 18, 2023',
      'funding': '\$15,000',
      'status': 'Pending',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: 'Manage Innovations',
      role: widget.role,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 20),
          _buildFiltersRow(context),
          const SizedBox(height: 16),
          _buildTable(context),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final cards = [
      {
        'label': 'Total Submissions',
        'value': '1,245',
        'sub': '+12% this month',
        'color': AppTheme.primary,
        'icon': Icons.description_outlined,
      },
      {
        'label': 'Approved',
        'value': '850',
        'sub': '+8% this month',
        'color': AppTheme.accent,
        'icon': Icons.check_circle_outline,
      },
      {
        'label': 'Pending Review',
        'value': '320',
        'sub': 'High volume',
        'color': AppTheme.warning,
        'icon': Icons.hourglass_empty_outlined,
      },
      {
        'label': 'Rejected',
        'value': '75',
        'sub': 'Stable',
        'color': AppTheme.danger,
        'icon': Icons.cancel_outlined,
      },
    ];

    return Row(
      children: cards.map((c) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: c != cards.last ? 16 : 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (c['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    c['icon'] as IconData,
                    color: c['color'] as Color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c['value'] as String,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        c['label'] as String,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.muted,
                        ),
                      ),
                      Text(
                        c['sub'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          color: c['color'] as Color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFiltersRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search innovations...',
              hintStyle: const TextStyle(fontSize: 13),
              prefixIcon: const Icon(Icons.search, size: 18),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildDropdown(
          ['All Departments', 'Engineering', 'Science', 'Arts', 'Business'],
          selectedDept,
          (v) => setState(() => selectedDept = v!),
        ),
        const SizedBox(width: 8),
        _buildDropdown(
          ['All Types', 'Research', 'Product', 'Service'],
          selectedType,
          (v) => setState(() => selectedType = v!),
        ),
        const SizedBox(width: 8),
        _buildDropdown(
          ['All Status', 'Approved', 'Pending', 'Rejected'],
          selectedStatus,
          (v) => setState(() => selectedStatus = v!),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.download, size: 14),
          label: const Text('Export', style: TextStyle(fontSize: 12)),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: () => context.go('/innovations/add', extra: widget.role),
          icon: const Icon(Icons.add, size: 14),
          label: const Text('Add Innovation', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    List<String> items,
    String value,
    void Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.divider),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: items
              .map(
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(i, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: onChanged,
          icon: const Icon(Icons.keyboard_arrow_down, size: 16),
        ),
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // HEADER
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.divider)),
            ),
            child: Row(
              children: const [
                Expanded(flex: 3, child: _TableHeader('TITLE')),
                Expanded(flex: 1, child: _TableHeader('TYPE')),
                Expanded(flex: 2, child: _TableHeader('SUBMITTED BY')),
                Expanded(flex: 1, child: _TableHeader('DEPT')),
                Expanded(flex: 1, child: _TableHeader('DATE')),
                Expanded(flex: 1, child: _TableHeader('FUNDING')),
                SizedBox(width: 110, child: _TableHeader('STATUS')),
                SizedBox(width: 90, child: _TableHeader('ACTIONS')),
              ],
            ),
          ),

          // ROWS
          ...submissions.map((s) => _buildTableRow(context, s)),

          // FOOTER
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  'Showing 1-${submissions.length} of 120 entries',
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
                const Spacer(),
                _PageButton(label: 'Previous', onTap: () {}),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '1',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                _PageButton(label: '2', onTap: () {}),
                _PageButton(label: 'Next', onTap: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, Map<String, String> s) {
    final status = s['status']!;
    final statusColor = status == 'Approved'
        ? AppTheme.accent
        : status == 'Pending'
        ? AppTheme.warning
        : AppTheme.danger;

    final typeColor = s['type'] == 'Research'
        ? AppTheme.secondary
        : s['type'] == 'Product'
        ? AppTheme.accent
        : AppTheme.warning;

    return InkWell(
      onTap: () => context.go(
        '/innovations/detail',
        extra: {'submission': s, 'role': widget.role},
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppTheme.divider, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            // TITLE
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s['title']!,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'ID: ${s['id']}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                  ),
                ],
              ),
            ),

            // TYPE
            Expanded(
              flex: 1,
              child: _Chip(label: s['type']!, color: typeColor),
            ),

            // SUBMITTED BY
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  s['submittedBy']!,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),

            // DEPARTMENT
            Expanded(
              flex: 1,
              child: _Chip(label: s['department']!, color: AppTheme.primary),
            ),

            // DATE
            Expanded(
              flex: 1,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  s['date']!,
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ),
            ),

            // FUNDING
            Expanded(
              flex: 1,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  s['funding']!,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),

            // STATUS (fixed width)
            SizedBox(
              width: 110,
              child: _StatusBadge(status: status, color: statusColor),
            ),

            // ACTIONS (fixed width)
            SizedBox(
              width: 90,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    onPressed: () => context.go(
                      '/innovations/detail',
                      extra: {'submission': s, 'role': widget.role},
                    ),
                    tooltip: 'View',
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    onPressed: () {},
                    tooltip: 'Edit',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final String label;
  const _TableHeader(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppTheme.muted,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft, // ✅ important
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        constraints: const BoxConstraints(minWidth: 70), // ✅ uniform width feel
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          overflow:
              TextOverflow.ellipsis, // ✅ prevents breaking like Engineering
          maxLines: 1,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final Color color;

  const _StatusBadge({required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft, // ✅ align like other columns
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        constraints: const BoxConstraints(minWidth: 90), // ✅ consistent width
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min, // ✅ prevents stretching
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              status,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PageButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.divider),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
