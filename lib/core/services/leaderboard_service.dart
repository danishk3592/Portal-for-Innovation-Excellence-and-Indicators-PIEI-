import 'supabase_client.dart';
import '../models/models.dart';

class LeaderboardService {
  /// Fetches leaderboard joined with profile name + dept, ordered by rank.
  static Future<List<LeaderboardEntry>> fetchAll({int limit = 50}) async {
    final data = await sb
        .from('leaderboard')
        .select('*, profiles(full_name, department, role)')
        .order('rank', ascending: true)
        .limit(limit);

    return (data as List)
        .map((r) => LeaderboardEntry.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  /// Department aggregate: sum of points per department.
  static Future<List<Map<String, dynamic>>> fetchDeptSummary() async {
    // Supabase doesn't support GROUP BY natively in the client.
    // We do a full join and aggregate in Dart.
    final data = await sb
        .from('leaderboard')
        .select('total_points, profiles(department)');

    final Map<String, double> deptPoints = {};
    for (final row in data as List) {
      final dept =
          ((row as Map<String, dynamic>)['profiles']
                  as Map<String, dynamic>?)?['department']
              as String? ??
          'Unknown';
      final pts = double.tryParse(row['total_points']?.toString() ?? '0') ?? 0;
      deptPoints[dept] = (deptPoints[dept] ?? 0) + pts;
    }

    final result =
        deptPoints.entries
            .map((e) => {'name': e.key, 'pts': e.value.toInt()})
            .toList()
          ..sort((a, b) => (b['pts'] as int).compareTo(a['pts'] as int));

    return result;
  }

  /// Fetch rank for a specific user.
  static Future<LeaderboardEntry?> fetchForUser(String userUuid) async {
    final data = await sb
        .from('leaderboard')
        .select('*, profiles(full_name, department, role)')
        .eq('user_uuid', userUuid)
        .maybeSingle();
    if (data == null) return null;
    return LeaderboardEntry.fromMap(data);
  }
}
