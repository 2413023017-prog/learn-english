import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/audio_helper.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/translator_repository.dart';
import '../../domain/translation_item.dart';

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final TranslatorRepository _repo = TranslatorRepository();
  final _inputController = TextEditingController();
  String _sourceLang = 'en';
  String _targetLang = 'id';
  TranslationItem? _currentResult;
  bool _isLoading = false;

  void _swapLanguages() {
    setState(() {
      final temp = _sourceLang;
      _sourceLang = _targetLang;
      _targetLang = temp;
      _currentResult = null;
    });
  }

  void _handleTranslate() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoading = true);
    final result = await _repo.translate(
      text: text,
      sourceLang: _sourceLang,
      targetLang: _targetLang,
    );

    if (mounted) {
      setState(() {
        _currentResult = result;
        _isLoading = false;
      });
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied translation to clipboard!'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final history = _repo.getHistory();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilingual Translator'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Language Selector & Swap Bar
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _sourceLang == 'en' ? 'English' : 'Indonesian (Bahasa)',
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.swap_horiz_rounded, color: AppColors.primary),
                      onPressed: _swapLanguages,
                    ),
                    Expanded(
                      child: Text(
                        _targetLang == 'id' ? 'Indonesian (Bahasa)' : 'English',
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Source Input Box
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _inputController,
                      maxLines: 4,
                      style: AppTypography.bodyLarge,
                      decoration: InputDecoration(
                        hintText: _sourceLang == 'en'
                            ? 'Enter English text or phrase...'
                            : 'Masukkan teks bahasa Indonesia...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_sourceLang == 'en')
                          IconButton(
                            icon: const Icon(Icons.volume_up, size: 20, color: AppColors.secondary),
                            onPressed: () {
                              if (_inputController.text.isNotEmpty) {
                                AudioHelper().speakWord(_inputController.text);
                              }
                            },
                          )
                        else
                          const SizedBox(),
                        if (_inputController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () => setState(() {
                              _inputController.clear();
                              _currentResult = null;
                            }),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              AppButton(
                label: 'Translate',
                isLoading: _isLoading,
                icon: Icons.translate,
                onPressed: _handleTranslate,
              ),
              const SizedBox(height: 20),

              // Translation Result Card
              if (_currentResult != null) ...[
                AppCard(
                  color: AppColors.surface,
                  borderColor: AppColors.secondary.withAlpha(90),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'TRANSLATION RESULT',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Row(
                            children: [
                              if (_targetLang == 'en')
                                IconButton(
                                  icon: const Icon(Icons.volume_up, size: 20, color: AppColors.secondary),
                                  onPressed: () => AudioHelper().speakWord(_currentResult!.translatedText),
                                ),
                              IconButton(
                                icon: const Icon(Icons.copy_rounded, size: 20, color: AppColors.textSecondary),
                                onPressed: () => _copyToClipboard(_currentResult!.translatedText),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentResult!.translatedText,
                        style: AppTypography.titleMedium.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_currentResult!.exampleSentence != null) ...[
                        const Divider(height: 24),
                        Text(
                          'Contextual Usage Example:',
                          style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '"${_currentResult!.exampleSentence}"',
                          style: AppTypography.bodySmall.copyWith(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Translation History
              if (history.isNotEmpty) ...[
                Text(
                  'Recent Translations',
                  style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                ...history.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () {
                        setState(() {
                          _inputController.text = item.sourceText;
                          _sourceLang = item.sourceLang;
                          _targetLang = item.targetLang;
                          _currentResult = item;
                        });
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${item.sourceLang.toUpperCase()} → ${item.targetLang.toUpperCase()}',
                                style: AppTypography.caption.copyWith(color: AppColors.secondary),
                              ),
                              IconButton(
                                icon: const Icon(Icons.copy, size: 16),
                                onPressed: () => _copyToClipboard(item.translatedText),
                              ),
                            ],
                          ),
                          Text(
                            item.sourceText,
                            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.translatedText,
                            style: AppTypography.titleSmall.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
