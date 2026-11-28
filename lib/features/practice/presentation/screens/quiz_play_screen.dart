import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/practice_repository.dart';
import '../../domain/quiz_models.dart';

class QuizPlayScreen extends ConsumerStatefulWidget {
  const QuizPlayScreen({super.key});

  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen> {
  final PracticeRepository _repo = PracticeRepository();
  List<QuizQuestion> _questions = [];
  bool _isLoading = true;
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  bool _isAnswerSubmitted = false;
  int _correctCount = 0;
  final List<QuizQuestion> _wrongQuestions = [];
  bool _isQuizCompleted = false;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    final questions = await _repo.getQuizQuestions();
    setState(() {
      _questions = questions;
      _isLoading = false;
    });
  }

  void _submitAnswer() {
    if (_selectedOptionIndex == null) return;

    final currentQ = _questions[_currentIndex];
    final selectedOpt = currentQ.options[_selectedOptionIndex!];

    setState(() {
      _isAnswerSubmitted = true;
      if (selectedOpt.isCorrect) {
        _correctCount++;
      } else {
        _wrongQuestions.add(currentQ);
      }
    });
  }

  void _nextQuestion() async {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
        _isAnswerSubmitted = false;
      });
    } else {
      // Quiz Finished!
      final user = ref.read(authNotifierProvider).user;
      final pct = (_correctCount / _questions.length) * 100;

      await _repo.saveQuizAttempt(
        userId: user?.id ?? 'demo-user',
        quizTitle: 'Comprehensive English Challenge',
        totalQuestions: _questions.length,
        correctCount: _correctCount,
        scorePercentage: pct,
        durationSeconds: 120,
      );

      setState(() {
        _isQuizCompleted = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_isQuizCompleted) {
      return _buildResultsView();
    }

    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_currentIndex + 1} of ${_questions.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.border,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Question Type Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  question.questionType.name.toUpperCase(),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Prompt Text
              Text(
                question.prompt,
                style: AppTypography.titleMedium.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // Options List
              ...List.generate(question.options.length, (index) {
                final option = question.options[index];
                final isSelected = _selectedOptionIndex == index;

                Color borderColor = AppColors.border;
                Color bgColor = AppColors.surface;

                if (_isAnswerSubmitted) {
                  if (option.isCorrect) {
                    borderColor = AppColors.success;
                    bgColor = AppColors.successLight.withAlpha(60);
                  } else if (isSelected) {
                    borderColor = AppColors.error;
                    bgColor = AppColors.errorLight.withAlpha(60);
                  }
                } else if (isSelected) {
                  borderColor = AppColors.secondary;
                  bgColor = AppColors.secondary.withAlpha(20);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    borderColor: borderColor,
                    color: bgColor,
                    onTap: _isAnswerSubmitted
                        ? null
                        : () => setState(() => _selectedOptionIndex = index),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.secondary : AppColors.surfaceVariant,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            String.fromCharCode(65 + index),
                            style: AppTypography.titleSmall.copyWith(
                              fontSize: 14,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            option.text,
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (_isAnswerSubmitted && option.isCorrect)
                          const Icon(Icons.check_circle, color: AppColors.success, size: 22),
                        if (_isAnswerSubmitted && isSelected && !option.isCorrect)
                          const Icon(Icons.cancel, color: AppColors.error, size: 22),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Pedagogical Explanation Box
              if (_isAnswerSubmitted) ...[
                AppCard(
                  padding: const EdgeInsets.all(16),
                  color: AppColors.surfaceVariant,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.lightbulb_outline, size: 20, color: AppColors.accentOrange),
                          const SizedBox(width: 8),
                          Text(
                            'Pedagogical Explanation',
                            style: AppTypography.titleSmall.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        question.explanation,
                        style: AppTypography.bodyMedium.copyWith(height: 1.45),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Action Button
              AppButton(
                label: !_isAnswerSubmitted
                    ? 'Check Answer'
                    : (_currentIndex + 1 < _questions.length ? 'Next Question' : 'View Results'),
                icon: _isAnswerSubmitted ? Icons.arrow_forward : Icons.check,
                onPressed: _selectedOptionIndex == null
                    ? null
                    : (!_isAnswerSubmitted ? _submitAnswer : _nextQuestion),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsView() {
    final pct = ((_correctCount / _questions.length) * 100).toInt();

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Assessment Results')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: pct >= 70 ? AppColors.successLight : AppColors.accentLight,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$pct%',
                      style: AppTypography.displayLarge.copyWith(
                        color: pct >= 70 ? AppColors.success : AppColors.accentOrange,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                pct >= 70 ? 'Excellent Performance!' : 'Good Effort! Keep Practicing',
                style: AppTypography.displayMedium.copyWith(fontSize: 22),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'You answered $_correctCount of ${_questions.length} questions correctly.',
                style: AppTypography.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              if (_wrongQuestions.isNotEmpty) ...[
                Text(
                  'Review Incorrect Concepts (${_wrongQuestions.length})',
                  style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                ..._wrongQuestions.map((q) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(q.prompt, style: AppTypography.titleSmall.copyWith(fontSize: 14)),
                          const SizedBox(height: 6),
                          Text(
                            'Explanation: ${q.explanation}',
                            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ],

              AppButton(
                label: 'Finish & Return to Practice',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
