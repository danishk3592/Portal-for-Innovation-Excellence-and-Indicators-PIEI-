import 'supabase_client.dart';
import '../models/models.dart';

class UserService {
  // ── Fetch all profiles (admin) ────────────────────────────────────────────
  static Future<List<Profile>> fetchAll({
    String? role,
    String? department,
  }) async {
    var query = sb.from('profiles').select();

    if (role != null && role != 'All Roles') {
      query = query.eq('role', role);
    }
    if (department != null && department != 'All Departments') {
      query = query.eq('department', department);
    }

    final data = await query.order('full_name');
    return data.map((r) => Profile.fromMap(r)).toList();
  }

  // ── Fetch single profile ──────────────────────────────────────────────────

  static Future<Profile?> fetchById(String uuid) async {
    final data = await sb
        .from('profiles')
        .select()
        .eq('id', uuid)
        .maybeSingle();
    if (data == null) return null;
    return Profile.fromMap(data);
  }

  // ── Update profile (admin editing a user) ────────────────────────────────

  static Future<void> update({
    required String uuid,
    String? fullName,
    String? role,
    String? department,
    String? email,
  }) async {
    await sb
        .from('profiles')
        .update({
          'full_name': ?fullName,
          'role': ?role,
          'department': ?department,
          'email': ?email,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', uuid);
  }

  // ── Delete profile ────────────────────────────────────────────────────────
  // NOTE: Deleting from profiles doesn't remove the auth.users row.
  // For full user removal you'd call the Supabase Admin API from a server function.

  static Future<void> delete(String uuid) async {
    await sb.from('profiles').delete().eq('id', uuid);
  }

  // ── Counts for summary cards ──────────────────────────────────────────────

  static Future<Map<String, int>> fetchRoleCounts() async {
    final data = await sb.from('profiles').select('role') as List<dynamic>;
    final counts = <String, int>{
      'admin': 0,
      'faculty': 0,
      'student': 0,
      'total': 0,
    };
    for (final row in data) {
      final r = (row as Map<String, dynamic>)['role'] as String?;
      if (r != null) counts[r] = (counts[r] ?? 0) + 1;
      counts['total'] = (counts['total'] ?? 0) + 1;
    }
    return counts;
  }
}
