import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  final Function(int)? onNavigateTab;

  const DashboardScreen({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.user;
    final statsAsync = ref.watch(dashboardStatsProvider);
    final activitiesAsync = ref.watch(recentActivitiesProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(dashboardStatsProvider);
            ref.invalidate(recentActivitiesProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header: Greeting & Profile Level
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.fullName ?? 'Student Learner',
                          style: AppTypography.titleLarge.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        StreakBadge(
                          streakDays: statsAsync.value?.streakDays ?? 3,
                        ),
                        const SizedBox(width: 8),
                        LevelBadge(
                          level: user?.learningLevelId ?? 'A1',
                          isLarge: true,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 2. Daily Goal Progress Card
                statsAsync.when(
                  data: (stats) => AppCard(
                    padding: const EdgeInsets.all(20),
                    color: AppColors.primary,
                    borderColor: Colors.transparent,
                    child: Row(
                      children: [
                        CircularPercentIndicator(
                          radius: 46.0,
                          lineWidth: 9.0,
                          animation: true,
                          percent: stats.todayProgressPercentage,
                          center: Text(
                            '${(stats.todayProgressPercentage * 100).toInt()}%',
                            style: AppTypography.titleSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          circularStrokeCap: CircularStrokeCap.round,
                          progressColor: AppColors.secondaryLight,
                          backgroundColor: Colors.white.withAlpha(35),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.accentOrange,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'DAILY TARGET',
                                  style: AppTypography.caption.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${stats.todayMinutesSpent} of ${stats.targetMinutes} mins completed',
                                style: AppTypography.titleSmall.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                stats.todayProgressPercentage >= 1.0
                                    ? 'Daily goal reached! Keep going!'
                                    : 'Only ${stats.targetMinutes - stats.todayMinutesSpent} mins left to maintain streak',
                                style: AppTypography.bodySmall.copyWith(
                                  color: Colors.white.withAlpha(200),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  loading: () => const SizedBox(
                    height: 110,
                    child: LoadingStateView(),
                  ),
                  error: (err, _) => ErrorStateView(message: err.toString()),
                ),
                const SizedBox(height: 20),

                // 3. Quick Stats Grid (Total Time, Vocab, Completed)
                if (statsAsync.value != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _StatMiniCard(
                          icon: Icons.menu_book_rounded,
                          iconColor: AppColors.secondary,
                          value: '${statsAsync.value!.vocabularyLearnedCount}',
                          label: 'Words Mastered',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatMiniCard(
                          icon: Icons.check_circle_outline,
                          iconColor: AppColors.success,
                          value: '${statsAsync.value!.totalLessonsCompleted}',
                          label: 'Lessons Done',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatMiniCard(
                          icon: Icons.local_fire_department,
                          iconColor: AppColors.accentOrange,
                          value: '${statsAsync.value!.streakDays}d',
                          label: 'Streak',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],

                // 4. Continue Learning Hero Section
                Text(
                  'Continue Learning',
                  style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withAlpha(25),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              statsAsync.value?.continueLessonCategory ?? 'Grammar',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${((statsAsync.value?.continueLessonProgress ?? 0.65) * 100).toInt()}% Done',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        statsAsync.value?.continueLessonTitle ?? 'Present Simple: Habits & Facts',
                        style: AppTypography.titleSmall.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearPercentIndicator(
                        padding: EdgeInsets.zero,
                        lineHeight: 8.0,
                        percent: statsAsync.value?.continueLessonProgress ?? 0.65,
                        backgroundColor: AppColors.border,
                        progressColor: AppColors.secondary,
                        barRadius: const Radius.circular(4),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Resume Lesson',
                              icon: Icons.play_arrow_rounded,
                              height: 44,
                              onPressed: () {
                                if (onNavigateTab != null) onNavigateTab!(1); // Go to Learn
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 5. Six Core Categories Quick Access
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Learning Modules',
                      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                    ),
                    TextButton(
                      onPressed: () {
                        if (onNavigateTab != null) onNavigateTab!(1); // Learn tab
                      },
                      child: Text(
                        'View All',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.95,
                  children: [
                    _CategoryGridCard(
                      icon: Icons.translate,
                      title: 'Vocabulary',
                      color: const Color(0xFF3B82F6),
                      onTap: () => onNavigateTab?.call(1),
                    ),
                    _CategoryGridCard(
                      icon: Icons.rule,
                      title: 'Grammar',
                      color: const Color(0xFF10B981),
                      onTap: () => onNavigateTab?.call(1),
                    ),
                    _CategoryGridCard(
                      icon: Icons.headphones,
                      title: 'Listening',
                      color: const Color(0xFFF59E0B),
                      onTap: () => onNavigateTab?.call(1),
                    ),
                    _CategoryGridCard(
                      icon: Icons.mic,
                      title: 'Speaking',
                      color: const Color(0xFFEC4899),
                      onTap: () => onNavigateTab?.call(1),
                    ),
                    _CategoryGridCard(
                      icon: Icons.menu_book,
                      title: 'Reading',
                      color: const Color(0xFF8B5CF6),
                      onTap: () => onNavigateTab?.call(1),
                    ),
                    _CategoryGridCard(
                      icon: Icons.edit_note,
                      title: 'Writing',
                      color: const Color(0xFF06B6D4),
                      onTap: () => onNavigateTab?.call(1),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 6. Recent Learning Activities
                Text(
                  'Recent Activities',
                  style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                activitiesAsync.when(
                  data: (activities) {
                    if (activities.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.history,
                        title: 'No activity yet',
                        description: 'Complete your first lesson or quiz to see your progress here.',
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activities.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final act = activities[index];
                        return AppCard(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: AppColors.success,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      act.title,
                                      style: AppTypography.titleSmall.copyWith(fontSize: 14),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${act.minutes} minutes • ${act.category}',
                                      style: AppTypography.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.accentLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '+${act.points} pts',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.accentOrange,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const LoadingStateView(),
                  error: (err, _) => ErrorStateView(message: err.toString()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatMiniCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatMiniCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.titleMedium.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(fontSize: 10),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _CategoryGridCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _CategoryGridCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTypography.titleSmall.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
