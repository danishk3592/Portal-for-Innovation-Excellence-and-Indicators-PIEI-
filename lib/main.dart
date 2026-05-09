import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:innovation/app.dart';

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pzlpzsqcfowfhycvatne.supabase.co',
    anonKey: 'sb_publishable_ZMVu2_TcTz4NkDZv5q79DQ_7V9t6jsJ',
  );

  // ── Invite / recovery link handler ──────────────────────────────────────
  // When an invited user clicks the email link, the URL looks like:
  //   localhost:5000/#access_token=eyJ...&type=invite
  //
  // go_router 17 sees the fragment as a route path → assertion crash.
  //
  // Fix: BEFORE go_router starts, intercept the URL in main():
  //   1. Call getSessionFromUrl() so Supabase exchanges token → session
  //   2. Rewrite browser URL to localhost:5000/#/set-password (clean path)
  //   3. MyApp._hasAuthToken() now reads the session, not the URL fragment
  // ────────────────────────────────────────────────────────────────────────
  if (kIsWeb) {
    final href = html.window.location.href;
    if (href.contains('access_token=')) {
      final uri = Uri.parse(href);

      // Step 1: exchange token for session
      try {
        await Supabase.instance.client.auth.getSessionFromUrl(uri);
      } catch (_) {
        // Ignore — SetPasswordScreen will handle the error state
      }

      // Step 2: rewrite URL so go_router sees a clean path
      // We navigate to /set-password directly via history API —
      // no page reload, go_router never sees the token fragment
      html.window.history.replaceState(
        null,
        '',
        '${html.window.location.origin}/#/set-password',
      );
    }
  }

  runApp(const MyApp());
}
