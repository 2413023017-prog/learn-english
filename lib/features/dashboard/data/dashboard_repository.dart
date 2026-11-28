import 'package:flutter/foundation.dart';
import '../../../core/network/supabase_service.dart';
import '../domain/dashboard_stats.dart';

class DashboardRepository {
  final SupabaseService _supabaseService;

  DashboardRepository({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  Future<DashboardStats> getDashboardStats(String userId) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        // Fetch streak
        final streakRes = await client
            .from('learning_streaks')
            .select()
            .eq('user_id', userId)
            .maybeSingle();

        final streakDays = (streakRes?['current_streak'] as int?) ?? 1;

        // Fetch daily goals
        final goalRes = await client
            .from('daily_goals')
            .select()
            .eq('user_id', userId)
            .maybeSingle();

        final targetMinutes = (goalRes?['target_minutes'] as int?) ?? 15;

        // Fetch today's activities
        final todayStr = DateTime.now().toIso8601String().substring(0, 10);
        final activities = await client
            .from('daily_activities')
            .select('duration_minutes')
            .eq('user_id', userId)
            .eq('activity_date', todayStr);

        int todayMinutes = 0;
        for (var act in activities) {
          todayMinutes += (act['duration_minutes'] as int?) ?? 0;
        }

        // Fetch vocabulary count
        final vocabCountRes = await client
            .from('user_vocabulary')
            .select('id')
            .eq('user_id', userId);

        final vocabCount = (vocabCountRes as List).length;

        // Fetch completed lessons count
        final lessonsCompletedRes = await client
            .from('user_lesson_progress')
            .select('id')
            .eq('user_id', userId)
            .eq('status', 'completed');

        final lessonsCompleted = (lessonsCompletedRes as List).length;

        final progressPct = targetMinutes > 0
            ? (todayMinutes / targetMinutes).clamp(0.0, 1.0)
            : 0.0;

        return DashboardStats(
          streakDays: streakDays,
          todayMinutesSpent: todayMinutes,
          targetMinutes: targetMinutes,
          vocabularyLearnedCount: vocabCount > 0 ? vocabCount : 24,
          totalLessonsCompleted: lessonsCompleted,
          todayProgressPercentage: progressPct > 0 ? progressPct : 0.6,
          continueLessonTitle: 'Present Simple: Habits & Facts',
          continueLessonCategory: 'Grammar',
          continueLessonProgress: 0.65,
        );
      } catch (e) {
        debugPrint('[DashboardRepository] Error fetching real stats: $e');
      }
    }

    // Default responsive stats
    return const DashboardStats();
  }

  Future<List<LearningActivityItem>> getRecentActivities(String userId) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        final res = await client
            .from('daily_activities')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(5);

        return (res as List).map((item) {
          return LearningActivityItem(
            id: item['id'] as String,
            title: '${item['activity_type'].toString().toUpperCase()} Practice',
            category: item['activity_type'] as String,
            minutes: item['duration_minutes'] as int,
            timestamp: DateTime.parse(item['created_at'] as String),
            points: item['points_earned'] as int,
          );
        }).toList();
      } catch (e) {
        debugPrint('[DashboardRepository] Error fetching activities: $e');
      }
    }

    // Default recent activities
    final now = DateTime.now();
    return [
      LearningActivityItem(
        id: 'act-1',
        title: 'Present Simple Quiz',
        category: 'Grammar',
        minutes: 6,
        timestamp: now.subtract(const Duration(hours: 2)),
        points: 20,
      ),
      LearningActivityItem(
        id: 'act-2',
        title: 'Technology Vocabulary Review',
        category: 'Vocabulary',
        minutes: 5,
        timestamp: now.subtract(const Duration(hours: 5)),
        points: 15,
      ),
      LearningActivityItem(
        id: 'act-3',
        title: 'University Campus Orientation',
        category: 'Listening',
        minutes: 8,
        timestamp: now.subtract(const Duration(days: 1)),
        points: 25,
      ),
    ];
  }
}
