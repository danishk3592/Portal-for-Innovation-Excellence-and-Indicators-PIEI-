import 'supabase_client.dart';
import '../models/models.dart';

class LeaderboardService {
  static const Map<String, int> _typePoints = {
    'Research': 40,
    'Patent': 55,
    'Product': 45,
    'Service': 35,
    'Grant': 50,
    'Startup': 60,
  };
  static const int _pendingPoints = 5;
  static const int _fundingCap = 100;

  // ── Fetch all ─────────────────────────────────────────────────────────────

  static Future<List<LeaderboardEntry>> fetchAll({int limit = 50}) async {
    await _recalculateViaRpc();

    final data = await sb
        .from('leaderboard')
        .select('*, profiles(full_name, department, role)')
        .not('user_uuid', 'is', null)
        .order('rank', ascending: true)
        .limit(limit);

    final entries = (data as List)
        .map((r) => LeaderboardEntry.fromMap(r as Map<String, dynamic>))
        .where((e) => e.fullName != null && e.role != 'admin')
        .toList();

    if (entries.isEmpty) return _buildFromProfiles();
    return entries;
  }

  // ── Score breakdown per user (used by fl_chart bar chart) ─────────────────

  static Future<Map<String, dynamic>> fetchScoreBreakdown(
    String userUuid,
  ) async {
    final innovations =
        await sb
                .from('innovations')
                .select('type, status, funding_amount')
                .eq('submitted_by', userUuid)
            as List;

    int totalPts = 0;
    int approved = 0;
    int pending = 0;
    double funding = 0;
    final Map<String, int> byType = {};

    for (final row in innovations) {
      final type = (row['type'] as String?) ?? 'Research';
      final status = ((row['status'] as String?) ?? 'draft').toLowerCase();
      final fund =
          double.tryParse(row['funding_amount']?.toString() ?? '0') ?? 0;

      if (status == 'approved') {
        final base = _typePoints[type] ?? 40;
        final fundPts = (fund / 1000).floor().clamp(0, _fundingCap);
        final pts = base + fundPts;
        totalPts += pts;
        funding += fund;
        approved++;
        byType[type] = (byType[type] ?? 0) + pts;
      } else if (status == 'pending') {
        totalPts += _pendingPoints;
        pending++;
        byType['Pending'] = (byType['Pending'] ?? 0) + _pendingPoints;
      }
    }

    return {
      'totalPts': totalPts,
      'approved': approved,
      'pending': pending,
      'funding': funding,
      'byType': byType,
    };
  }

  // ── Department aggregate ──────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> fetchDeptSummary() async {
    final data =
        await sb
                .from('leaderboard')
                .select('total_points, profiles(department, role)')
                .not('user_uuid', 'is', null)
            as List;

    final Map<String, double> deptPoints = {};

    if (data.isEmpty) {
      final profiles =
          await sb.from('profiles').select('department').inFilter('role', [
                'faculty',
                'student',
              ])
              as List;
      for (final row in profiles) {
        final dept =
            (row as Map<String, dynamic>)['department'] as String? ?? 'Unknown';
        deptPoints[dept] = (deptPoints[dept] ?? 0) + 1;
      }
    } else {
      for (final row in data) {
        final p =
            (row as Map<String, dynamic>)['profiles'] as Map<String, dynamic>?;
        if (p?['role'] == 'admin') continue;
        final dept = p?['department'] as String? ?? 'Unknown';
        final pts =
            double.tryParse(row['total_points']?.toString() ?? '0') ?? 0;
        deptPoints[dept] = (deptPoints[dept] ?? 0) + pts;
      }
    }

    return deptPoints.entries
        .map((e) => {'name': e.key, 'pts': e.value.toInt()})
        .toList()
      ..sort((a, b) => (b['pts'] as int).compareTo(a['pts'] as int));
  }

  // ── Fetch single user ─────────────────────────────────────────────────────

  static Future<LeaderboardEntry?> fetchForUser(String userUuid) async {
    final profile = await sb
        .from('profiles')
        .select('id, full_name, department, role')
        .eq('id', userUuid)
        .maybeSingle();
    if (profile == null || profile['role'] == 'admin') return null;

    final data = await sb
        .from('leaderboard')
        .select('*, profiles(full_name, department, role)')
        .eq('user_uuid', userUuid)
        .maybeSingle();

    if (data != null) return LeaderboardEntry.fromMap(data);

    return LeaderboardEntry(
      leaderboardId: null,
      userUuid: profile['id'] as String?,
      totalPoints: 0,
      rank: null,
      fullName: profile['full_name'] as String?,
      department: profile['department'] as String?,
      role: profile['role'] as String?,
    );
  }

  // ── Add points after approval ─────────────────────────────────────────────

  static Future<void> addPoints({
    required String userUuid,
    required double points,
  }) async {
    final profile = await sb
        .from('profiles')
        .select('role')
        .eq('id', userUuid)
        .maybeSingle();
    if (profile?['role'] == 'admin') return;

    final existing = await sb
        .from('leaderboard')
        .select('leaderboard_id, total_points')
        .eq('user_uuid', userUuid)
        .maybeSingle();

    if (existing != null) {
      final current =
          double.tryParse(existing['total_points']?.toString() ?? '0') ?? 0;
      await sb
          .from('leaderboard')
          .update({
            'total_points': current + points,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('leaderboard_id', existing['leaderboard_id']);
    } else {
      await sb.from('leaderboard').insert({
        'user_id': 0,
        'user_uuid': userUuid,
        'total_points': points,
        'rank': 9999,
      });
    }
    await _recalculateViaRpc();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static Future<void> _recalculateViaRpc() async {
    try {
      await sb.rpc('recalculate_leaderboard_scores');
    } catch (_) {}
  }

  static Future<List<LeaderboardEntry>> _buildFromProfiles() async {
    final data = await sb
        .from('profiles')
        .select('id, full_name, department, role')
        .inFilter('role', ['faculty', 'student'])
        .order('full_name');

    return (data as List).asMap().entries.map((e) {
      final row = e.value as Map<String, dynamic>;
      return LeaderboardEntry(
        leaderboardId: null,
        userUuid: row['id'] as String?,
        totalPoints: 0,
        rank: e.key + 1,
        fullName: row['full_name'] as String?,
        department: row['department'] as String?,
        role: row['role'] as String?,
      );
    }).toList();
  }
}
