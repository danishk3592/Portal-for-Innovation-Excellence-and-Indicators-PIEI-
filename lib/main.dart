import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:innovation/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    // 🔑 Replace these with your actual Supabase project values.
    // Find them at: https://supabase.com/dashboard → project → Settings → API
    url: 'https://pzlpzsqcfowfhycvatne.supabase.co',
    anonKey: 'sb_publishable_ZMVu2_TcTz4NkDZv5q79DQ_7V9t6jsJ',
  );

  runApp(const MyApp());
}
