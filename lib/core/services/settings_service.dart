import 'supabase_client.dart';
import '../models/models.dart';

class SettingsService {
  // ── User preferences ──────────────────────────────────────────────────────

  static Future<UserPreferences?> fetchPreferences(String userUuid) async {
    final data = await sb
        .from('user_preferences')
        .select()
        .eq('user_id', userUuid)
        .maybeSingle();
    if (data == null) return null;
    return UserPreferences.fromMap(data);
  }

  /// Upsert — creates the row if it doesn't exist, updates otherwise.
  static Future<void> savePreferences(UserPreferences prefs) async {
    await sb.from('user_preferences').upsert(prefs.toMap());
  }

  // ── Indicators (admin) ────────────────────────────────────────────────────

  static Future<List<Indicator>> fetchIndicators() async {
    final data = await sb.from('indicators').select().order('indicator_id');
    return (data as List)
        .map((r) => Indicator.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  static Future<Indicator> createIndicator(Indicator indicator) async {
    final data = await sb
        .from('indicators')
        .insert(indicator.toMap())
        .select()
        .single();
    return Indicator.fromMap(data);
  }

  static Future<void> updateIndicator({
    required int indicatorId,
    required double weight,
    String? category,
    bool? isActive,
  }) async {
    await sb
        .from('indicators')
        .update({
          'weight': weight,
          if (category != null) 'category': category,
          if (isActive != null) 'is_active': isActive,
        })
        .eq('indicator_id', indicatorId);
  }
}
