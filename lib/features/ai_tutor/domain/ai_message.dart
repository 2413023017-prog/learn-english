class AIMessage {
  final String id;
  final String sender; // 'user' or 'assistant'
  final String content;
  final DateTime timestamp;
  final String? levelTag;
  final bool isConfigNotice;

  const AIMessage({
    required this.id,
    required this.sender,
    required this.content,
    required this.timestamp,
    this.levelTag,
    this.isConfigNotice = false,
  });

  bool get isUser => sender == 'user';
}
