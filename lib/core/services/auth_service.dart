import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_client.dart';
import '../models/models.dart';

class AuthService {
  static User? get currentUser => sb.auth.currentUser;
  static String? get currentUserId => currentUser?.id;
  static Stream<AuthState> get authStateChanges => sb.auth.onAuthStateChange;

  static Future<void> resetPassword(String email) async {
    await sb.auth.resetPasswordForEmail(
      email,
      redirectTo: 'http://localhost:5000/#/reset-password',
    );
  }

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

    // Fetch profile with a timeout so login never hangs forever
    return _fetchProfile(uid);
  }

  // ── Sign out ──────────────────────────────────────────────────────────────

  static Future<void> signOut() => sb.auth.signOut();

  // ── Profile ───────────────────────────────────────────────────────────────

  static Future<Profile> _fetchProfile(String uid) async {
    try {
      final data = await sb
          .from('profiles')
          .select()
          .eq('id', uid)
          .single()
          .timeout(
            const Duration(seconds: 8),
            onTimeout: () => throw Exception(
              'Profile fetch timed out. Check Supabase RLS policies on the profiles table.',
            ),
          );
      return Profile.fromMap(data);
    } catch (e) {
      // If profile fetch fails (RLS block, network, etc.)
      // return a minimal profile so the user still gets into the app
      final user = sb.auth.currentUser;
      final meta = user?.userMetadata ?? {};
      return Profile(
        id: uid,
        email: user?.email,
        fullName: meta['full_name'] as String?,
        role: meta['role'] as String? ?? 'student',
        department: meta['department'] as String?,
      );
    }
  }

  static Future<Profile?> getMyProfile() async {
    final uid = currentUserId;
    if (uid == null) return null;
    return _fetchProfile(uid);
  }

  static Future<void> updateProfile({
    String? fullName,
    String? department,
    String? avatarUrl,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw Exception('Not authenticated');

    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (fullName != null) updates['full_name'] = fullName;
    if (department != null) updates['department'] = department;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    await sb.from('profiles').update(updates).eq('id', uid);
  }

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
