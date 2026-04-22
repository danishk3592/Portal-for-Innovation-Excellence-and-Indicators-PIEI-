import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../widgets/common/app_layout.dart';

class InnovationDetailScreen extends StatefulWidget {
  final String role;
  final Map<String, String> submission;
  const InnovationDetailScreen({
    super.key,
    required this.role,
    required this.submission,
  });

  @override
  State<InnovationDetailScreen> createState() => _InnovationDetailScreenState();
}

class _InnovationDetailScreenState extends State<InnovationDetailScreen> {
  final _commentController = TextEditingController();

  final List<Map<String, String>> _comments = [
    {
      'author': 'Sarah Miller',
      'role': 'Faculty',
      'time': '2h ago',
      'text':
          'Excellent progress on the prototype. Have you considered stress testing the battery management system under high heat conditions?',
    },
    {
      'author': 'David Chen',
      'role': 'Student Lead',
      'time': '1h ago',
      'text':
          'Thanks for the feedback! We have a thermal chamber test scheduled for next week.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final s = widget.submission;
    final status = s['status'] ?? 'Pending';
    final statusColor = status == 'Approved'
        ? AppTheme.accent
        : status == 'Pending'
        ? AppTheme.warning
        : AppTheme.danger;

    return AppLayout(
      title: 'Innovation Details',
      role: widget.role,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left — main content
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(24),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StatusPill(label: status, color: statusColor),
                          const SizedBox(width: 8),
                          _StatusPill(
                            label: s['type'] ?? 'Research',
                            color: AppTheme.secondary,
                          ),
                          const SizedBox(width: 8),
                          _StatusPill(
                            label: s['department'] ?? 'Engineering',
                            color: AppTheme.accent,
                          ),

                          if (widget.role == 'admin' ||
                              widget.role == 'faculty') ...[
                            OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.edit_outlined, size: 14),
                              label: const Text(
                                'Request Changes',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _showConfirmDialog(context, 'Reject'),
                              icon: const Icon(
                                Icons.cancel_outlined,
                                size: 14,
                                color: AppTheme.danger,
                              ),
                              label: const Text(
                                'Reject',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.danger,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppTheme.danger),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  _showConfirmDialog(context, 'Approve'),
                              icon: const Icon(
                                Icons.check_circle_outline,
                                size: 14,
                              ),
                              label: const Text(
                                'Approve',
                                style: TextStyle(fontSize: 12),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.accent,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s['title'] ?? 'Innovation Title',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Description card
                _SectionCard(
                  title: 'Project Description',
                  icon: Icons.description_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'This project proposes a novel approach to decentralized energy distribution using nano-grid technology. By leveraging advanced solar photovoltaic cells combined with a proprietary AI-driven load balancing algorithm, we aim to provide sustainable and reliable power to off-grid communities.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.7,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'The core innovation lies in the "swarm intelligence" of the grid nodes, allowing them to dynamically reroute power based on consumption patterns. Initial simulations show a 40% increase in efficiency compared to traditional micro-grids.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.7,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _MetaItem(
                            label: 'TYPE',
                            value: s['type'] ?? 'Research',
                          ),
                          _MetaItem(
                            label: 'BUDGET',
                            value: s['funding'] ?? '\$25,000',
                          ),
                          _MetaItem(label: 'DATE', value: s['date'] ?? '-'),
                          _MetaItem(label: 'STATUS', value: status),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children:
                            [
                                  '#SolarEnergy',
                                  '#AI',
                                  '#SustainableTech',
                                  '#SmartGrid',
                                ]
                                .map(
                                  (tag) => Chip(
                                    label: Text(
                                      tag,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    backgroundColor: AppTheme.primary
                                        .withOpacity(0.08),
                                    labelStyle: TextStyle(
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Documents card
                _SectionCard(
                  title: 'Supporting Documents',
                  icon: Icons.folder_outlined,
                  child: Row(
                    children: [
                      _DocumentTile(
                        name: 'Project_Proposal_v2.pdf',
                        size: '2.4 MB',
                        daysAgo: 2,
                      ),
                      const SizedBox(width: 12),
                      _DocumentTile(
                        name: 'Technical_Specs_Sheet.pdf',
                        size: '850 KB',
                        daysAgo: 3,
                      ),
                      const SizedBox(width: 12),
                      _DocumentTile(
                        name: 'Simulation_Data.xlsx',
                        size: '4.2 MB',
                        daysAgo: 7,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Review & feedback card
                _SectionCard(
                  title: 'Review & Feedback',
                  icon: Icons.chat_outlined,
                  child: Column(
                    children: [
                      ..._comments.map((c) => _CommentTile(comment: c)),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: AppTheme.secondary,
                            child: Text(
                              widget.role[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _commentController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                hintText: 'Add a comment or review note...',
                                hintStyle: const TextStyle(fontSize: 13),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_commentController.text.isNotEmpty) {
                              setState(() {
                                _comments.add({
                                  'author': widget.role,
                                  'role': widget.role,
                                  'time': 'Just now',
                                  'text': _commentController.text,
                                });
                                _commentController.clear();
                              });
                            }
                          },
                          child: const Text('Post Comment'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Right — sidebar
          SizedBox(
            width: 260,
            child: Column(
              children: [
                // Contributors
                _SectionCard(
                  title: 'Contributors',
                  icon: Icons.people_outline,
                  child: Column(
                    children: [
                      _ContributorTile(
                        name: 'David Chen',
                        role: 'Lead Researcher',
                      ),
                      _ContributorTile(
                        name: 'Emily White',
                        role: 'Student Assistant',
                      ),
                      _ContributorTile(
                        name: 'Dr. Alan Grant',
                        role: 'Faculty Advisor',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Activity timeline
                _SectionCard(
                  title: 'Activity Timeline',
                  icon: Icons.timeline_outlined,
                  child: Column(
                    children: [
                      _TimelineItem(
                        label: 'Review Started',
                        sub: 'Status changed to Pending',
                        time: 'Today',
                      ),
                      _TimelineItem(
                        label: 'Verification Complete',
                        sub: 'Initial document check passed',
                        time: 'Oct 24',
                      ),
                      _TimelineItem(
                        label: 'Submission Created',
                        sub: 'Submitted by David Chen',
                        time: 'Oct 22',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Impact score
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.trending_up,
                            color: Colors.white70,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Impact Score',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '92',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        '/ 100',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Top 5% of submissions this semester based on feasibility and innovation.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmDialog(BuildContext context, String action) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('$action Submission'),
        content: Text('Are you sure you want to $action this innovation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: action == 'Approve'
                  ? AppTheme.accent
                  : AppTheme.danger,
            ),
            child: Text(action),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final String label;
  final String value;
  const _MetaItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
            children: [
              Icon(icon, size: 16, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  final String name;
  final String size;
  final int daysAgo;
  const _DocumentTile({
    required this.name,
    required this.size,
    required this.daysAgo,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.divider),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.insert_drive_file_outlined,
              color: AppTheme.primary,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            Text(
              '$size • Uploaded $daysAgo days ago',
              style: const TextStyle(fontSize: 10, color: AppTheme.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final Map<String, String> comment;
  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.primary.withOpacity(0.2),
            child: Text(
              comment['author']![0],
              style: TextStyle(color: AppTheme.primary, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment['author']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        comment['role']!,
                        style: TextStyle(fontSize: 10, color: AppTheme.primary),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      comment['time']!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment['text']!,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    TextButton(
                      onPressed: () {},
                      child: const Text(
                        'Reply',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Like', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContributorTile extends StatelessWidget {
  final String name;
  final String role;
  const _ContributorTile({required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.secondary.withOpacity(0.2),
            child: Text(
              name[0],
              style: TextStyle(color: AppTheme.secondary, fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                role,
                style: const TextStyle(fontSize: 11, color: AppTheme.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String label;
  final String sub;
  final String time;
  const _TimelineItem({
    required this.label,
    required this.sub,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              Container(width: 1, height: 30, color: AppTheme.divider),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
                Text(
                  time,
                  style: const TextStyle(fontSize: 10, color: AppTheme.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
