import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/models.dart';
import '../providers/learning_provider.dart';

class GrammarScreen extends ConsumerStatefulWidget {
  const GrammarScreen({super.key});

  @override
  ConsumerState<GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends ConsumerState<GrammarScreen> {
  Lesson? _selectedLesson;

  @override
  Widget build(BuildContext context) {
    final lessonsAsync = ref.watch(lessonsProvider((categoryId: 2, levelId: null)));

    if (_selectedLesson != null) {
      return _GrammarLessonDetailView(
        lesson: _selectedLesson!,
        onBack: () => setState(() => _selectedLesson = null),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grammar Master'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Master Sentence Structures',
                style: AppTypography.displayMedium.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 4),
              Text(
                'Clear formulas, contextual examples, and common mistake breakdowns.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 20),

              lessonsAsync.when(
                data: (lessons) {
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: lessons.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = lessons[index];
                      return AppCard(
                        onTap: () {
                          setState(() => _selectedLesson = item);
                        },
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withAlpha(25),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${index + 1}',
                                style: AppTypography.titleSmall.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: AppTypography.titleSmall.copyWith(fontSize: 16),
                                        ),
                                      ),
                                      LevelBadge(level: item.levelId),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.description,
                                    style: AppTypography.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.timer_outlined, size: 14, color: AppColors.textMuted),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${item.estimatedMinutes} mins',
                                        style: AppTypography.caption,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const LoadingStateView(message: 'Loading grammar lessons...'),
                error: (err, _) => ErrorStateView(message: err.toString()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrammarLessonDetailView extends ConsumerWidget {
  final Lesson lesson;
  final VoidCallback onBack;

  const _GrammarLessonDetailView({required this.lesson, required this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contentsAsync = ref.watch(lessonContentProvider(lesson.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
      ),
      body: SafeArea(
        child: contentsAsync.when(
          data: (contents) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      LevelBadge(level: lesson.levelId, isLarge: true),
                      const SizedBox(width: 10),
                      Text(
                        '${lesson.estimatedMinutes} minutes study',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  ...contents.map((section) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: AppCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  section.sectionType == 'formula'
                                      ? Icons.functions
                                      : section.sectionType == 'objective'
                                          ? Icons.flag_outlined
                                          : section.sectionType == 'example'
                                              ? Icons.lightbulb_outline
                                              : Icons.warning_amber_rounded,
                                  size: 20,
                                  color: section.sectionType == 'explanation'
                                      ? AppColors.error
                                      : AppColors.secondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  section.title,
                                  style: AppTypography.titleSmall.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            Text(
                              section.bodyMarkdown,
                              style: AppTypography.bodyMedium.copyWith(
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Mark as Completed',
                    icon: Icons.check_circle_outline,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lesson completed! 15 points earned.'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                      onBack();
                    },
                  ),
                ],
              ),
            );
          },
          loading: () => const LoadingStateView(message: 'Loading lesson contents...'),
          error: (err, _) => ErrorStateView(message: err.toString()),
        ),
      ),
    );
  }
}
