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
    var query = sb.from('innovations').select('*, profiles(full_name, role)');
    if (status != null && status != 'All Status') {
      query = query.eq('status', status);
    }
    if (department != null && department != 'All Departments') {
      query = query.eq('department', department);
    }
    if (type != null && type != 'All Types') query = query.eq('type', type);
    final data = await query.order('created_at', ascending: false);
    return data.map((r) => Innovation.fromMap(r)).toList();
  }

  static Future<List<Innovation>> fetchMine(String userUuid) async {
    final data = await sb
        .from('innovations')
        .select('*, profiles(full_name, role)')
        .eq('submitted_by', userUuid)
        .order('created_at', ascending: false);
    return data.map((r) => Innovation.fromMap(r)).toList();
  }

  static Future<List<Innovation>> fetchByDept(String department) async {
    final data = await sb
        .from('innovations')
        .select('*, profiles(full_name, role)')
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
      'score': ?score,
      'reviewed_at': DateTime.now().toIso8601String(),
    });
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  static Future<void> delete(int innovationId) async {
    await sb.from('innovations').delete().eq('innovation_id', innovationId);
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  static Future<Map<String, int>> fetchStatusCounts({
    String? submittedByUuid,
    String? department,
  }) async {
    var query = sb.from('innovations').select('status');
    if (department != null) query = query.eq('department', department);
    if (submittedByUuid != null) {
      query = query.eq('submitted_by', submittedByUuid);
    }
    final data = await query as List<dynamic>;
    final counts = <String, int>{};
    for (final row in data) {
      final s = (row as Map<String, dynamic>)['status'] as String;
      counts[s] = (counts[s] ?? 0) + 1;
    }
    return counts;
  }

  /// Returns a map of { 'YYYY-MM-DD' → count } for the last [daysBack] days.
  /// Used for accurate weekly bucketing in the Last 30 Days chart.
  static Future<Map<String, int>> fetchDailyCount({
    int daysBack = 30,
    String? department,
    String? submittedByUuid,
  }) async {
    final cutoff = DateTime.now()
        .subtract(Duration(days: daysBack))
        .toIso8601String();

    var query = sb
        .from('innovations')
        .select('created_at')
        .gte('created_at', cutoff);

    if (department != null) query = query.eq('department', department);
    if (submittedByUuid != null) {
      query = query.eq('submitted_by', submittedByUuid);
    }

    final data = await query as List<dynamic>;

    // Bucket by 'YYYY-MM-DD'
    final counts = <String, int>{};
    for (final row in data) {
      final raw = (row as Map<String, dynamic>)['created_at'];
      if (raw == null) continue;
      final dt = DateTime.tryParse(raw.toString());
      if (dt == null) continue;
      final key =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  /// Returns a map of { 'YYYY-MM' → count } for submissions in the last
  /// [monthsBack] months. Optionally scoped to a department or a user uuid.
  ///
  /// Example result: { '2024-10': 3, '2024-11': 7, '2025-01': 2 }
  static Future<Map<String, int>> fetchMonthlyCount({
    int monthsBack = 6,
    String? department,
    String? submittedByUuid,
  }) async {
    // Calculate the cutoff date
    final cutoff = DateTime.now()
        .subtract(Duration(days: monthsBack * 30))
        .toIso8601String();

    var query = sb
        .from('innovations')
        .select('created_at')
        .gte('created_at', cutoff);

    if (department != null) query = query.eq('department', department);
    if (submittedByUuid != null) {
      query = query.eq('submitted_by', submittedByUuid);
    }

    final data = await query as List<dynamic>;

    // Bucket by 'YYYY-MM'
    final counts = <String, int>{};
    for (final row in data) {
      final raw = (row as Map<String, dynamic>)['created_at'];
      if (raw == null) continue;
      final dt = DateTime.tryParse(raw.toString());
      if (dt == null) continue;
      final key = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }
}
