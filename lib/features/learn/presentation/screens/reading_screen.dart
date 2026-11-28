import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/audio_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';

class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  int? _selectedAnswer;
  bool _submitted = false;

  void _showWordLookup(String word, String phonetic, String indonesian, String definition) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(word, style: AppTypography.titleLarge),
                      Text(phonetic, style: AppTypography.bodySmall.copyWith(color: AppColors.secondary)),
                    ],
                  ),
                  IconButton.filled(
                    icon: const Icon(Icons.volume_up),
                    style: IconButton.styleFrom(backgroundColor: AppColors.secondary),
                    onPressed: () => AudioHelper().speakWord(word),
                  ),
                ],
              ),
              const Divider(height: 20),
              Text('Indonesian Translation', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700)),
              Text(indonesian, style: AppTypography.titleSmall.copyWith(color: AppColors.primary)),
              const SizedBox(height: 10),
              Text('Definition', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700)),
              Text(definition, style: AppTypography.bodyMedium),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading Comprehension'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const LevelBadge(level: 'B1', isLarge: true),
                  const SizedBox(width: 10),
                  Text('Passage Length: ~150 words', style: AppTypography.bodySmall),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'The Evolution of Modern Communication',
                style: AppTypography.displayMedium.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 16),

              // Passage Text Container
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Over the past two decades, the landscape of interpersonal communication has transformed at an unprecedented speed. Prior to the widespread adoption of smartphones and high-speed internet, long-distance communication relied predominantly on postal correspondence and fixed-line telephony.',
                      style: AppTypography.bodyLarge.copyWith(height: 1.6),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Today, digital platforms allow real-time collaborative exchanges across continents within milliseconds. While this technological integration empowers students to access knowledge instantaneously, educational psychologists emphasize the importance of maintaining meaningful face-to-face dialogues to foster genuine empathy.',
                      style: AppTypography.bodyLarge.copyWith(height: 1.6),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    Text(
                      'Tap to inspect key vocabulary:',
                      style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('predominantly'),
                          onPressed: () => _showWordLookup(
                            'predominantly',
                            '/prɪˈdɒm.ɪ.nənt.li/',
                            'Sebagian besar / Terutama',
                            'Mainly; for the most part.',
                          ),
                        ),
                        ActionChip(
                          label: const Text('collaborative'),
                          onPressed: () => _showWordLookup(
                            'collaborative',
                            '/kəˈlæb.ər.ə.tɪv/',
                            'Kolaboratif / Bersama-sama',
                            'Produced or conducted by two or more parties working together.',
                          ),
                        ),
                        ActionChip(
                          label: const Text('empathy'),
                          onPressed: () => _showWordLookup(
                            'empathy',
                            '/ˈem.pə.θi/',
                            'Empati',
                            'The ability to understand and share the feelings of another.',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Comprehension Question
              Text(
                'Reading Comprehension Check',
                style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'According to the passage, why do educational psychologists emphasize face-to-face dialogue?',
                style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 14),

              ...[
                'To reduce reliance on postal correspondence',
                'To foster genuine human empathy',
                'To decrease international internet speeds',
                'To prevent students from accessing digital libraries',
              ].asMap().entries.map((entry) {
                final idx = entry.key;
                final text = entry.value;
                final isSelected = _selectedAnswer == idx;
                final isCorrect = idx == 1;

                Color borderColor = AppColors.border;
                Color bgColor = AppColors.surface;

                if (_submitted) {
                  if (isCorrect) {
                    borderColor = AppColors.success;
                    bgColor = AppColors.successLight.withAlpha(50);
                  } else if (isSelected) {
                    borderColor = AppColors.error;
                    bgColor = AppColors.errorLight.withAlpha(50);
                  }
                } else if (isSelected) {
                  borderColor = AppColors.secondary;
                  bgColor = AppColors.secondary.withAlpha(15);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    borderColor: borderColor,
                    color: bgColor,
                    onTap: _submitted ? null : () => setState(() => _selectedAnswer = idx),
                    child: Row(
                      children: [
                        Text(
                          String.fromCharCode(65 + idx),
                          style: AppTypography.titleSmall.copyWith(
                            color: isSelected ? AppColors.secondary : AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(text, style: AppTypography.bodyMedium)),
                        if (_submitted && isCorrect)
                          const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                        if (_submitted && isSelected && !isCorrect)
                          const Icon(Icons.cancel, color: AppColors.error, size: 20),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              if (!_submitted)
                AppButton(
                  label: 'Submit Answer',
                  onPressed: _selectedAnswer == null ? null : () => setState(() => _submitted = true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
