import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static Future<void> initialize() async {
    String? url;
    String? anonKey;

    if (kIsWeb) {
      // For web builds, try to load from environment variables or use fallback
      url = const String.fromEnvironment('SUPABASE_PROJECT_URL',
          defaultValue: 'https://idvrnrvqvdzppvzbbtgj.supabase.co');
      anonKey = const String.fromEnvironment('SUPABASE_ANON_PUBLIC_KEY',
          defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlkdnJucnZxdmR6cHB2emJidGdqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ4MzIzMTksImV4cCI6MjA4MDQwODMxOX0.JNi8HXhzk6UP9e32p1zaFi03NSy4zKdMTyZgHP8Hcuc');
    } else {
      // For mobile/desktop, load from .env file
      await dotenv.load();
      url = dotenv.env['SUPABASE_PROJECT_URL'];
      anonKey = dotenv.env['SUPABASE_ANON_PUBLIC_KEY'];
    }

    if (url == null || url.isEmpty || anonKey == null || anonKey.isEmpty) {
      throw Exception('Supabase credentials not found. Please check your configuration.');
    }

    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }
  
  static SupabaseClient get client => Supabase.instance.client;
}
