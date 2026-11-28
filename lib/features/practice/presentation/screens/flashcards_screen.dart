import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/audio_helper.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/practice_repository.dart';
import '../../domain/flashcard_model.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen>
    with SingleTickerProviderStateMixin {
  final PracticeRepository _repo = PracticeRepository();
  List<Flashcard> _cards = [];
  bool _isLoading = true;
  int _currentIndex = 0;
  bool _isFlipped = false;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
    _loadFlashcards();
  }

  Future<void> _loadFlashcards() async {
    final list = await _repo.getFlashcards();
    setState(() {
      _cards = list;
      _isLoading = false;
    });
  }

  void _flipCard() {
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  void _rateCard(int rating) {
    final currentCard = _cards[_currentIndex];
    final updatedCard = _repo.updateFlashcardSRS(currentCard, rating);
    _cards[_currentIndex] = updatedCard;

    if (_isFlipped) {
      _flipController.reverse();
      _isFlipped = false;
    }

    if (_currentIndex + 1 < _cards.length) {
      setState(() => _currentIndex++);
    } else {
      // Completed Deck!
      _showCompletionDialog();
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Flashcard Session Complete!'),
          content: Text(
            'You reviewed ${_cards.length} vocabulary flashcards. Spaced repetition intervals have been updated for your next session.',
            style: AppTypography.bodyMedium,
          ),
          actions: [
            AppButton(
              label: 'Done',
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Spaced Repetition Flashcards')),
        body: const Center(child: Text('No flashcards scheduled for today!')),
      );
    }

    final card = _cards[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Card ${_currentIndex + 1} of ${_cards.length}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up),
            tooltip: 'Pronounce word',
            onPressed: () => AudioHelper().speakWord(card.frontWord),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            children: [
              // Interval & SRS info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Interval: ${card.intervalDays}d • Ease: ${card.easeFactor.toStringAsFixed(1)}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    'Topic: ${card.categoryTag}',
                    style: AppTypography.caption,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 3D Animated Flip Card
              Expanded(
                child: GestureDetector(
                  onTap: _flipCard,
                  child: AnimatedBuilder(
                    animation: _flipAnimation,
                    builder: (context, child) {
                      final angle = _flipAnimation.value * pi;
                      final isFront = angle < (pi / 2);

                      return Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001) // 3D perspective
                          ..rotateY(angle),
                        alignment: Alignment.center,
                        child: isFront
                            ? _buildFrontCard(card)
                            : Transform(
                                transform: Matrix4.identity()..rotateY(pi),
                                alignment: Alignment.center,
                                child: _buildBackCard(card),
                              ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Bottom Control Bar
              if (!_isFlipped) ...[
                Text(
                  'Tap the card to reveal translation & definition',
                  style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Flip Card',
                  icon: Icons.flip_to_back,
                  onPressed: _flipCard,
                ),
              ] else ...[
                Text(
                  'How well did you recall this word?',
                  style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SRSButton(
                        label: 'Again',
                        sublabel: '<1d',
                        color: AppColors.error,
                        onPressed: () => _rateCard(1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SRSButton(
                        label: 'Hard',
                        sublabel: '1.2x',
                        color: AppColors.warning,
                        onPressed: () => _rateCard(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SRSButton(
                        label: 'Good',
                        sublabel: 'Standard',
                        color: AppColors.secondary,
                        onPressed: () => _rateCard(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SRSButton(
                        label: 'Easy',
                        sublabel: 'Bonus',
                        color: AppColors.success,
                        onPressed: () => _rateCard(5),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFrontCard(Flashcard card) {
    return AppCard(
      color: AppColors.surface,
      borderColor: AppColors.border,
      elevation: 4,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              card.partOfSpeech.toUpperCase(),
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            card.frontWord,
            style: AppTypography.displayLarge.copyWith(fontSize: 32),
            textAlign: TextAlign.center,
          ),
          if (card.phonetic != null) ...[
            const SizedBox(height: 8),
            Text(
              card.phonetic!,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.secondary,
                fontFamily: 'monospace',
              ),
            ),
          ],
          const SizedBox(height: 24),
          IconButton.filledTonal(
            icon: const Icon(Icons.volume_up_rounded, color: AppColors.secondary),
            onPressed: () => AudioHelper().speakWord(card.frontWord),
          ),
          const SizedBox(height: 20),
          if (card.hint != null)
            Text(
              'Hint: ${card.hint}',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
            ),
        ],
      ),
    );
  }

  Widget _buildBackCard(Flashcard card) {
    return AppCard(
      color: AppColors.surfaceVariant,
      borderColor: AppColors.secondary.withAlpha(90),
      elevation: 4,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Indonesian Translation',
            style: AppTypography.caption.copyWith(
              color: AppColors.secondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            card.backMeaning,
            style: AppTypography.titleMedium.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const Divider(height: 28),
          Text(
            'Example in Sentence:',
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            '"${card.exampleSentence}"',
            style: AppTypography.bodyMedium.copyWith(fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SRSButton extends StatelessWidget {
  final String label;
  final String sublabel;
  final Color color;
  final VoidCallback onPressed;

  const _SRSButton({
    required this.label,
    required this.sublabel,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withAlpha(25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color, width: 1.5),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.titleSmall.copyWith(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sublabel,
                style: AppTypography.caption.copyWith(
                  fontSize: 10,
                  color: color.withAlpha(200),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
