import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_client.dart';
import '../models/models.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class AuthService {
  static User? get currentUser => sb.auth.currentUser;
  static String? get currentUserId => currentUser?.id;
  static Stream<AuthState> get authStateChanges => sb.auth.onAuthStateChange;

  static Future<void> resetPassword(String email) async {
    // Use set-password for the redirect — same screen handles both
    // type=invite (new user) and type=recovery (forgot password).
    // kIsWeb gives us the real origin at runtime so this works on any
    // deployment (localhost, staging, production) without hardcoding.
    String redirectTo = 'http://localhost:5000/#/set-password';
    if (kIsWeb) {
      // ignore: avoid_web_libraries_in_flutter
      redirectTo = '${html.window.location.origin}/#/set-password';
    }
    await sb.auth.resetPasswordForEmail(email, redirectTo: redirectTo);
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

  /// Changes the current user's password.
  ///
  /// [oldPassword] is re-authenticated first so Supabase is satisfied that
  /// this is a deliberate, authenticated change (not a stale-session update).
  /// Throws a descriptive [Exception] on any failure so the UI can surface it.
  static Future<void> updatePassword(
    String oldPassword,
    String newPassword,
  ) async {
    if (newPassword.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }

    final email = currentUser?.email;
    if (email == null) throw Exception('Not authenticated.');

    // Re-authenticate with the current password.  This refreshes the session
    // token, which Supabase requires before it will accept updateUser().
    try {
      await sb.auth.signInWithPassword(email: email, password: oldPassword);
    } on AuthException catch (e) {
      throw Exception('Current password is incorrect. (${e.message})');
    }

    // Now update to the new password.
    final res = await sb.auth.updateUser(UserAttributes(password: newPassword));
    if (res.user == null) {
      throw Exception('Password update failed — please try again.');
    }
  }
}
