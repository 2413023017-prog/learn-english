import 'package:flutter/foundation.dart';
import '../../../core/network/supabase_service.dart';
import '../domain/translation_item.dart';

class TranslatorRepository {
  final SupabaseService _supabaseService;

  TranslatorRepository({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  final List<TranslationItem> _localHistory = [
    TranslationItem(
      id: 'trans-1',
      sourceLang: 'en',
      targetLang: 'id',
      sourceText: 'Continuous learning is the cornerstone of academic success.',
      translatedText: 'Pembelajaran berkelanjutan adalah landasan keberhasilan akademik.',
      exampleSentence: 'She practices every day because learning is a cornerstone of success.',
      exampleTranslation: 'Dia berlatih setiap hari karena belajar adalah landasan sukses.',
      isFavorite: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    TranslationItem(
      id: 'trans-2',
      sourceLang: 'id',
      targetLang: 'en',
      sourceText: 'Ketekunan dan disiplin sangat penting dalam belajar bahasa.',
      translatedText: 'Perseverance and discipline are essential in language learning.',
      isFavorite: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  Future<TranslationItem> translate({
    required String text,
    required String sourceLang,
    required String targetLang,
  }) async {
    final client = _supabaseService.client;
    if (client != null) {
      try {
        final res = await client.functions.invoke(
          'translate',
          body: {
            'text': text,
            'source_lang': sourceLang,
            'target_lang': targetLang,
          },
        );

        final data = res.data as Map<String, dynamic>?;
        if (data != null && data['success'] == true) {
          final item = TranslationItem(
            id: DateTime.now().toIso8601String(),
            sourceLang: sourceLang,
            targetLang: targetLang,
            sourceText: text,
            translatedText: data['translated_text'] as String,
            exampleSentence: data['example_sentence'] as String?,
            exampleTranslation: data['example_translation'] as String?,
            createdAt: DateTime.now(),
          );
          _localHistory.insert(0, item);
          return item;
        }
      } catch (e) {
        debugPrint('[TranslatorRepository] Edge function translate note: $e');
      }
    }

    // Default translation mapping / educational response
    String translated = '';
    String? example;

    final lower = text.trim().toLowerCase();
    if (sourceLang == 'en') {
      if (lower == 'achieve') {
        translated = 'Mencapai / Meraih';
        example = 'She worked hard to achieve her goals.';
      } else if (lower == 'sustainable') {
        translated = 'Berkelanjutan';
        example = 'Sustainable development protects natural resources.';
      } else if (lower == 'perseverance') {
        translated = 'Kegigihan / Ketekunan';
        example = 'Perseverance leads to mastery.';
      } else {
        translated = 'Terjemahan bahasa Inggris ke Indonesia untuk: "$text"';
      }
    } else {
      if (lower == 'mencapai') {
        translated = 'Achieve / Attain';
        example = 'To achieve a milestone in your studies.';
      } else if (lower == 'berkelanjutan') {
        translated = 'Sustainable';
        example = 'Renewable energy provides sustainable power.';
      } else {
        translated = 'English translation for: "$text"';
      }
    }

    final item = TranslationItem(
      id: DateTime.now().toIso8601String(),
      sourceLang: sourceLang,
      targetLang: targetLang,
      sourceText: text,
      translatedText: translated,
      exampleSentence: example,
      createdAt: DateTime.now(),
    );

    _localHistory.insert(0, item);
    return item;
  }

  List<TranslationItem> getHistory() => List.unmodifiable(_localHistory);

  void toggleFavorite(String id) {
    final idx = _localHistory.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final current = _localHistory[idx];
      _localHistory[idx] = current.copyWith(isFavorite: !current.isFavorite);
    }
  }
}
