import 'package:supabase_flutter/supabase_flutter.dart';

// Use a getter instead of a final variable
// This ensures we always get the client AFTER initialization
SupabaseClient get sb => Supabase.instance.client;
