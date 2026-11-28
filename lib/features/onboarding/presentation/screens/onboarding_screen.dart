import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _currentStep = 0;
  String _selectedLevel = 'B1';
  int _selectedMinutes = 15;

  final List<Map<String, dynamic>> _levelOptions = [
    {
      'id': 'A1',
      'title': 'Beginner (A1)',
      'desc': 'Familiar everyday phrases, basic introductions, simple questions.',
    },
    {
      'id': 'A2',
      'title': 'Elementary (A2)',
      'desc': 'Direct exchanges of information on routine matters and hobbies.',
    },
    {
      'id': 'B1',
      'title': 'Intermediate (B1)',
      'desc': 'Express thoughts on familiar topics, school, work, and plans.',
    },
    {
      'id': 'B2',
      'title': 'Upper Intermediate (B2)',
      'desc': 'Technical discussions, fluent conversation with native speakers.',
    },
    {
      'id': 'C1',
      'title': 'Advanced (C1)',
      'desc': 'Express ideas fluently, understand complex academic texts.',
    },
    {
      'id': 'C2',
      'title': 'Proficient (C2)',
      'desc': 'Effortlessly master nuanced expressions and academic mastery.',
    },
  ];

  final List<Map<String, dynamic>> _goalOptions = [
    {'title': 'Casual', 'minutes': 10, 'words': '5 words / day', 'icon': Icons.coffee_outlined},
    {'title': 'Regular', 'minutes': 15, 'words': '10 words / day', 'icon': Icons.timer_outlined},
    {'title': 'Serious', 'minutes': 25, 'words': '15 words / day', 'icon': Icons.bolt_outlined},
    {'title': 'Intensive', 'minutes': 40, 'words': '25 words / day', 'icon': Icons.rocket_launch_outlined},
  ];

  void _finishOnboarding() async {
    await ref
        .read(authNotifierProvider.notifier)
        .completeOnboarding(_selectedLevel, _selectedMinutes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress Bar
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: _currentStep == 1 ? AppColors.secondary : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (_currentStep == 0) ...[
                Text(
                  'What is your English level?',
                  style: AppTypography.displayMedium.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose your starting point. You can adjust this anytime in your profile.',
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    itemCount: _levelOptions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _levelOptions[index];
                      final isSelected = _selectedLevel == item['id'];

                      return AppCard(
                        borderColor: isSelected ? AppColors.secondary : AppColors.border,
                        color: isSelected ? AppColors.secondary.withAlpha(15) : AppColors.surface,
                        onTap: () {
                          setState(() => _selectedLevel = item['id']);
                        },
                        child: Row(
                          children: [
                            LevelBadge(level: item['id'], isLarge: true),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['title'],
                                    style: AppTypography.titleSmall.copyWith(
                                      color: isSelected ? AppColors.secondaryDark : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['desc'],
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Radio<String>(
                              value: item['id'],
                              groupValue: _selectedLevel,
                              activeColor: AppColors.secondary,
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedLevel = val);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Continue',
                  icon: Icons.arrow_forward,
                  onPressed: () => setState(() => _currentStep = 1),
                ),
              ] else ...[
                Text(
                  'Set your daily learning goal',
                  style: AppTypography.displayMedium.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  'Consistency is the key to mastering English fluency.',
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.separated(
                    itemCount: _goalOptions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = _goalOptions[index];
                      final isSelected = _selectedMinutes == item['minutes'];

                      return AppCard(
                        borderColor: isSelected ? AppColors.secondary : AppColors.border,
                        color: isSelected ? AppColors.secondary.withAlpha(15) : AppColors.surface,
                        onTap: () {
                          setState(() => _selectedMinutes = item['minutes']);
                        },
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.secondary.withAlpha(30)
                                    : AppColors.surfaceVariant,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item['icon'] as IconData,
                                color: isSelected ? AppColors.secondary : AppColors.textSecondary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${item['title']} (${item['minutes']} mins / day)',
                                    style: AppTypography.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['words'] as String,
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.accentOrange,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Radio<int>(
                              value: item['minutes'] as int,
                              groupValue: _selectedMinutes,
                              activeColor: AppColors.secondary,
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedMinutes = val);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: AppButton(
                        label: 'Back',
                        variant: AppButtonVariant.outline,
                        onPressed: () => setState(() => _currentStep = 0),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        label: 'Start Learning',
                        icon: Icons.check,
                        onPressed: _finishOnboarding,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
