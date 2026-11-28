import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/audio_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/models.dart';
import '../providers/learning_provider.dart';

class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  final _searchController = TextEditingController();

  final List<String> _topics = [
    'All',
    'Education',
    'Technology',
    'Environment',
    'Health',
    'Academic',
    'Personal Growth',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showWordDetail(VocabularyItem word) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WordDetailSheet(word: word),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vocabAsync = ref.watch(vocabularyListProvider);
    final activeTopic = ref.watch(vocabTopicFilterProvider);
    final isFavOnly = ref.watch(vocabFavoritesOnlyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Lexicon'),
        actions: [
          IconButton(
            icon: Icon(
              isFavOnly ? Icons.favorite : Icons.favorite_border,
              color: isFavOnly ? AppColors.error : AppColors.textPrimary,
            ),
            tooltip: 'Show Favorites Only',
            onPressed: () {
              ref.read(vocabFavoritesOnlyProvider.notifier).toggle();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  ref.read(vocabSearchQueryProvider.notifier).setValue(val);
                },
                decoration: InputDecoration(
                  hintText: 'Search words, meanings, or definitions...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            ref.read(vocabSearchQueryProvider.notifier).setValue('');
                          },
                        )
                      : null,
                ),
              ),
            ),

            // Topics Filter Bar
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _topics.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final topic = _topics[index];
                  final isSelected = activeTopic == topic;

                  return ChoiceChip(
                    label: Text(topic),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    onSelected: (val) {
                      ref.read(vocabTopicFilterProvider.notifier).setValue(topic);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Vocabulary List
            Expanded(
              child: vocabAsync.when(
                data: (words) {
                  if (words.isEmpty) {
                    return const EmptyStateView(
                      icon: Icons.search_off,
                      title: 'No vocabulary found',
                      description: 'Try adjusting your search terms or selecting another topic filter.',
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: words.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = words[index];
                      return _VocabularyItemCard(
                        item: item,
                        onTap: () => _showWordDetail(item),
                        onToggleFavorite: () {
                          ref.read(learningRepositoryProvider).toggleFavoriteVocabulary(item.id);
                          ref.invalidate(vocabularyListProvider);
                        },
                      );
                    },
                  );
                },
                loading: () => const LoadingStateView(message: 'Loading vocabulary...'),
                error: (err, _) => ErrorStateView(message: err.toString()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VocabularyItemCard extends StatelessWidget {
  final VocabularyItem item;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _VocabularyItemCard({
    required this.item,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Pronunciation Button
              IconButton.filledTonal(
                icon: const Icon(Icons.volume_up_rounded, size: 20, color: AppColors.secondary),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.secondary.withAlpha(25),
                ),
                onPressed: () {
                  AudioHelper().speakWord(item.word);
                },
              ),
              const SizedBox(width: 12),

              // Word and Phonetics
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.word,
                          style: AppTypography.titleSmall.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        LevelBadge(level: item.levelId),
                      ],
                    ),
                    if (item.phonetic != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.phonetic!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.secondary,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Favorite Action
              IconButton(
                icon: Icon(
                  item.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: item.isFavorite ? AppColors.error : AppColors.textMuted,
                  size: 22,
                ),
                onPressed: onToggleFavorite,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Indonesian Meaning
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              item.translationId,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // English Example Sentence
          Text(
            '"${item.exampleEn}"',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _WordDetailSheet extends StatelessWidget {
  final VocabularyItem word;

  const _WordDetailSheet({required this.word});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Word Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.word,
                      style: AppTypography.displayMedium.copyWith(fontSize: 24),
                    ),
                    if (word.phonetic != null)
                      Text(
                        word.phonetic!,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.secondary,
                          fontFamily: 'monospace',
                        ),
                      ),
                  ],
                ),
              ),
              IconButton.filled(
                icon: const Icon(Icons.volume_up, color: Colors.white),
                style: IconButton.styleFrom(backgroundColor: AppColors.secondary),
                onPressed: () => AudioHelper().speakWord(word.word),
              ),
            ],
          ),
          const Divider(height: 24),

          // Indonesian Meaning
          Text('Indonesian Meaning', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            word.translationId,
            style: AppTypography.titleSmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),

          // English Definition
          Text('Definition', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(word.definitionEn, style: AppTypography.bodyMedium),
          const SizedBox(height: 14),

          // Example
          Text('Example Sentence', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('"${word.exampleEn}"', style: AppTypography.bodyMedium.copyWith(fontStyle: FontStyle.italic)),
          if (word.exampleId != null) ...[
            const SizedBox(height: 2),
            Text(word.exampleId!, style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted)),
          ],

          if (word.synonyms.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Synonyms', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: word.synonyms
                  .map((s) => Chip(
                        label: Text(s, style: const TextStyle(fontSize: 12)),
                        padding: EdgeInsets.zero,
                        backgroundColor: AppColors.surfaceVariant,
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
