import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_config.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Initializes the Supabase client safely
  Future<void> initialize() async {
    try {
      if (AppConfig.isConfigured) {
        await Supabase.initialize(
          url: AppConfig.supabaseUrl,
          anonKey: AppConfig.supabaseAnonKey,
        );
        _isInitialized = true;
        debugPrint('[SupabaseService] Successfully connected to Supabase.');
      } else {
        debugPrint(
          '[SupabaseService] Running in local demo/seed mode with placeholder credentials.',
        );
      }
    } catch (e) {
      debugPrint('[SupabaseService] Initialization warning: $e');
    }
  }

  SupabaseClient? get client {
    if (_isInitialized) {
      return Supabase.instance.client;
    }
    return null;
  }

  User? get currentUser => client?.auth.currentUser;
  String? get currentUserId => currentUser?.id;
  bool get isAuthenticated => currentUser != null;
}
