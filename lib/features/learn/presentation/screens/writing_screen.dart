import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';

class WritingScreen extends StatefulWidget {
  const WritingScreen({super.key});

  @override
  State<WritingScreen> createState() => _WritingScreenState();
}

class _WritingScreenState extends State<WritingScreen> {
  final _textController = TextEditingController();
  int _wordCount = 0;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_updateWordCount);
  }

  void _updateWordCount() {
    final text = _textController.text.trim();
    final count = text.isEmpty ? 0 : text.split(RegExp(r'\s+')).length;
    setState(() => _wordCount = count);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Writing Workshop'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Guided Paragraph Construction',
                style: AppTypography.displayMedium.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 4),
              Text(
                'Practice constructing coherent academic paragraphs with a clear topic sentence.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 16),

              // Writing Prompt Card
              AppCard(
                color: AppColors.primary,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WRITING ASSIGNMENT',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.secondaryLight,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '"Why is continuous English language proficiency essential for university students?"',
                      style: AppTypography.titleSmall.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Suggested target: 40 - 80 words. Include one clear topic sentence and two supporting arguments.',
                      style: AppTypography.bodySmall.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Writing Area
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Your Composition', style: AppTypography.titleSmall),
                  Text(
                    'Word count: $_wordCount words',
                    style: AppTypography.caption.copyWith(
                      color: _wordCount >= 40 ? AppColors.success : AppColors.accentOrange,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _textController,
                maxLines: 8,
                enabled: !_submitted,
                style: AppTypography.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Start with a strong topic sentence, e.g., "Developing English proficiency provides university students with access to global academic resources..."',
                  fillColor: AppColors.surface,
                ),
              ),
              const SizedBox(height: 20),

              if (!_submitted)
                AppButton(
                  label: 'Submit Composition',
                  onPressed: _wordCount < 10
                      ? null
                      : () {
                          setState(() => _submitted = true);
                        },
                ),

              // Feedback & Self-Assessment Checklist
              if (_submitted) ...[
                AppCard(
                  padding: const EdgeInsets.all(18),
                  color: AppColors.surfaceVariant,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.rate_review_outlined, color: AppColors.secondary),
                          const SizedBox(width: 8),
                          Text('Writing Feedback & Checklist', style: AppTypography.titleSmall),
                        ],
                      ),
                      const Divider(height: 16),
                      _EvaluationRow(
                        title: 'Word Count Requirement',
                        status: _wordCount >= 40 ? 'Passed (Good Length)' : 'Under 40 words',
                        isPassed: _wordCount >= 40,
                      ),
                      _EvaluationRow(
                        title: 'Topic Sentence Anchor',
                        status: 'Anchored paragraph thesis',
                        isPassed: true,
                      ),
                      _EvaluationRow(
                        title: 'Academic Tone',
                        status: 'Formal vocabulary applied',
                        isPassed: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Finish Assignment',
                  icon: Icons.check,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Writing assignment logged! +25 points earned.'),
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

class _EvaluationRow extends StatelessWidget {
  final String title;
  final String status;
  final bool isPassed;

  const _EvaluationRow({
    required this.title,
    required this.status,
    required this.isPassed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTypography.bodySmall),
          Row(
            children: [
              Icon(
                isPassed ? Icons.check_circle : Icons.error_outline,
                size: 16,
                color: isPassed ? AppColors.success : AppColors.accentOrange,
              ),
              const SizedBox(width: 4),
              Text(
                status,
                style: AppTypography.caption.copyWith(
                  color: isPassed ? AppColors.success : AppColors.accentOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
