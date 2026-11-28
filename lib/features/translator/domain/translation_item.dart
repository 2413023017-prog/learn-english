class TranslationItem {
  final String id;
  final String sourceLang; // 'en' or 'id'
  final String targetLang; // 'id' or 'en'
  final String sourceText;
  final String translatedText;
  final String? exampleSentence;
  final String? exampleTranslation;
  final bool isFavorite;
  final DateTime createdAt;

  const TranslationItem({
    required this.id,
    required this.sourceLang,
    required this.targetLang,
    required this.sourceText,
    required this.translatedText,
    this.exampleSentence,
    this.exampleTranslation,
    this.isFavorite = false,
    required this.createdAt,
  });

  TranslationItem copyWith({bool? isFavorite}) {
    return TranslationItem(
      id: id,
      sourceLang: sourceLang,
      targetLang: targetLang,
      sourceText: sourceText,
      translatedText: translatedText,
      exampleSentence: exampleSentence,
      exampleTranslation: exampleTranslation,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt,
    );
  }
}
