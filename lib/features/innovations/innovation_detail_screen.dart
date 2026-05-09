import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/innovation_service.dart';
import '../../widgets/common/app_layout.dart';

class InnovationDetailScreen extends StatefulWidget {
  final String role;
  final Map<String, String> submission;
  final int? innovationId; // real DB id passed from innovations_screen
  const InnovationDetailScreen({
    super.key,
    required this.role,
    required this.submission,
    this.innovationId,
  });

  @override
  State<InnovationDetailScreen> createState() => _InnovationDetailScreenState();
}

class _InnovationDetailScreenState extends State<InnovationDetailScreen> {
  final _commentController = TextEditingController();
  final _dialogNoteController = TextEditingController();
  bool _postingComment = false;
  bool _actionLoading = false;

  // Reviews loaded from DB
  List<Map<String, dynamic>> _reviews = [];
  bool _reviewsLoading = true;

  // Current status — can change after approve/reject
  late String _currentStatus;

  /// Admin can always action. Faculty can only action if the submitter
  /// is a student (not themselves or another faculty).
  bool get _canAction {
    if (widget.role == 'admin') return true;
    if (widget.role == 'faculty') {
      final submitterRole = widget.submission['submitterRole'] ?? '';
      return submitterRole == 'student';
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.submission['status'] ?? 'Pending';
    _loadReviews();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _dialogNoteController.dispose();
    super.dispose();
  }

  // ── Data ──────────────────────────────────────────────────────────────────

  Future<void> _loadReviews() async {
    final id = widget.innovationId;
    if (id == null) {
      setState(() => _reviewsLoading = false);
      return;
    }
    try {
      final data = await InnovationService.fetchReviews(id);
      setState(() {
        _reviews = data;
        _reviewsLoading = false;
      });
    } catch (_) {
      setState(() => _reviewsLoading = false);
    }
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _postComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final id = widget.innovationId;
    final uid = AuthService.currentUserId;

    setState(() => _postingComment = true);
    try {
      if (id != null && uid != null) {
        await InnovationService.addReview(
          innovationId: id,
          reviewerUuid: uid,
          feedback: text,
        );
        await _loadReviews(); // reload from DB
      } else {
        // fallback: add locally if no DB connection
        setState(() {
          _reviews.add({
            'feedback': text,
            'reviewed_at': DateTime.now().toIso8601String(),
            'profiles': {'full_name': widget.role, 'role': widget.role},
          });
        });
      }
      _commentController.clear();
    } catch (e) {
      _snack('Failed to post comment: $e');
    } finally {
      setState(() => _postingComment = false);
    }
  }

  Future<void> _performAction(String action, {String? note}) async {
    final id = widget.innovationId;
    if (id == null) {
      _snack('Cannot update — no innovation ID available');
      return;
    }

    final uid = AuthService.currentUserId;
    final newStatus = action == 'Approve'
        ? 'approved'
        : action == 'Reject'
        ? 'rejected'
        : 'pending'; // Request Changes → back to pending

    setState(() => _actionLoading = true);
    try {
      await InnovationService.updateStatus(
        innovationId: id,
        status: newStatus,
        reviewNote: note?.isEmpty == true ? null : note,
        reviewerUuid: uid,
      );
      setState(
        () => _currentStatus =
            newStatus[0].toUpperCase() + newStatus.substring(1),
      );
      _snack(
        'Innovation $action${action.endsWith('e') ? 'd' : 'ed'} successfully',
      );
    } catch (e) {
      _snack('Failed: $e');
    } finally {
      setState(() => _actionLoading = false);
    }
  }

  void _showConfirmDialog(BuildContext context, String action) {
    final t = TC.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: t.card,
        title: Text('$action Submission'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to $action this innovation?'),
            if (action == 'Reject' || action == 'Request Changes') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add a note (optional)...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: action == 'Approve'
                  ? AppTheme.accent
                  : AppTheme.danger,
            ),
            onPressed: _actionLoading
                ? null
                : () {
                    final note = _dialogNoteController.text.trim();
                    _dialogNoteController.clear();
                    Navigator.pop(context);
                    _performAction(action, note: note.isEmpty ? null : note);
                  },
            child: Text(action),
          ),
        ],
      ),
    );
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    final s = widget.submission;
    final statusColor = _currentStatus == 'Approved'
        ? AppTheme.accent
        : _currentStatus == 'Pending'
        ? AppTheme.warning
        : AppTheme.danger;

    return AppLayout(
      title: 'Innovation Details',
      role: widget.role,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Left — main content ───────────────────────────────────────────
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                Container(
                  padding: const EdgeInsets.all(24),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StatusPill(
                            label: _currentStatus,
                            color: statusColor,
                          ),
                          _StatusPill(
                            label: s['type'] ?? 'Research',
                            color: AppTheme.secondary,
                          ),
                          _StatusPill(
                            label: s['department'] ?? 'Engineering',
                            color: AppTheme.accent,
                          ),
                          if (_canAction) ...[
                            OutlinedButton.icon(
                              onPressed: _actionLoading
                                  ? null
                                  : () => _showConfirmDialog(
                                      context,
                                      'Request Changes',
                                    ),
                              icon: const Icon(Icons.edit_outlined, size: 14),
                              label: const Text(
                                'Request Changes',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _actionLoading
                                  ? null
                                  : () => _showConfirmDialog(context, 'Reject'),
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
                            ElevatedButton.icon(
                              onPressed: _actionLoading
                                  ? null
                                  : () =>
                                        _showConfirmDialog(context, 'Approve'),
                              icon: _actionLoading
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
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
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: t.text,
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
                      Text(
                        s['description'] ?? 'No description provided.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.7,
                          color: t.text,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _MetaItem(label: 'TYPE', value: s['type'] ?? '-'),
                          _MetaItem(
                            label: 'BUDGET',
                            value: s['funding'] ?? '-',
                          ),
                          _MetaItem(label: 'DATE', value: s['date'] ?? '-'),
                          _MetaItem(label: 'STATUS', value: _currentStatus),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Documents card
                _SectionCard(
                  title: 'Supporting Documents',
                  icon: Icons.folder_outlined,
                  child: Text(
                    'Document uploads will be available once storage is connected.',
                    style: TextStyle(fontSize: 12, color: t.muted),
                  ),
                ),
                const SizedBox(height: 16),

                // Review & Feedback card
                _SectionCard(
                  title: 'Review & Feedback',
                  icon: Icons.chat_outlined,
                  child: Column(
                    children: [
                      // Reviews from DB
                      if (_reviewsLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (_reviews.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            'No comments yet.',
                            style: TextStyle(color: t.muted, fontSize: 13),
                          ),
                        )
                      else
                        ..._reviews.map((r) => _CommentTile(review: r)),

                      const SizedBox(height: 12),
                      // Post comment row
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
                          onPressed: _postingComment ? null : _postComment,
                          child: _postingComment
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Post Comment'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // ── Right — sidebar ───────────────────────────────────────────────
          SizedBox(
            width: 260,
            child: Column(
              children: [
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
                        time: 'Recently',
                      ),
                      _TimelineItem(
                        label: 'Submission Created',
                        sub: 'Submitted by author',
                        time: s['date'] ?? '-',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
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
                      SizedBox(height: 8),
                      Text(
                        '92',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '/ 100',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      SizedBox(height: 8),
                      Text(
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
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusPill({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
    ),
  );
}

class _MetaItem extends StatelessWidget {
  final String label, value;
  const _MetaItem({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: t.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: t.text,
            ),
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
    final t = TC.of(context);
    return Container(
      width: double.infinity,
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
            children: [
              Icon(icon, size: 16, color: t.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: t.text,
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

class _CommentTile extends StatelessWidget {
  final Map<String, dynamic> review;
  const _CommentTile({required this.review});
  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    final profile = review['profiles'] as Map<String, dynamic>?;
    final name = profile?['full_name'] as String? ?? 'User';
    final role = profile?['role'] as String? ?? '';
    final text = review['feedback'] as String? ?? '';
    final rawTime = review['reviewed_at'] as String?;
    final time = rawTime != null ? rawTime.substring(0, 10) : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: t.primary.withOpacity(0.2),
            child: Text(
              name[0],
              style: TextStyle(color: t.primary, fontSize: 12),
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
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: t.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        role,
                        style: TextStyle(fontSize: 10, color: t.primary),
                      ),
                    ),
                    const Spacer(),
                    Text(time, style: TextStyle(fontSize: 11, color: t.muted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: TextStyle(fontSize: 13, height: 1.5, color: t.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String label, sub, time;
  const _TimelineItem({
    required this.label,
    required this.sub,
    required this.time,
  });
  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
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
                  color: t.primary,
                  shape: BoxShape.circle,
                ),
              ),
              Container(width: 1, height: 30, color: t.div),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: t.text,
                  ),
                ),
                Text(sub, style: TextStyle(fontSize: 11, color: t.muted)),
                Text(time, style: TextStyle(fontSize: 10, color: t.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
