import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../providers/learning_provider.dart';
import 'vocabulary_screen.dart';
import 'grammar_screen.dart';
import 'listening_screen.dart';
import 'speaking_screen.dart';
import 'reading_screen.dart';
import 'writing_screen.dart';

class LearnCatalogScreen extends ConsumerStatefulWidget {
  const LearnCatalogScreen({super.key});

  @override
  ConsumerState<LearnCatalogScreen> createState() => _LearnCatalogScreenState();
}

class _LearnCatalogScreenState extends ConsumerState<LearnCatalogScreen> {
  String _selectedLevel = 'ALL';

  final List<String> _levels = ['ALL', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  void _navigateToModule(BuildContext context, String slug) {
    Widget target;
    switch (slug) {
      case 'vocabulary':
        target = const VocabularyScreen();
        break;
      case 'grammar':
        target = const GrammarScreen();
        break;
      case 'listening':
        target = const ListeningScreen();
        break;
      case 'speaking':
        target = const SpeakingScreen();
        break;
      case 'reading':
        target = const ReadingScreen();
        break;
      case 'writing':
        target = const WritingScreen();
        break;
      default:
        target = const VocabularyScreen();
    }

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => target),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Modules'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explore Structured Curriculum',
                style: AppTypography.displayMedium.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 4),
              Text(
                'Targeted educational pathways tailored for senior high school and university students.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 16),

              // CEFR Level Filter Chips
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _levels.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final lvl = _levels[index];
                    final isSelected = _selectedLevel == lvl;

                    return ChoiceChip(
                      label: Text(lvl),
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
                        setState(() => _selectedLevel = lvl);
                        ref.read(vocabLevelFilterProvider.notifier).setValue(lvl);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 6 Core Category Cards
              categoriesAsync.when(
                data: (categories) {
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      return _ModuleCard(
                        category: cat,
                        onTap: () => _navigateToModule(context, cat.slug),
                      );
                    },
                  );
                },
                loading: () => const LoadingStateView(message: 'Loading curriculum...'),
                error: (err, _) => ErrorStateView(message: err.toString()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final dynamic category;
  final VoidCallback onTap;

  const _ModuleCard({required this.category, required this.onTap});

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'book':
        return Icons.translate;
      case 'rule':
        return Icons.rule;
      case 'headphones':
        return Icons.headphones;
      case 'mic':
        return Icons.mic;
      case 'menu_book':
        return Icons.menu_book;
      case 'edit_note':
        return Icons.edit_note;
      default:
        return Icons.school;
    }
  }

  Color _getColor(String slug) {
    switch (slug) {
      case 'vocabulary':
        return const Color(0xFF3B82F6);
      case 'grammar':
        return const Color(0xFF10B981);
      case 'listening':
        return const Color(0xFFF59E0B);
      case 'speaking':
        return const Color(0xFFEC4899);
      case 'reading':
        return const Color(0xFF8B5CF6);
      case 'writing':
        return const Color(0xFF06B6D4);
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor(category.slug);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_getIcon(category.iconName), color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      category.name,
                      style: AppTypography.titleSmall.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  category.description,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
