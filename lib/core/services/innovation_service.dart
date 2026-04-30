import 'supabase_client.dart';
import '../models/models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InnovationService {
  // ── Fetch ─────────────────────────────────────────────────────────────────

  static Future<List<Innovation>> fetchAll({
    String? status,
    String? department,
    String? type,
  }) async {
    print('Current user: ${Supabase.instance.client.auth.currentUser?.id}');
    var query = sb.from('innovations').select('*, profiles(full_name)');
    if (status != null && status != 'All Status')
      query = query.eq('status', status);
    if (department != null && department != 'All Departments')
      query = query.eq('department', department);
    if (type != null && type != 'All Types') query = query.eq('type', type);
    final data = await query.order('created_at', ascending: false);
    return data.map((r) => Innovation.fromMap(r)).toList();
  }

  static Future<List<Innovation>> fetchMine(String userUuid) async {
    final data = await sb
        .from('innovations')
        .select('*, profiles(full_name)')
        .eq('submitted_by', userUuid)
        .order('created_at', ascending: false);
    return data.map((r) => Innovation.fromMap(r)).toList();
  }

  static Future<List<Innovation>> fetchByDept(String department) async {
    final data = await sb
        .from('innovations')
        .select('*, profiles(full_name)')
        .eq('department', department)
        .order('created_at', ascending: false);
    return data.map((r) => Innovation.fromMap(r)).toList();
  }

  // ── Create ────────────────────────────────────────────────────────────────

  static Future<Innovation> create(Innovation innovation) async {
    final data = await sb
        .from('innovations')
        .insert(innovation.toMap())
        .select()
        .single();
    return Innovation.fromMap(data);
  }

  // ── Update ────────────────────────────────────────────────────────────────

  /// Update editable fields (title, description, type, dept, funding).
  static Future<void> update({
    required int innovationId,
    required String title,
    required String description,
    required String type,
    required String department,
    required double fundingAmount,
  }) async {
    await sb
        .from('innovations')
        .update({
          'title': title,
          'description': description,
          'type': type,
          'department': department,
          'funding_amount': fundingAmount,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('innovation_id', innovationId);
  }

  /// Update status + optional review note (admin / faculty reviewer).
  static Future<void> updateStatus({
    required int innovationId,
    required String status,
    String? reviewNote,
    String? reviewerUuid,
  }) async {
    final updates = <String, dynamic>{
      'status': status,
      'reviewed_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (reviewNote != null) updates['review_note'] = reviewNote;
    if (reviewerUuid != null) updates['reviewed_by'] = reviewerUuid;
    await sb
        .from('innovations')
        .update(updates)
        .eq('innovation_id', innovationId);
  }

  // ── Reviews (comments) ────────────────────────────────────────────────────

  /// Fetch all reviews for an innovation, joined with reviewer profile.
  static Future<List<Map<String, dynamic>>> fetchReviews(
    int innovationId,
  ) async {
    final data = await sb
        .from('innovation_reviews')
        .select('*, profiles(full_name, role)')
        .eq('innovation_id', innovationId)
        .order('reviewed_at', ascending: true);
    return List<Map<String, dynamic>>.from(data as List);
  }

  /// Post a new review/comment.
  static Future<void> addReview({
    required int innovationId,
    required String reviewerUuid,
    required String feedback,
    double? score,
  }) async {
    await sb.from('innovation_reviews').insert({
      'innovation_id': innovationId,
      'reviewer_id': 0, // legacy int column — keep 0
      'reviewer_uuid': reviewerUuid,
      'feedback': feedback,
      if (score != null) 'score': score,
      'reviewed_at': DateTime.now().toIso8601String(),
    });
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  static Future<void> delete(int innovationId) async {
    await sb.from('innovations').delete().eq('innovation_id', innovationId);
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  static Future<Map<String, int>> fetchStatusCounts({
    String? department,
  }) async {
    var query = sb.from('innovations').select('status');
    if (department != null) query = query.eq('department', department);
    final data = await query as List<dynamic>;
    final counts = <String, int>{};
    for (final row in data) {
      final s = (row as Map<String, dynamic>)['status'] as String;
      counts[s] = (counts[s] ?? 0) + 1;
    }
    return counts;
  }
}
