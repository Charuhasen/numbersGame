import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Supabase project credentials loaded from `.env` at the project root.
///
/// Setup:
///   1. Copy `.env.example` to `.env`
///   2. Fill in your Supabase URL and anon key (Dashboard → Settings → API)
///   3. Run `flutter run`
class SupabaseConfig {
  SupabaseConfig._();

  static String get url => dotenv.env['SUPABASE_URL']!;
  static String get anonKey => dotenv.env['SUPABASE_ANON_KEY']!;
}
