import 'package:flutter/foundation.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import '../../core/services/supabase_client.dart';

class InviteService {
  static Future<void> inviteUser({
    required String email,
    required String fullName,
    required String role,
    required String department,
  }) async {
    // Dynamically build redirectTo so it works on localhost AND production
    String redirectTo = 'http://localhost:5000';
    if (kIsWeb) {
      redirectTo = html.window.location.origin;
    }

    final response = await sb.functions.invoke(
      'invite-user',
      body: {
        'email': email,
        'fullName': fullName,
        'role': role,
        'department': department,
        'redirectTo': redirectTo, // ← sends current app URL to edge function
      },
    );

    if (response.data != null) {
      final data = response.data as Map<String, dynamic>;
      if (data.containsKey('error')) {
        throw Exception(data['error'].toString());
      }
    }
  }

  // delete user stays exactly the same
  static Future<void> deleteUser(String userId) async {
    final response = await sb.functions.invoke(
      'delete-user',
      body: {'userId': userId},
    );

    if (response.data != null) {
      final data = response.data as Map<String, dynamic>;
      if (data.containsKey('error')) {
        throw Exception(data['error'].toString());
      }
    }
  }
}
