class DashboardStats {
  final int streakDays;
  final int todayMinutesSpent;
  final int targetMinutes;
  final int vocabularyLearnedCount;
  final int totalLessonsCompleted;
  final double todayProgressPercentage;
  final String continueLessonTitle;
  final String continueLessonCategory;
  final double continueLessonProgress;

  const DashboardStats({
    this.streakDays = 3,
    this.todayMinutesSpent = 12,
    this.targetMinutes = 15,
    this.vocabularyLearnedCount = 42,
    this.totalLessonsCompleted = 8,
    this.todayProgressPercentage = 0.8,
    this.continueLessonTitle = 'Present Simple: Habits & Facts',
    this.continueLessonCategory = 'Grammar',
    this.continueLessonProgress = 0.65,
  });

  DashboardStats copyWith({
    int? streakDays,
    int? todayMinutesSpent,
    int? targetMinutes,
    int? vocabularyLearnedCount,
    int? totalLessonsCompleted,
    double? todayProgressPercentage,
    String? continueLessonTitle,
    String? continueLessonCategory,
    double? continueLessonProgress,
  }) {
    return DashboardStats(
      streakDays: streakDays ?? this.streakDays,
      todayMinutesSpent: todayMinutesSpent ?? this.todayMinutesSpent,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      vocabularyLearnedCount: vocabularyLearnedCount ?? this.vocabularyLearnedCount,
      totalLessonsCompleted: totalLessonsCompleted ?? this.totalLessonsCompleted,
      todayProgressPercentage: todayProgressPercentage ?? this.todayProgressPercentage,
      continueLessonTitle: continueLessonTitle ?? this.continueLessonTitle,
      continueLessonCategory: continueLessonCategory ?? this.continueLessonCategory,
      continueLessonProgress: continueLessonProgress ?? this.continueLessonProgress,
    );
  }
}

class LearningActivityItem {
  final String id;
  final String title;
  final String category;
  final int minutes;
  final DateTime timestamp;
  final int points;

  const LearningActivityItem({
    required this.id,
    required this.title,
    required this.category,
    required this.minutes,
    required this.timestamp,
    required this.points,
  });
}
