import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/audio_helper.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/ai_tutor_repository.dart';
import '../../domain/ai_message.dart';

class AITutorScreen extends ConsumerStatefulWidget {
  const AITutorScreen({super.key});

  @override
  ConsumerState<AITutorScreen> createState() => _AITutorScreenState();
}

class _AITutorScreenState extends ConsumerState<AITutorScreen> {
  final _repository = AITutorRepository();
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final List<AIMessage> _messages = [];
  bool _isSending = false;

  final List<String> _suggestedPrompts = [
    "Explain Present Simple vs Past Simple",
    "Check grammar: 'She do not like coffee'",
    "Suggest academic vocabulary for essays",
    "How to politely disagree in a debate?",
  ];

  @override
  void initState() {
    super.initState();
    _initWelcomeMessage();
  }

  void _initWelcomeMessage() {
    _messages.add(
      AIMessage(
        id: 'welcome-1',
        sender: 'assistant',
        content:
            "Hello! I am your AI English Tutor. How can I help you improve your English today? You can ask for grammar explanations, sentence corrections, or vocabulary suggestions.",
        timestamp: DateTime.now(),
      ),
    );
  }

  void _sendMessage([String? prefilledText]) async {
    final text = (prefilledText ?? _textController.text).trim();
    if (text.isEmpty || _isSending) return;

    final user = ref.read(authNotifierProvider).user;
    final level = user?.learningLevelId ?? 'B1';
    final lang = user?.preferredLanguage ?? 'id';

    _textController.clear();

    final userMsg = AIMessage(
      id: DateTime.now().toIso8601String(),
      sender: 'user',
      content: text,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _isSending = true;
    });

    _scrollToBottom();

    final reply = await _repository.sendMessage(
      message: text,
      level: level,
      preferredLanguage: lang,
    );

    if (mounted) {
      setState(() {
        _messages.add(reply);
        _isSending = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _initWelcomeMessage();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authNotifierProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.psychology_outlined, color: AppColors.secondary),
            const SizedBox(width: 8),
            const Text('AI English Tutor'),
          ],
        ),
        actions: [
          LevelBadge(level: user?.learningLevelId ?? 'B1'),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            tooltip: 'Clear Conversation',
            onPressed: _clearChat,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Chat message list
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                itemCount: _messages.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return _ChatMessageBubble(message: msg);
                },
              ),
            ),

            if (_isSending) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'AI Tutor is typing...',
                      style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],

            // Suggested prompt pills
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _suggestedPrompts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final prompt = _suggestedPrompts[index];
                  return ActionChip(
                    label: Text(
                      prompt,
                      style: AppTypography.caption.copyWith(color: AppColors.textPrimary),
                    ),
                    backgroundColor: AppColors.surfaceVariant,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    onPressed: () => _sendMessage(prompt),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Input Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Ask a question or practice English...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    style: IconButton.styleFrom(backgroundColor: AppColors.secondary),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  final AIMessage message;

  const _ChatMessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Row(
      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isUser) ...[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: message.isConfigNotice ? AppColors.accentLight : AppColors.secondary.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(
              message.isConfigNotice ? Icons.info_outline : Icons.smart_toy_outlined,
              size: 18,
              color: message.isConfigNotice ? AppColors.accentOrange : AppColors.secondary,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: AppCard(
            color: isUser ? AppColors.primary : AppColors.surface,
            borderColor: isUser ? Colors.transparent : AppColors.border,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.content,
                  style: AppTypography.bodyMedium.copyWith(
                    color: isUser ? Colors.white : AppColors.textPrimary,
                    height: 1.45,
                  ),
                ),
                if (!isUser && !message.isConfigNotice) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: InkWell(
                      onTap: () => AudioHelper().speakWord(message.content),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.volume_up, size: 14, color: AppColors.secondary),
                          SizedBox(width: 4),
                          Text('Listen', style: TextStyle(fontSize: 11, color: AppColors.secondary)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
