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

  if (kIsWeb) {
    final href = html.window.location.href;
    if (href.contains('access_token=')) {
      final fragment = Uri.parse(href).fragment;
      final params = Uri.splitQueryString(fragment);
      final tokenType = params['type'] ?? '';

      if (tokenType == 'invite' || tokenType == 'recovery') {
        final accessToken = params['access_token'] ?? '';
        final refreshToken = params['refresh_token'] ?? '';

        if (accessToken.isNotEmpty && refreshToken.isNotEmpty) {
          try {
            // setSession requires the REFRESH token, not the access token
            await Supabase.instance.client.auth.setSession(refreshToken);
          } catch (e) {
            // ignore: avoid_print
            print('setSession error: $e');
          }
        }

        // Rewrite URL so go_router sees /set-password, not the token fragment
        html.window.history.replaceState(
          null,
          '',
          '${html.window.location.origin}/#/set-password',
        );
      }
    }
  }

  runApp(const MyApp());
}
