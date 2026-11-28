import 'package:flutter_test/flutter_test.dart';
import 'package:learn_english/features/practice/data/practice_repository.dart';
import 'package:learn_english/features/practice/domain/flashcard_model.dart';

void main() {
  group('SuperMemo SM-2 Spaced Repetition Engine Tests', () {
    late PracticeRepository repository;
    late Flashcard initialCard;

    setUp(() {
      repository = PracticeRepository();
      initialCard = Flashcard(
        id: 'test-card-1',
        frontWord: 'Perseverance',
        backMeaning: 'Kegigihan',
        exampleSentence: 'Success in language learning requires perseverance.',
        categoryTag: 'Education',
        intervalDays: 1,
        easeFactor: 2.5,
        reviewCount: 0,
        nextReviewDate: DateTime.now(),
      );
    });

    test('First review with rating 4 (Good) sets interval to 1 day', () {
      final updated = repository.updateFlashcardSRS(initialCard, 4);

      expect(updated.intervalDays, equals(1));
      expect(updated.reviewCount, equals(1));
      expect(updated.easeFactor, equals(2.5));
    });

    test('Second review with rating 4 (Good) sets interval to 6 days', () {
      final cardReview1 = initialCard.copyWith(reviewCount: 1, intervalDays: 1);
      final updated = repository.updateFlashcardSRS(cardReview1, 4);

      expect(updated.intervalDays, equals(6));
      expect(updated.reviewCount, equals(2));
      expect(updated.easeFactor, equals(2.5));
    });

    test('Third review with rating 4 (Good) applies ease factor multiplier', () {
      final cardReview2 = initialCard.copyWith(reviewCount: 2, intervalDays: 6, easeFactor: 2.5);
      final updated = repository.updateFlashcardSRS(cardReview2, 4);

      // 6 * 2.5 = 15 days
      expect(updated.intervalDays, equals(15));
      expect(updated.reviewCount, equals(3));
    });

    test('Rating 1 (Again / Failed) resets interval to 1 and decreases ease factor', () {
      final advancedCard = initialCard.copyWith(reviewCount: 4, intervalDays: 30, easeFactor: 2.5);
      final updated = repository.updateFlashcardSRS(advancedCard, 1);

      expect(updated.intervalDays, equals(1));
      expect(updated.easeFactor, lessThan(2.5));
      expect(updated.reviewCount, equals(5));
    });

    test('Rating 5 (Easy) boosts interval and increases ease factor', () {
      final cardReview2 = initialCard.copyWith(reviewCount: 2, intervalDays: 6, easeFactor: 2.5);
      final updated = repository.updateFlashcardSRS(cardReview2, 5);

      expect(updated.intervalDays, greaterThan(15));
      expect(updated.easeFactor, greaterThan(2.5));
    });
  });
}
