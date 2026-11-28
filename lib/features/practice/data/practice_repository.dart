import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../../core/network/supabase_service.dart';
import '../domain/quiz_models.dart';
import '../domain/flashcard_model.dart';

class PracticeRepository {
  final SupabaseService _supabaseService;

  PracticeRepository({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  static final List<QuizQuestion> _fallbackQuestions = [
    const QuizQuestion(
      id: '55555555-5555-5555-5555-555555555501',
      prompt: 'She _______ English lessons three times a week.',
      explanation: 'In present simple tense, third-person singular subjects (he, she, it) take verb forms ending in -s or -es ("takes").',
      questionType: QuizQuestionType.multipleChoice,
      options: [
        QuizOption(id: 'opt-1', text: 'take', isCorrect: false),
        QuizOption(id: 'opt-2', text: 'takes', isCorrect: true),
        QuizOption(id: 'opt-3', text: 'taking', isCorrect: false),
        QuizOption(id: 'opt-4', text: 'is take', isCorrect: false),
      ],
      points: 10,
    ),
    const QuizQuestion(
      id: '55555555-5555-5555-5555-555555555502',
      prompt: 'Solar panels provide a _______ source of clean energy that will not deplete natural resources.',
      explanation: '"Sustainable" describes energy sources that can be maintained without depleting natural reserves.',
      questionType: QuizQuestionType.fillBlank,
      options: [
        QuizOption(id: 'opt-5', text: 'sustainable', isCorrect: true),
        QuizOption(id: 'opt-6', text: 'ephemeral', isCorrect: false),
        QuizOption(id: 'opt-7', text: 'hesitant', isCorrect: false),
        QuizOption(id: 'opt-8', text: 'temporary', isCorrect: false),
      ],
      points: 10,
    ),
    const QuizQuestion(
      id: '55555555-5555-5555-5555-555555555503',
      prompt: 'The third floor of Central University Library is dedicated to group discussions.',
      explanation: 'False: The third floor is officially designated as a silent study zone for research.',
      questionType: QuizQuestionType.trueFalse,
      options: [
        QuizOption(id: 'opt-9', text: 'True', isCorrect: false),
        QuizOption(id: 'opt-10', text: 'False', isCorrect: true),
      ],
      points: 10,
    ),
    const QuizQuestion(
      id: '55555555-5555-5555-5555-555555555504',
      prompt: 'Arrange into a correct sentence: [university / he / every / attends / morning / the]',
      explanation: 'Standard English syntax follows Subject (He) + Verb (attends) + Object (the university) + Adverbial (every morning).',
      questionType: QuizQuestionType.sentenceOrder,
      options: [
        QuizOption(id: 'opt-11', text: 'He attends the university every morning.', isCorrect: true),
        QuizOption(id: 'opt-12', text: 'Every morning attends he the university.', isCorrect: false),
        QuizOption(id: 'opt-13', text: 'He the university every morning attends.', isCorrect: false),
      ],
      points: 10,
    ),
    const QuizQuestion(
      id: '55555555-5555-5555-5555-555555555505',
      prompt: 'Terjemahkan ke Bahasa Inggris: "Para ilmuwan bekerja sama untuk memecahkan masalah ini."',
      explanation: '"Collaborate" translates the academic concept of working together on research solutions.',
      questionType: QuizQuestionType.translation,
      options: [
        QuizOption(id: 'opt-14', text: 'Scientists collaborate to solve this problem.', isCorrect: true),
        QuizOption(id: 'opt-15', text: 'Scientists compete to solve this problem.', isCorrect: false),
        QuizOption(id: 'opt-16', text: 'Scientists hesitate solving this problem.', isCorrect: false),
      ],
      points: 10,
    ),
  ];

  static final List<Flashcard> _fallbackFlashcards = [
    Flashcard(
      id: 'fc-1',
      frontWord: 'Achieve',
      backMeaning: 'Mencapai / Meraih\n\nTo successfully reach a desired objective by effort.',
      phonetic: '/əˈtʃiːv/',
      partOfSpeech: 'verb',
      hint: 'Reaching a goal through hard work',
      exampleSentence: 'She worked hard to achieve her academic goals.',
      categoryTag: 'Education',
      nextReviewDate: DateTime.now(),
    ),
    Flashcard(
      id: 'fc-2',
      frontWord: 'Collaborate',
      backMeaning: 'Bekerja sama\n\nTo work jointly with others on an activity.',
      phonetic: '/kəˈlæb.ə.reɪt/',
      partOfSpeech: 'verb',
      hint: 'Working together in teams',
      exampleSentence: 'Scientists collaborate to find clean energy solutions.',
      categoryTag: 'Academic',
      nextReviewDate: DateTime.now(),
    ),
    Flashcard(
      id: 'fc-3',
      frontWord: 'Perseverance',
      backMeaning: 'Kegigihan / Ketekunan\n\nPersistence despite obstacles or delay.',
      phonetic: '/ˌpɜː.sɪˈvɪə.rəns/',
      partOfSpeech: 'noun',
      hint: 'Never giving up',
      exampleSentence: 'Success in language learning requires perseverance.',
      categoryTag: 'Personal Growth',
      nextReviewDate: DateTime.now(),
    ),
    Flashcard(
      id: 'fc-4',
      frontWord: 'Sustainable',
      backMeaning: 'Berkelanjutan\n\nAble to be maintained without harming nature.',
      phonetic: '/səˈsteɪ.nə.bəl/',
      partOfSpeech: 'adjective',
      hint: 'Eco-friendly and enduring',
      exampleSentence: 'Renewable energy provides a sustainable way to power cities.',
      categoryTag: 'Environment',
      nextReviewDate: DateTime.now(),
    ),
    Flashcard(
      id: 'fc-5',
      frontWord: 'Ubiquitous',
      backMeaning: 'Ada di mana-mana\n\nPresent or found everywhere at once.',
      phonetic: '/juːˈbɪk.wɪ.təs/',
      partOfSpeech: 'adjective',
      hint: 'Omnipresent and widespread',
      exampleSentence: 'Smartphones have become ubiquitous in modern society.',
      categoryTag: 'Technology',
      nextReviewDate: DateTime.now(),
    ),
  ];

  Future<List<QuizQuestion>> getQuizQuestions() async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        final qRes = await client.from('quiz_questions').select('*, quiz_options(*)');
        if (qRes.isNotEmpty) {
          return (qRes as List).map((row) {
            final options = (row['quiz_options'] as List)
                .map((opt) => QuizOption.fromJson(opt))
                .toList();
            return QuizQuestion.fromJson(row, options);
          }).toList();
        }
      } catch (e) {
        debugPrint('[PracticeRepository] Error loading quiz from Supabase: $e');
      }
    }
    return _fallbackQuestions;
  }

  Future<void> saveQuizAttempt({
    required String userId,
    required String quizTitle,
    required int totalQuestions,
    required int correctCount,
    required double scorePercentage,
    required int durationSeconds,
  }) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        await client.from('quiz_attempts').insert({
          'user_id': userId,
          'quiz_title': quizTitle,
          'total_questions': totalQuestions,
          'correct_count': correctCount,
          'score_percentage': scorePercentage,
          'duration_seconds': durationSeconds,
        });

        // Also log daily activity
        await client.from('daily_activities').insert({
          'user_id': userId,
          'activity_type': 'quiz',
          'duration_minutes': max(1, durationSeconds ~/ 60),
          'points_earned': correctCount * 10,
        });
      } catch (e) {
        debugPrint('[PracticeRepository] Error saving quiz attempt: $e');
      }
    }
  }

  Future<List<Flashcard>> getFlashcards() async {
    return _fallbackFlashcards;
  }

  /// SuperMemo SM-2 Spaced Repetition Algorithm
  Flashcard updateFlashcardSRS(Flashcard card, int rating) {
    int nextInterval;
    double nextEase;

    if (rating < 3) {
      // Again (failed)
      nextInterval = 1;
      nextEase = max(1.3, card.easeFactor - 0.2);
    } else {
      if (card.reviewCount == 0) {
        nextInterval = 1;
      } else if (card.reviewCount == 1) {
        nextInterval = 6;
      } else {
        nextInterval = (card.intervalDays * card.easeFactor).round();
      }

      // Rating adjustment
      if (rating == 3) {
        nextEase = max(1.3, card.easeFactor - 0.15);
      } else if (rating == 5) {
        nextEase = min(3.0, card.easeFactor + 0.15);
        nextInterval = (nextInterval * 1.3).round();
      } else {
        nextEase = card.easeFactor;
      }
    }

    final nextDate = DateTime.now().add(Duration(days: nextInterval));

    return card.copyWith(
      intervalDays: nextInterval,
      easeFactor: nextEase,
      reviewCount: card.reviewCount + 1,
      nextReviewDate: nextDate,
    );
  }
}
