import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/app.dart';
import 'app/di/providers.dart';
import 'core/storage/hive_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive database for offline user storage & pending sync queue
  try {
    await HiveStorageService.init();
  } catch (e) {
    debugPrint("HiveStorageService init error: $e");
  }

  // Load environment configuration
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("dotenv loading error: $e");
  }

  // Initialize Supabase if credentials are provided
  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

  if (supabaseUrl != null &&
      supabaseAnonKey != null &&
      !supabaseUrl.contains('your-supabase') &&
      !supabaseAnonKey.contains('your-supabase')) {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseAnonKey,
      );
    } catch (e) {
      debugPrint("Supabase initialization error: $e");
    }
  }

  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const AmaalApp(),
    ),
  );
}
