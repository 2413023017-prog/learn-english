import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_english/features/learn/data/learning_repository.dart';
import 'package:learn_english/features/learn/domain/models.dart';

final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  return LearningRepository();
});

final categoriesProvider =
    FutureProvider<List<LearningCategory>>((ref) async {
  final repo = ref.watch(learningRepositoryProvider);
  return repo.getCategories();
});

final lessonsProvider = FutureProvider.family<List<Lesson>,
    ({int categoryId, String? levelId})>((ref, params) async {
  final repo = ref.watch(learningRepositoryProvider);
  return repo.getLessons(params.categoryId, levelId: params.levelId);
});

final lessonContentProvider =
    FutureProvider.family<List<LessonContent>, String>((ref, lessonId) async {
  final repo = ref.watch(learningRepositoryProvider);
  return repo.getLessonContents(lessonId);
});

// Simple Notifier replacements for StateProvider (removed in Riverpod 3.5)
class _StringNotifier extends Notifier<String> {
  final String _initial;
  _StringNotifier(this._initial);
  @override
  String build() => _initial;
  // ignore: use_setters_to_change_properties
  void setValue(String v) => state = v;
}

class _BoolNotifier extends Notifier<bool> {
  final bool _initial;
  _BoolNotifier(this._initial);
  @override
  bool build() => _initial;
  void toggle() => state = !state;
  // ignore: use_setters_to_change_properties
  void setValue(bool v) => state = v;
}

final vocabTopicFilterProvider =
    NotifierProvider<_StringNotifier, String>(() => _StringNotifier('All'));
final vocabLevelFilterProvider =
    NotifierProvider<_StringNotifier, String>(() => _StringNotifier('ALL'));
final vocabSearchQueryProvider =
    NotifierProvider<_StringNotifier, String>(() => _StringNotifier(''));
final vocabFavoritesOnlyProvider =
    NotifierProvider<_BoolNotifier, bool>(() => _BoolNotifier(false));

final vocabularyListProvider =
    FutureProvider<List<VocabularyItem>>((ref) async {
  final repo = ref.watch(learningRepositoryProvider);
  final topic = ref.watch(vocabTopicFilterProvider);
  final level = ref.watch(vocabLevelFilterProvider);
  final query = ref.watch(vocabSearchQueryProvider);
  final favOnly = ref.watch(vocabFavoritesOnlyProvider);

  return repo.getVocabularyList(
    topic: topic,
    levelId: level,
    searchQuery: query,
    favoritesOnly: favOnly,
  );
});
