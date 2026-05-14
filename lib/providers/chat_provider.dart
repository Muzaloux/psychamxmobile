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
  String? _recommendedProfessional;
  bool _crisisDetected = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;
  bool get hasReachedLimit => _aiReplies >= 3;
  String? get recommendedProfessional => _recommendedProfessional;
  bool get crisisDetected => _crisisDetected;

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _messages.add(
      ChatMessage(
          text: trimmed, sender: ChatSender.user, createdAt: DateTime.now()),
    );
    notifyListeners();

    if (hasReachedLimit) {
      _recommendedProfessional ??= 'Counsellor';
      notifyListeners();
      return;
    }

    _isTyping = true;
    notifyListeners();

    try {
      final response = await _aiService.sendMessage(trimmed,
          messageCount: _aiReplies, recentHistory: _messages);
      _aiReplies += 1;
      _recommendedProfessional = response.recommendedProfessional;
      _crisisDetected = response.crisisDetected;
      _messages.add(
        ChatMessage(
            text: response.reply,
            sender: ChatSender.ai,
            createdAt: DateTime.now()),
      );
    } catch (_) {
      _messages.add(
        ChatMessage(
          text:
              'Something got in the way, but I am still here. Please check your connection and try again.',
          sender: ChatSender.ai,
          createdAt: DateTime.now(),
        ),
      );
    } finally {
      _isTyping = false;
    }
    notifyListeners();
  }
}
