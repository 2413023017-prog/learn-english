import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/supabase_service.dart';
import '../domain/user_profile.dart';

class AuthRepository {
  final SupabaseService _supabaseService;

  AuthRepository({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  static const String _kLocalProfileKey = 'learn_english_local_profile';
  static const String _kOnboardingCompletedKey = 'learn_english_onboarding_done';

  /// Sign up user
  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String fullName,
    required String levelId,
    required String preferredLanguage,
  }) async {
    final client = _supabaseService.client;
    if (client != null) {
      final res = await client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'learning_level_id': levelId,
          'preferred_language': preferredLanguage,
        },
      );

      final user = res.user;
      if (user == null) {
        throw Exception('Signup completed, but no user returned. Check email confirmation settings.');
      }

      final profile = UserProfile(
        id: user.id,
        email: email,
        fullName: fullName,
        learningLevelId: levelId,
        preferredLanguage: preferredLanguage,
        createdAt: DateTime.now(),
      );

      await _cacheProfileLocally(profile);
      return profile;
    } else {
      // Offline / Local Demo mode
      final demoProfile = UserProfile(
        id: 'demo-user-001',
        email: email,
        fullName: fullName,
        learningLevelId: levelId,
        preferredLanguage: preferredLanguage,
        createdAt: DateTime.now(),
      );
      await _cacheProfileLocally(demoProfile);
      return demoProfile;
    }
  }

  /// Sign in user
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final client = _supabaseService.client;
    if (client != null) {
      final res = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = res.user;
      if (user == null) throw Exception('Sign in failed: invalid credentials');

      // Fetch profile record
      return await getProfile(user.id);
    } else {
      // Local fallback
      final cached = await getCachedProfile();
      if (cached != null && cached.email == email) {
        return cached;
      }
      final fallbackProfile = UserProfile(
        id: 'demo-user-001',
        email: email,
        fullName: 'Learner',
        learningLevelId: 'A1',
        preferredLanguage: 'id',
        createdAt: DateTime.now(),
      );
      await _cacheProfileLocally(fallbackProfile);
      return fallbackProfile;
    }
  }

  /// Fetch user profile from Supabase
  Future<UserProfile> getProfile(String userId) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        final data = await client
            .from('profiles')
            .select()
            .eq('id', userId)
            .maybeSingle();

        if (data != null) {
          final profile = UserProfile.fromJson(data);
          await _cacheProfileLocally(profile);
          return profile;
        }
      } catch (e) {
        debugPrint('[AuthRepository] Error fetching profile: $e');
      }
    }

    final cached = await getCachedProfile();
    return cached ??
        UserProfile(
          id: userId,
          email: 'student@learnenglish.app',
          fullName: 'Student Learner',
          learningLevelId: 'A1',
          createdAt: DateTime.now(),
        );
  }

  /// Update user profile
  Future<UserProfile> updateProfile(UserProfile updated) async {
    final client = _supabaseService.client;
    if (client != null) {
      await client
          .from('profiles')
          .update(updated.toJson())
          .eq('id', updated.id);
    }
    await _cacheProfileLocally(updated);
    return updated;
  }

  /// Sign out
  Future<void> signOut() async {
    final client = _supabaseService.client;
    if (client != null) {
      await client.auth.signOut();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLocalProfileKey);
  }

  /// Local caching
  Future<void> _cacheProfileLocally(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocalProfileKey, jsonEncode(profile.toJson()));
  }

  Future<UserProfile?> getCachedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_kLocalProfileKey);
    if (str != null) {
      try {
        return UserProfile.fromJson(jsonDecode(str) as Map<String, dynamic>);
      } catch (_) {}
    }
    return null;
  }

  Future<bool> isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kOnboardingCompletedKey) ?? false;
  }

  Future<void> setOnboardingDone(bool done) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingCompletedKey, done);
  }
}
