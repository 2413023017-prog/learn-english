enum QuizQuestionType {
  multipleChoice,
  fillBlank,
  matching,
  sentenceOrder,
  trueFalse,
  translation,
}

class QuizOption {
  final String id;
  final String text;
  final bool isCorrect;
  final String? matchPairKey;

  const QuizOption({
    required this.id,
    required this.text,
    this.isCorrect = false,
    this.matchPairKey,
  });

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      id: (json['id'] as String?) ?? '',
      text: json['option_text'] as String,
      isCorrect: (json['is_correct'] as bool?) ?? false,
      matchPairKey: json['match_pair_key'] as String?,
    );
  }
}

class QuizQuestion {
  final String id;
  final String prompt;
  final String explanation;
  final QuizQuestionType questionType;
  final List<QuizOption> options;
  final int points;

  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.explanation,
    required this.questionType,
    required this.options,
    this.points = 10,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json, List<QuizOption> options) {
    QuizQuestionType parseType(String typeStr) {
      switch (typeStr) {
        case 'fill_blank':
          return QuizQuestionType.fillBlank;
        case 'matching':
          return QuizQuestionType.matching;
        case 'sentence_order':
          return QuizQuestionType.sentenceOrder;
        case 'true_false':
          return QuizQuestionType.trueFalse;
        case 'translation':
          return QuizQuestionType.translation;
        default:
          return QuizQuestionType.multipleChoice;
      }
    }

    return QuizQuestion(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      explanation: (json['explanation'] as String?) ?? '',
      questionType: parseType(json['question_type'] as String? ?? 'multiple_choice'),
      options: options,
      points: (json['points'] as int?) ?? 10,
    );
  }
}

class QuizAttemptResult {
  final int totalQuestions;
  final int correctCount;
  final double scorePercentage;
  final List<QuizQuestion> incorrectQuestions;

  const QuizAttemptResult({
    required this.totalQuestions,
    required this.correctCount,
    required this.scorePercentage,
    required this.incorrectQuestions,
  });
}
