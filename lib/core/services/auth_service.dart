import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_client.dart';
import '../models/models.dart';

class AuthService {
  // ── Current session helpers ───────────────────────────────────────────────

  static User? get currentUser => sb.auth.currentUser;
  static String? get currentUserId => currentUser?.id;
  static Stream<AuthState> get authStateChanges => sb.auth.onAuthStateChange;

  // ── Sign in ───────────────────────────────────────────────────────────────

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
    return _fetchProfile(uid);
  }

  // ── Sign out ──────────────────────────────────────────────────────────────

  static Future<void> signOut() => sb.auth.signOut();

  // ── Profile ───────────────────────────────────────────────────────────────

  static Future<Profile> _fetchProfile(String uid) async {
    final data = await sb.from('profiles').select().eq('id', uid).single();
    return Profile.fromMap(data);
  }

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

    // Build the map only with non-null values
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (fullName != null) updates['full_name'] = fullName;
    if (department != null) updates['department'] = department;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    await sb.from('profiles').update(updates).eq('id', uid);
  }

  // ── Password ──────────────────────────────────────────────────────────────

  /// Updates the password for the currently signed-in user.
  /// Supabase handles this via the auth API — no old password needed
  /// (the user is already authenticated via their session token).
  static Future<void> updatePassword(String newPassword) async {
    if (newPassword.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }
    final res = await sb.auth.updateUser(UserAttributes(password: newPassword));
    if (res.user == null) {
      throw Exception('Password update failed — please try again.');
    }
  }
}
