import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static const String _supabaseUrl = 'https://bmkevhummzlmyyankhif.supabase.co';
  static const String _supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJta2V2aHVtbXpsbXl5YW5raGlmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzEzMTE4ODcsImV4cCI6MjA4Njg4Nzg4N30.uVBVX8ADOrqRWgzyoNHShuKnoOdkgMeI2WQT-1kNGqg';

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );
  }

  static GoTrueClient get auth => client.auth;
  static SupabaseStorageClient get storage => client.storage;
}
