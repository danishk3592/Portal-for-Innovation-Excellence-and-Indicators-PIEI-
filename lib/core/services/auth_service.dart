import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_client.dart';
import '../models/models.dart';
class AuthService {
  // ── Current session helpers ───────────────────────────────────────────────

  /// Currently signed-in Supabase user. Null if not logged in.
  static User? get currentUser => sb.auth.currentUser;

  /// UUID of the currently signed-in user.
  static String? get currentUserId => currentUser?.id;

  /// Stream that emits every time auth state changes (login / logout).
  static Stream<AuthState> get authStateChanges => sb.auth.onAuthStateChange;

  // ── Sign in ───────────────────────────────────────────────────────────────

  /// Signs in with email + password.
  /// Returns the [Profile] on success, throws on failure.
  static Future<Profile> signIn({
    required String email,
    required String password,
  }) async {
    final res = await sb.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final uid = res.user?.id;
    if (uid == null) throw Exception('Login failed — no user returned.');

    // Fetch the profile row so the app has role + department immediately
    final profile = await _fetchProfile(uid);
    return profile;
  }

  // ── Sign out ──────────────────────────────────────────────────────────────

  static Future<void> signOut() => sb.auth.signOut();

  // ── Profile ───────────────────────────────────────────────────────────────

  /// Fetch profile for any uid.
  static Future<Profile> _fetchProfile(String uid) async {
    final data = await sb
        .from('profiles')
        .select()
        .eq('id', uid)
        .single();
    return Profile.fromMap(data);
  }

  /// Fetch and return the currently signed-in user's profile.
  static Future<Profile?> getMyProfile() async {
    final uid = currentUserId;
    if (uid == null) return null;
    return _fetchProfile(uid);
  }

  /// Update the current user's profile (name, department, avatar).
  static Future<void> updateProfile({
    String? fullName,
    String? department,
    String? avatarUrl,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw Exception('Not authenticated');
    await sb.from('profiles').update({
      'full_name': ?fullName,
      'department': ?department,
      'avatar_url': ?avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', uid);
  }
}
