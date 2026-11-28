import 'package:flutter/foundation.dart';
import '../../../core/network/supabase_service.dart';
import '../domain/models.dart';

class LearningRepository {
  final SupabaseService _supabaseService;

  LearningRepository({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  // In-memory / seed fallback for robust offline access
  static final List<LearningCategory> _fallbackCategories = [
    const LearningCategory(
      id: 1,
      slug: 'vocabulary',
      name: 'Vocabulary',
      description: 'Expand your English lexicon with contextual definitions, phonetics, and topics.',
      iconName: 'book',
      orderIndex: 1,
    ),
    const LearningCategory(
      id: 2,
      slug: 'grammar',
      name: 'Grammar',
      description: 'Master sentence structures, tenses, and syntax with clear formula rules.',
      iconName: 'rule',
      orderIndex: 2,
    ),
    const LearningCategory(
      id: 3,
      slug: 'listening',
      name: 'Listening',
      description: 'Improve audio comprehension with native audio tracks and real-time transcripts.',
      iconName: 'headphones',
      orderIndex: 3,
    ),
    const LearningCategory(
      id: 4,
      slug: 'speaking',
      name: 'Speaking',
      description: 'Develop pronunciation fluency and conversational spoken English.',
      iconName: 'mic',
      orderIndex: 4,
    ),
    const LearningCategory(
      id: 5,
      slug: 'reading',
      name: 'Reading',
      description: 'Engage with graded passages, short stories, and academic texts.',
      iconName: 'menu_book',
      orderIndex: 5,
    ),
    const LearningCategory(
      id: 6,
      slug: 'writing',
      name: 'Writing',
      description: 'Enhance sentence and essay composition with structured writing tasks.',
      iconName: 'edit_note',
      orderIndex: 6,
    ),
  ];

  static final List<VocabularyItem> _fallbackVocabulary = [
    const VocabularyItem(
      id: '11111111-1111-1111-1111-111111111101',
      word: 'Achieve',
      phonetic: '/əˈtʃiːv/',
      partOfSpeech: 'verb',
      translationId: 'Mencapai / Meraih',
      definitionEn: 'To successfully bring about or reach a desired objective by effort.',
      definitionId: 'Berhasil meraih tujuan melalui usaha.',
      exampleEn: 'She worked hard to achieve her academic goals.',
      exampleId: 'Dia bekerja keras untuk mencapai tujuan akademiknya.',
      topic: 'Education',
      levelId: 'A2',
      synonyms: ['accomplish', 'attain'],
      antonyms: ['fail'],
    ),
    const VocabularyItem(
      id: '11111111-1111-1111-1111-111111111102',
      word: 'Collaborate',
      phonetic: '/kəˈlæb.ə.reɪt/',
      partOfSpeech: 'verb',
      translationId: 'Bekerja sama',
      definitionEn: 'To work jointly with others on an activity or project.',
      definitionId: 'Bekerja sama dengan orang lain dalam suatu kegiatan atau proyek.',
      exampleEn: 'Scientists around the world collaborate to find clean energy solutions.',
      exampleId: 'Para ilmuwan di seluruh dunia bekerja sama mencari solusi energi bersih.',
      topic: 'Academic',
      levelId: 'B1',
      synonyms: ['cooperate', 'team up'],
      antonyms: ['compete'],
    ),
    const VocabularyItem(
      id: '11111111-1111-1111-1111-111111111103',
      word: 'Perseverance',
      phonetic: '/ˌpɜː.sɪˈvɪə.rəns/',
      partOfSpeech: 'noun',
      translationId: 'Kegigihan / Ketekunan',
      definitionEn: 'Persistence in doing something despite difficulty or delay in achieving success.',
      definitionId: 'Ketekunan dalam melakukan sesuatu meskipun menghadapi kesulitan.',
      exampleEn: 'Success in language learning requires patience and perseverance.',
      exampleId: 'Keberhasilan dalam belajar bahasa membutuhkan kesabaran dan kegigihan.',
      topic: 'Education',
      levelId: 'B2',
      synonyms: ['persistence', 'tenacity'],
      antonyms: ['hesitation'],
    ),
    const VocabularyItem(
      id: '11111111-1111-1111-1111-111111111104',
      word: 'Sustainable',
      phonetic: '/səˈsteɪ.nə.bəl/',
      partOfSpeech: 'adjective',
      translationId: 'Berkelanjutan',
      definitionEn: 'Able to be maintained at a certain rate without depleting natural resources.',
      definitionId: 'Dapat dipertahankan tanpa menghabiskan sumber daya alam.',
      exampleEn: 'Renewable energy provides a sustainable way to power cities.',
      exampleId: 'Energi terbarukan memberikan cara yang berkelanjutan untuk menerangi kota.',
      topic: 'Environment',
      levelId: 'B2',
      synonyms: ['renewable', 'viable'],
      antonyms: ['depleting'],
    ),
    const VocabularyItem(
      id: '11111111-1111-1111-1111-111111111105',
      word: 'Ubiquitous',
      phonetic: '/juːˈbɪk.wɪ.təs/',
      partOfSpeech: 'adjective',
      translationId: 'Ada di mana-mana',
      definitionEn: 'Present, appearing, or found everywhere at the same time.',
      definitionId: 'Hadir atau ditemukan di mana-mana secara bersamaan.',
      exampleEn: 'Smartphones have become ubiquitous in modern society.',
      exampleId: 'Ponsel pintar telah menjadi hal yang ada di mana-mana.',
      topic: 'Technology',
      levelId: 'C1',
      synonyms: ['omnipresent', 'pervasive'],
      antonyms: ['rare', 'scarce'],
    ),
    const VocabularyItem(
      id: '11111111-1111-1111-1111-111111111106',
      word: 'Ephemeral',
      phonetic: '/ɪˈfem.ər.əl/',
      partOfSpeech: 'adjective',
      translationId: 'Bersifat sementara / Singkat',
      definitionEn: 'Lasting for a very short time.',
      definitionId: 'Berlangsung dalam waktu yang sangat singkat.',
      exampleEn: 'Fame in the digital era can be remarkably ephemeral.',
      exampleId: 'Ketenaran di era digital bisa sangat singkat.',
      topic: 'Academic',
      levelId: 'C2',
      synonyms: ['transient', 'fleeting'],
      antonyms: ['permanent'],
    ),
    const VocabularyItem(
      id: '11111111-1111-1111-1111-111111111107',
      word: 'Essential',
      phonetic: '/ɪˈsen.ʃəl/',
      partOfSpeech: 'adjective',
      translationId: 'Sangat penting / Mendasar',
      definitionEn: 'Absolutely necessary; extremely important.',
      definitionId: 'Sangat penting; mutlak diperlukan.',
      exampleEn: 'Good sleep is essential for effective memory consolidation.',
      exampleId: 'Tidur yang baik sangat penting untuk penguatan daya ingat.',
      topic: 'Health',
      levelId: 'A1',
      synonyms: ['crucial', 'vital'],
      antonyms: ['unnecessary'],
    ),
    const VocabularyItem(
      id: '11111111-1111-1111-1111-111111111108',
      word: 'Innovative',
      phonetic: '/ˈɪn.ə.və.tɪv/',
      partOfSpeech: 'adjective',
      translationId: 'Inovatif',
      definitionEn: 'Featuring new methods; advanced and original.',
      definitionId: 'Menampilkan metode baru yang maju dan orisinal.',
      exampleEn: 'The company introduced an innovative mobile application.',
      exampleId: 'Perusahaan tersebut memperkenalkan aplikasi ponsel yang inovatif.',
      topic: 'Technology',
      levelId: 'B1',
      synonyms: ['creative', 'cutting-edge'],
      antonyms: ['traditional'],
    ),
  ];

  final Set<String> _localFavorites = {};

  Future<List<LearningCategory>> getCategories() async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        final res = await client
            .from('learning_categories')
            .select()
            .order('order_index');
        return (res as List).map((e) => LearningCategory.fromJson(e)).toList();
      } catch (e) {
        debugPrint('[LearningRepository] Error fetching categories: $e');
      }
    }
    return _fallbackCategories;
  }

  Future<List<Lesson>> getLessons(int categoryId, {String? levelId}) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        var query = client
            .from('lessons')
            .select()
            .eq('category_id', categoryId)
            .eq('is_published', true);

        if (levelId != null && levelId != 'ALL') {
          query = query.eq('level_id', levelId);
        }

        final res = await query.order('order_index');
        return (res as List).map((e) => Lesson.fromJson(e)).toList();
      } catch (e) {
        debugPrint('[LearningRepository] Error fetching lessons: $e');
      }
    }

    // Default sample lessons per category
    if (categoryId == 2) {
      // Grammar
      return [
        const Lesson(
          id: '33333333-3333-3333-3333-333333333301',
          categoryId: 2,
          levelId: 'A1',
          title: 'Present Simple: Habits & Facts',
          description: 'Learn how to describe daily routines, general truths, and habits.',
          estimatedMinutes: 12,
        ),
        const Lesson(
          id: '33333333-3333-3333-3333-333333333302',
          categoryId: 2,
          levelId: 'A2',
          title: 'Past Simple vs. Present Perfect',
          description: 'Master completed actions versus life experience syntax.',
          estimatedMinutes: 15,
        ),
        const Lesson(
          id: '33333333-3333-3333-3333-333333333303',
          categoryId: 2,
          levelId: 'B1',
          title: 'Conditionals: Type 1 & Type 2',
          description: 'Learn real and unreal hypothetical scenarios.',
          estimatedMinutes: 15,
        ),
        const Lesson(
          id: '33333333-3333-3333-3333-333333333304',
          categoryId: 2,
          levelId: 'B2',
          title: 'The Passive Voice in Academic Writing',
          description: 'Construct objective, scholarly passive sentences.',
          estimatedMinutes: 18,
        ),
      ];
    } else if (categoryId == 3) {
      // Listening
      return [
        const Lesson(
          id: '33333333-3333-3333-3333-333333333306',
          categoryId: 3,
          levelId: 'A2',
          title: 'University Campus Orientation',
          description: 'Listen to an academic counselor explaining campus library facilities.',
          estimatedMinutes: 8,
        ),
      ];
    } else if (categoryId == 4) {
      // Speaking
      return [
        const Lesson(
          id: '33333333-3333-3333-3333-333333333307',
          categoryId: 4,
          levelId: 'B1',
          title: 'Expressing Opinions in Academic Debates',
          description: 'Practice phrasing viewpoints and polite disagreement.',
          estimatedMinutes: 10,
        ),
      ];
    } else if (categoryId == 5) {
      // Reading
      return [
        const Lesson(
          id: '33333333-3333-3333-3333-333333333305',
          categoryId: 5,
          levelId: 'B1',
          title: 'The Evolution of Modern Communication',
          description: 'Graded reading passage on digital messaging and social impact.',
          estimatedMinutes: 10,
        ),
      ];
    } else if (categoryId == 6) {
      // Writing
      return [
        const Lesson(
          id: '33333333-3333-3333-3333-333333333308',
          categoryId: 6,
          levelId: 'B1',
          title: 'Writing an Effective Topic Sentence',
          description: 'Structure paragraph anchors with clear controlling ideas.',
          estimatedMinutes: 12,
        ),
      ];
    }

    return [];
  }

  Future<List<LessonContent>> getLessonContents(String lessonId) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        final res = await client
            .from('lesson_contents')
            .select()
            .eq('lesson_id', lessonId)
            .order('order_index');
        return (res as List).map((e) => LessonContent.fromJson(e)).toList();
      } catch (e) {
        debugPrint('[LearningRepository] Error fetching contents: $e');
      }
    }

    // Default sample content for Present Simple
    return [
      const LessonContent(
        id: 'c-1',
        lessonId: '33333333-3333-3333-3333-333333333301',
        sectionType: 'objective',
        title: 'Learning Objectives',
        bodyMarkdown: 'By the end of this lesson, you will be able to:\n- Construct positive, negative, and interrogative sentences in Present Simple.\n- Correctly apply third-person singular (-s / -es) endings.\n- Avoid common subject-verb agreement errors.',
        orderIndex: 1,
      ),
      const LessonContent(
        id: 'c-2',
        lessonId: '33333333-3333-3333-3333-333333333301',
        sectionType: 'formula',
        title: 'Grammar Formula',
        bodyMarkdown: '### Positive Form:\n`Subject + Verb 1 (s/es) + Object/Complement`\n\n### Negative Form:\n`Subject + do/does + not + Verb 1 (base form) + Object`\n\n### Question Form:\n`Do/Does + Subject + Verb 1 (base form) + Object?`',
        orderIndex: 2,
      ),
      const LessonContent(
        id: 'c-3',
        lessonId: '33333333-3333-3333-3333-333333333301',
        sectionType: 'example',
        title: 'Examples in Context',
        bodyMarkdown: '- **I, You, We, They**: "I **read** books every evening." / "They **do not** like cold coffee."\n- **He, She, It**: "She **reads** academic articles." / "He **does not** watch TV during study hours."\n- **General Truth**: "Water **boils** at 100 degrees Celsius."',
        orderIndex: 3,
      ),
      const LessonContent(
        id: 'c-4',
        lessonId: '33333333-3333-3333-3333-333333333301',
        sectionType: 'explanation',
        title: 'Common Mistakes to Avoid',
        bodyMarkdown: '❌ *Incorrect*: "She does not likes tea."\n✅ *Correct*: "She does not **like** tea." (After *does/do*, use the base verb!)\n\n❌ *Incorrect*: "He go to campus by bus."\n✅ *Correct*: "He **goes** to campus by bus." (Add *-es* for third person singular!)',
        orderIndex: 4,
      ),
    ];
  }

  Future<List<VocabularyItem>> getVocabularyList({
    String? topic,
    String? levelId,
    String? searchQuery,
    bool favoritesOnly = false,
  }) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        var query = client.from('vocabulary').select();

        if (topic != null && topic != 'All') {
          query = query.eq('topic', topic);
        }
        if (levelId != null && levelId != 'ALL') {
          query = query.eq('level_id', levelId);
        }

        final res = await query.order('word');
        var list = (res as List).map((e) {
          final isFav = _localFavorites.contains(e['id']);
          return VocabularyItem.fromJson(e, isFavorite: isFav);
        }).toList();

        if (searchQuery != null && searchQuery.isNotEmpty) {
          final q = searchQuery.toLowerCase();
          list = list
              .where((item) =>
                  item.word.toLowerCase().contains(q) ||
                  item.translationId.toLowerCase().contains(q) ||
                  item.definitionEn.toLowerCase().contains(q))
              .toList();
        }

        if (favoritesOnly) {
          list = list.where((item) => item.isFavorite).toList();
        }

        return list;
      } catch (e) {
        debugPrint('[LearningRepository] Error fetching vocabulary: $e');
      }
    }

    var result = _fallbackVocabulary.map((item) {
      return item.copyWith(isFavorite: _localFavorites.contains(item.id));
    }).toList();

    if (topic != null && topic != 'All') {
      result = result.where((item) => item.topic == topic).toList();
    }
    if (levelId != null && levelId != 'ALL') {
      result = result.where((item) => item.levelId == levelId).toList();
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result
          .where((item) =>
              item.word.toLowerCase().contains(q) ||
              item.translationId.toLowerCase().contains(q))
          .toList();
    }
    if (favoritesOnly) {
      result = result.where((item) => item.isFavorite).toList();
    }

    return result;
  }

  void toggleFavoriteVocabulary(String vocabId) {
    if (_localFavorites.contains(vocabId)) {
      _localFavorites.remove(vocabId);
    } else {
      _localFavorites.add(vocabId);
    }
  }

  Future<void> logActivity({
    required String userId,
    required String activityType,
    required int durationMinutes,
    required int points,
  }) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        await client.from('daily_activities').insert({
          'user_id': userId,
          'activity_type': activityType,
          'duration_minutes': durationMinutes,
          'points_earned': points,
        });
      } catch (e) {
        debugPrint('[LearningRepository] Error logging activity: $e');
      }
    }
  }
}
