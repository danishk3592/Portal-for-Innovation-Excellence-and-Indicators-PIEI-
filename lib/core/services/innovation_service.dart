import 'supabase_client.dart';
import '../models/models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InnovationService {
  // ── Fetch ─────────────────────────────────────────────────────────────────

  /// All innovations — admin view. Optional filters.
  static Future<List<Innovation>> fetchAll({
    String? status,
    String? department,
    String? type,
  }) async {
    print('Current user: ${Supabase.instance.client.auth.currentUser?.id}');

    var query = sb
        .from('innovations')
        .select('*, profiles(full_name)'); // ← join profiles

    if (status != null && status != 'All Status') {
      query = query.eq('status', status);
    }
    if (department != null && department != 'All Departments') {
      query = query.eq('department', department);
    }
    if (type != null && type != 'All Types') {
      query = query.eq('type', type);
    }

    final data = await query.order('created_at', ascending: false);
    return data.map((r) => Innovation.fromMap(r)).toList();
  }

  /// Innovations submitted by the current user (student view).
  static Future<List<Innovation>> fetchMine(String userUuid) async {
    final data = await sb
        .from('innovations')
        .select('*, profiles(full_name)') // ← add this
        .eq('submitted_by', userUuid)
        .order('created_at', ascending: false);
    return data.map((r) => Innovation.fromMap(r)).toList();
  }

  /// Innovations belonging to a department (faculty view).
  static Future<List<Innovation>> fetchByDept(String department) async {
    final data = await sb
        .from('innovations')
        .select('*, profiles(full_name)') // ← add this
        .eq('department', department)
        .order('created_at', ascending: false);
    return data.map((r) => Innovation.fromMap(r)).toList();
  }
  // ── Create ────────────────────────────────────────────────────────────────

  /// Submit a new innovation. Sets submitted_by to the current user's uuid.
  static Future<Innovation> create(Innovation innovation) async {
    final data = await sb
        .from('innovations')
        .insert(innovation.toMap())
        .select()
        .single();
    return Innovation.fromMap(data);
  }

  // ── Update ────────────────────────────────────────────────────────────────

  /// Update status + optional review note (admin / faculty reviewer).
  static Future<void> updateStatus({
    required int innovationId,
    required String status,
    String? reviewNote,
    String? reviewerUuid,
  }) async {
    await sb
        .from('innovations')
        .update({
          'status': status,
          'review_note': ?reviewNote,
          'reviewed_by': ?reviewerUuid,
          'reviewed_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('innovation_id', innovationId);
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  static Future<void> delete(int innovationId) async {
    await sb.from('innovations').delete().eq('innovation_id', innovationId);
  }

  // ── Stats (for dashboard KPI cards) ──────────────────────────────────────

  /// Returns counts grouped by status: {'approved': 12, 'pending': 4, ...}
  static Future<Map<String, int>> fetchStatusCounts({
    String? department,
  }) async {
    var query = sb.from('innovations').select('status');
    if (department != null) {
      query = query.eq('department', department) as dynamic;
    }
    final data = await query as List<dynamic>;
    final counts = <String, int>{};
    for (final row in data) {
      final s = (row as Map<String, dynamic>)['status'] as String;
      counts[s] = (counts[s] ?? 0) + 1;
    }
    return counts;
  }
}
