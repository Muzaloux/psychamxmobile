import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../services/ai_service.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider({AiService? aiService}) : _aiService = aiService ?? AiService();

  final AiService _aiService;
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: 'Hey... I am here with you. How has today felt for you?',
      sender: ChatSender.ai,
      createdAt: DateTime.now(),
    ),
  ];
  int _aiReplies = 1;
  bool _isTyping = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;
  bool get hasReachedLimit => _aiReplies >= 3;

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _messages.add(
      ChatMessage(text: trimmed, sender: ChatSender.user, createdAt: DateTime.now()),
    );
    notifyListeners();

    if (hasReachedLimit) return;

    _isTyping = true;
    notifyListeners();

    final response = await _aiService.sendMessage(trimmed);
    _isTyping = false;
    _aiReplies += 1;
    _messages.add(
      ChatMessage(text: response, sender: ChatSender.ai, createdAt: DateTime.now()),
    );
    notifyListeners();
  }
}
