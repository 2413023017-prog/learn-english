import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_config.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import 'main_navigation_shell.dart';

class LearnEnglishApp extends ConsumerWidget {
  const LearnEnglishApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    Widget homeWidget;
    if (authState.status == AuthStatus.loading || authState.status == AuthStatus.initial) {
      homeWidget = const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else if (authState.status == AuthStatus.authenticated) {
      if (!authState.onboardingDone) {
        homeWidget = const OnboardingScreen();
      } else {
        homeWidget = const MainNavigationShell();
      }
    } else {
      homeWidget = const LoginScreen();
    }

    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: homeWidget,
    );
  }
}
