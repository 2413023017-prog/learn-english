import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_english/features/auth/presentation/providers/auth_provider.dart';
import 'package:learn_english/features/dashboard/data/dashboard_repository.dart';
import 'package:learn_english/features/dashboard/domain/dashboard_stats.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final user = ref.watch(authNotifierProvider).user;
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getDashboardStats(user?.id ?? 'demo-user');
});

final recentActivitiesProvider =
    FutureProvider<List<LearningActivityItem>>((ref) async {
  final user = ref.watch(authNotifierProvider).user;
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getRecentActivities(user?.id ?? 'demo-user');
});
