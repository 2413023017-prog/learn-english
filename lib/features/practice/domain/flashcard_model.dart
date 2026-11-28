class Flashcard {
  final String id;
  final String frontWord;
  final String backMeaning;
  final String? phonetic;
  final String partOfSpeech;
  final String? hint;
  final String exampleSentence;
  final String categoryTag;
  final int intervalDays;
  final double easeFactor;
  final int reviewCount;
  final DateTime nextReviewDate;

  const Flashcard({
    required this.id,
    required this.frontWord,
    required this.backMeaning,
    this.phonetic,
    this.partOfSpeech = 'word',
    this.hint,
    required this.exampleSentence,
    required this.categoryTag,
    this.intervalDays = 1,
    this.easeFactor = 2.5,
    this.reviewCount = 0,
    required this.nextReviewDate,
  });

  Flashcard copyWith({
    int? intervalDays,
    double? easeFactor,
    int? reviewCount,
    DateTime? nextReviewDate,
  }) {
    return Flashcard(
      id: id,
      frontWord: frontWord,
      backMeaning: backMeaning,
      phonetic: phonetic,
      partOfSpeech: partOfSpeech,
      hint: hint,
      exampleSentence: exampleSentence,
      categoryTag: categoryTag,
      intervalDays: intervalDays ?? this.intervalDays,
      easeFactor: easeFactor ?? this.easeFactor,
      reviewCount: reviewCount ?? this.reviewCount,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
    );
  }
}
