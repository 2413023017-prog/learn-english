import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/audio_helper.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';

class SpeakingScreen extends StatefulWidget {
  const SpeakingScreen({super.key});

  @override
  State<SpeakingScreen> createState() => _SpeakingScreenState();
}

class _SpeakingScreenState extends State<SpeakingScreen> {
  bool _isRecording = false;
  int _recordSeconds = 0;
  Timer? _timer;
  bool _hasRecorded = false;

  final String _promptSentence =
      "In my perspective, sustainable renewable energy is essential for addressing long-term climate challenges.";

  final List<String> _usefulPhrases = [
    "From my perspective...",
    "The primary factor is that...",
    "In addition to this...",
    "To conclude, I believe that...",
  ];

  void _toggleRecord() {
    if (_isRecording) {
      _timer?.cancel();
      setState(() {
        _isRecording = false;
        _hasRecorded = true;
      });
    } else {
      setState(() {
        _isRecording = true;
        _recordSeconds = 0;
        _hasRecorded = false;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => _recordSeconds++);
        if (_recordSeconds >= 30) {
          _toggleRecord();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speaking Fluency'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pronunciation & Spoken Practice',
                style: AppTypography.displayMedium.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 4),
              Text(
                'Read the target sentence aloud, practice intonation, and record your voice.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 20),

              // Target Prompt Card
              AppCard(
                padding: const EdgeInsets.all(20),
                color: AppColors.surface,
                borderColor: AppColors.secondary.withAlpha(90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TARGET SENTENCE',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.volume_up, color: AppColors.secondary),
                          onPressed: () => AudioHelper().speakWord(_promptSentence),
                          tooltip: 'Listen to native pronunciation',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '"$_promptSentence"',
                      style: AppTypography.titleSmall.copyWith(
                        fontSize: 16,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Useful Phrases
              Text(
                'Key Conversational Connectors',
                style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _usefulPhrases.map((phrase) {
                  return InkWell(
                    onTap: () => AudioHelper().speakWord(phrase),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.volume_up, size: 14, color: AppColors.secondary),
                          const SizedBox(width: 6),
                          Text(phrase, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              // Voice Recording Hub
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _toggleRecord,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: _isRecording ? AppColors.error : AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (_isRecording ? AppColors.error : AppColors.primary).withAlpha(80),
                              blurRadius: 20,
                              spreadRadius: _isRecording ? 6 : 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isRecording
                          ? 'Recording... 00:${_recordSeconds.toString().padLeft(2, '0')}'
                          : _hasRecorded
                              ? 'Voice Recorded (00:${_recordSeconds.toString().padLeft(2, '0')})'
                              : 'Tap microphone to start speaking',
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _isRecording ? AppColors.error : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Realistic Speech Evaluation Note
              if (_hasRecorded) ...[
                AppCard(
                  padding: const EdgeInsets.all(16),
                  color: AppColors.surfaceVariant,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.info_outline, size: 18, color: AppColors.secondary),
                          const SizedBox(width: 8),
                          Text(
                            'Speech Assessment Checklist',
                            style: AppTypography.titleSmall.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      _ChecklistRow(text: 'Pacing: Did you speak steadily without long pauses?'),
                      _ChecklistRow(text: 'Pronunciation: Did you articulate multi-syllable words (/səˈsteɪ.nə.bəl/)?'),
                      _ChecklistRow(text: 'Stress: Did you emphasize content words (energy, climate)?'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Save & Complete Practice',
                  icon: Icons.check,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Speaking session saved! Great practice!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  final String text;

  const _ChecklistRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_box_outlined, size: 16, color: AppColors.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppTypography.bodySmall),
          ),
        ],
      ),
    );
  }
}
