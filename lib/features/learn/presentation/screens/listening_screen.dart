import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/audio_helper.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';

class ListeningScreen extends StatefulWidget {
  const ListeningScreen({super.key});

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  bool _isPlaying = false;
  bool _showTranscript = false;
  int? _selectedAnswer;
  bool _hasAnswered = false;

  final String _audioTranscript =
      "Good morning, everyone, and welcome to Central University Library. Our facility is open daily from 7:00 AM until 10:00 PM. On the ground floor, you will find computer workstations and group study cubicles. If you need absolute silence for research, please proceed to the third floor, which is designated as a silent study zone. Remember that your student ID card serves as your library access pass.";

  final List<String> _options = [
    "From 8:00 AM to 8:00 PM",
    "From 7:00 AM to 10:00 PM",
    "From 9:00 AM to 5:00 PM",
    "24 hours continuous access",
  ];

  final int _correctOptionIndex = 1;

  void _togglePlay() async {
    if (_isPlaying) {
      await AudioHelper().stop();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isPlaying = true);
      await AudioHelper().speakWord(_audioTranscript);
      if (mounted) setState(() => _isPlaying = false);
    }
  }

  @override
  void dispose() {
    AudioHelper().stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Listening Comprehension'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'University Campus Orientation',
                style: AppTypography.displayMedium.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 4),
              Text(
                'Listen carefully to the campus counselor and answer the comprehension question.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 20),

              // Audio Player Card
              AppCard(
                color: AppColors.primary,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton.filled(
                          iconSize: 32,
                          icon: Icon(_isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded),
                          style: IconButton.styleFrom(backgroundColor: AppColors.secondary),
                          onPressed: _togglePlay,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isPlaying ? 'Playing Audio Track...' : 'Listen to Track (0:32)',
                                style: AppTypography.titleSmall.copyWith(color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Central Library Facilities Overview',
                                style: AppTypography.bodySmall.copyWith(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: _isPlaying ? null : 0.0,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondaryLight),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Question Section
              Text(
                'Comprehension Question',
                style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'What are the operating hours of Central University Library according to the announcement?',
                style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),

              // Options
              ...List.generate(_options.length, (index) {
                final isSelected = _selectedAnswer == index;
                Color borderColor = AppColors.border;
                Color bgColor = AppColors.surface;

                if (_hasAnswered) {
                  if (index == _correctOptionIndex) {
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
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    borderColor: borderColor,
                    color: bgColor,
                    onTap: _hasAnswered ? null : () => setState(() => _selectedAnswer = index),
                    child: Row(
                      children: [
                        Text(
                          String.fromCharCode(65 + index),
                          style: AppTypography.titleSmall.copyWith(
                            color: isSelected ? AppColors.secondary : AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            _options[index],
                            style: AppTypography.bodyMedium,
                          ),
                        ),
                        if (_hasAnswered && index == _correctOptionIndex)
                          const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                        if (_hasAnswered && isSelected && index != _correctOptionIndex)
                          const Icon(Icons.cancel, color: AppColors.error, size: 20),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              if (!_hasAnswered)
                AppButton(
                  label: 'Submit Answer',
                  onPressed: _selectedAnswer == null
                      ? null
                      : () {
                          setState(() {
                            _hasAnswered = true;
                            _showTranscript = true;
                          });
                        },
                ),

              // Transcript Reveal Section
              if (_hasAnswered) ...[
                const SizedBox(height: 16),
                AppCard(
                  padding: const EdgeInsets.all(16),
                  color: AppColors.surfaceVariant,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Audio Transcript',
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              _showTranscript ? Icons.expand_less : Icons.expand_more,
                            ),
                            onPressed: () => setState(() => _showTranscript = !_showTranscript),
                          ),
                        ],
                      ),
                      if (_showTranscript) ...[
                        const Divider(),
                        Text(
                          _audioTranscript,
                          style: AppTypography.bodyMedium.copyWith(height: 1.5),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
