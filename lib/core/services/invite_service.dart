import '../../core/services/supabase_client.dart';

class InviteService {
  /// Calls the `invite-user` Edge Function.
  /// Sends an invite email and pre-creates the profile row.
  static Future<void> inviteUser({
    required String email,
    required String fullName,
    required String role,
    required String department,
  }) async {
    final response = await sb.functions.invoke(
      'invite-user',
      body: {
        'email': email,
        'fullName': fullName,
        'role': role,
        'department': department,
      },
    );

    if (response.data != null) {
      final data = response.data as Map<String, dynamic>;
      if (data.containsKey('error')) {
        throw Exception(data['error'].toString());
      }
    }
  }

  /// Calls the `delete-user` Edge Function.
  /// Deletes from auth.users which cascades to profiles via FK.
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
