class LearningCategory {
  final int id;
  final String slug;
  final String name;
  final String description;
  final String iconName;
  final int orderIndex;

  const LearningCategory({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.iconName,
    required this.orderIndex,
  });

  factory LearningCategory.fromJson(Map<String, dynamic> json) {
    return LearningCategory(
      id: json['id'] as int,
      slug: json['slug'] as String,
      name: json['name'] as String,
      description: (json['description'] as String?) ?? '',
      iconName: (json['icon_name'] as String?) ?? 'book',
      orderIndex: (json['order_index'] as int?) ?? 0,
    );
  }
}

class Lesson {
  final String id;
  final int categoryId;
  final String levelId;
  final String title;
  final String description;
  final int estimatedMinutes;
  final int orderIndex;
  final bool isCompleted;

  const Lesson({
    required this.id,
    required this.categoryId,
    required this.levelId,
    required this.title,
    required this.description,
    this.estimatedMinutes = 10,
    this.orderIndex = 0,
    this.isCompleted = false,
  });

  factory Lesson.fromJson(Map<String, dynamic> json, {bool isCompleted = false}) {
    return Lesson(
      id: json['id'] as String,
      categoryId: json['category_id'] as int,
      levelId: json['level_id'] as String,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      estimatedMinutes: (json['estimated_minutes'] as int?) ?? 10,
      orderIndex: (json['order_index'] as int?) ?? 0,
      isCompleted: isCompleted,
    );
  }
}

class LessonContent {
  final String id;
  final String lessonId;
  final String sectionType; // objective, explanation, formula, example, vocabulary, exercise, audio
  final String title;
  final String bodyMarkdown;
  final Map<String, dynamic>? structuredJson;
  final String? audioUrl;
  final int orderIndex;

  const LessonContent({
    required this.id,
    required this.lessonId,
    required this.sectionType,
    required this.title,
    required this.bodyMarkdown,
    this.structuredJson,
    this.audioUrl,
    required this.orderIndex,
  });

  factory LessonContent.fromJson(Map<String, dynamic> json) {
    return LessonContent(
      id: json['id'] as String,
      lessonId: json['lesson_id'] as String,
      sectionType: json['section_type'] as String,
      title: json['title'] as String,
      bodyMarkdown: (json['body_markdown'] as String?) ?? '',
      structuredJson: json['structured_json'] as Map<String, dynamic>?,
      audioUrl: json['audio_url'] as String?,
      orderIndex: (json['order_index'] as int?) ?? 0,
    );
  }
}

class VocabularyItem {
  final String id;
  final String word;
  final String? phonetic;
  final String partOfSpeech;
  final String translationId; // Indonesian translation
  final String definitionEn;
  final String? definitionId;
  final String exampleEn;
  final String? exampleId;
  final String? audioUrl;
  final String topic;
  final String levelId;
  final List<String> synonyms;
  final List<String> antonyms;
  final bool isFavorite;

  const VocabularyItem({
    required this.id,
    required this.word,
    this.phonetic,
    required this.partOfSpeech,
    required this.translationId,
    required this.definitionEn,
    this.definitionId,
    required this.exampleEn,
    this.exampleId,
    this.audioUrl,
    required this.topic,
    required this.levelId,
    this.synonyms = const [],
    this.antonyms = const [],
    this.isFavorite = false,
  });

  VocabularyItem copyWith({bool? isFavorite}) {
    return VocabularyItem(
      id: id,
      word: word,
      phonetic: phonetic,
      partOfSpeech: partOfSpeech,
      translationId: translationId,
      definitionEn: definitionEn,
      definitionId: definitionId,
      exampleEn: exampleEn,
      exampleId: exampleId,
      audioUrl: audioUrl,
      topic: topic,
      levelId: levelId,
      synonyms: synonyms,
      antonyms: antonyms,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  factory VocabularyItem.fromJson(Map<String, dynamic> json, {bool isFavorite = false}) {
    return VocabularyItem(
      id: json['id'] as String,
      word: json['word'] as String,
      phonetic: json['phonetic'] as String?,
      partOfSpeech: json['part_of_speech'] as String,
      translationId: json['translation_id'] as String,
      definitionEn: json['definition_en'] as String,
      definitionId: json['definition_id'] as String?,
      exampleEn: json['example_en'] as String,
      exampleId: json['example_id'] as String?,
      audioUrl: json['audio_url'] as String?,
      topic: (json['topic'] as String?) ?? 'General',
      levelId: (json['level_id'] as String?) ?? 'A1',
      synonyms: (json['synonyms'] as List?)?.map((e) => e.toString()).toList() ?? [],
      antonyms: (json['antonyms'] as List?)?.map((e) => e.toString()).toList() ?? [],
      isFavorite: isFavorite,
    );
  }
}
