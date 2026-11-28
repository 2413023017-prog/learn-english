import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/user_profile.dart';
import '../../data/auth_repository.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading, error }

class AuthState {
  final AuthStatus status;
  final UserProfile? user;
  final String? errorMessage;
  final bool onboardingDone;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.onboardingDone = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    String? errorMessage,
    bool? onboardingDone,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  late final AuthRepository _repository;

  @override
  AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    Future.microtask(() => checkInitialState());
    return const AuthState();
  }

  Future<void> checkInitialState() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final onboardingDone = await _repository.isOnboardingDone();
      final cached = await _repository.getCachedProfile();

      if (cached != null) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: cached,
          onboardingDone: onboardingDone,
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          onboardingDone: onboardingDone,
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> signIn(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final profile = await _repository.signIn(email: email, password: password);
      final onboardingDone = await _repository.isOnboardingDone();
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: profile,
        onboardingDone: onboardingDone,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String levelId,
    required String preferredLanguage,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final profile = await _repository.signUp(
        email: email,
        password: password,
        fullName: fullName,
        levelId: levelId,
        preferredLanguage: preferredLanguage,
      );
      await _repository.setOnboardingDone(true);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: profile,
        onboardingDone: true,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<void> updateLearningLevel(String level) async {
    if (state.user != null) {
      final updated = state.user!.copyWith(learningLevelId: level);
      await _repository.updateProfile(updated);
      state = state.copyWith(user: updated);
    }
  }

  Future<void> completeOnboarding(String level, int targetMinutes) async {
    await _repository.setOnboardingDone(true);
    if (state.user != null) {
      final updated = state.user!.copyWith(learningLevelId: level);
      await _repository.updateProfile(updated);
      state = state.copyWith(user: updated, onboardingDone: true);
    } else {
      state = state.copyWith(onboardingDone: true);
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      user: null,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
