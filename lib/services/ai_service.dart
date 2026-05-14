import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/chat_message.dart';

class AiResponse {
  const AiResponse({
    required this.reply,
    required this.urgency,
    required this.crisisDetected,
    required this.recommendedProfessional,
    required this.mode,
  });

  final String reply;
  final String urgency;
  final bool crisisDetected;
  final String? recommendedProfessional;
  final String mode;

  factory AiResponse.fromMap(Map<String, dynamic> map) {
    return AiResponse(
      reply: (map['reply'] as String?) ??
          'I am here with you. Let us take this one breath at a time.',
      urgency: (map['urgency'] as String?) ?? 'low',
      crisisDetected: (map['crisisDetected'] as bool?) ?? false,
      recommendedProfessional: map['recommendedProfessional'] as String?,
      mode: (map['mode'] as String?) ?? 'chat',
    );
  }
}

class AiService {
  AiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  http.Client get client => _client;

  Future<AiResponse> sendMessage(
    String message, {
    int messageCount = 0,
    List<ChatMessage> recentHistory = const [],
  }) async {
    if (SupabaseConfig.isConfigured) {
      try {
        final response = await Supabase.instance.client.functions.invoke(
          'ai-chat',
          body: {
            'message': message,
            'messageCount': messageCount,
            'history': recentHistory
                .map((chat) => {
                      'role':
                          chat.sender == ChatSender.user ? 'user' : 'assistant',
                      'content': chat.text,
                    })
                .toList(),
          },
        );
        final data = response.data;
        if (data is Map<String, dynamic>) return AiResponse.fromMap(data);
        if (data is Map) {
          return AiResponse.fromMap(Map<String, dynamic>.from(data));
        }
      } catch (_) {
        return const AiResponse(
          reply:
              'Something got in the way, but I am still here. Please check your connection and try again.',
          urgency: 'low',
          crisisDetected: false,
          recommendedProfessional: null,
          mode: 'fallback',
        );
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 650));
    final lower = message.toLowerCase();
    final crisis = lower.contains('suicide') ||
        lower.contains('kill myself') ||
        lower.contains('harm myself');
    final recommendation = _recommendationFor(lower, crisis: crisis);
    return AiResponse(
      reply: crisis
          ? 'You Are Not Alone. Your safety matters right now. Please reach urgent support or talk to a professional immediately.'
          : 'You sound like you have been carrying a lot. It is okay to pause here. Let us take this one step at a time.',
      urgency: crisis ? 'critical' : 'low',
      crisisDetected: crisis,
      recommendedProfessional: recommendation,
      mode: crisis ? 'crisis' : 'chat',
    );
  }

  String? _recommendationFor(String lower, {required bool crisis}) {
    if (crisis ||
        lower.contains('violent') ||
        lower.contains('unstable') ||
        lower.contains('suicidal')) {
      return 'Psychiatrist';
    }
    if (lower.contains('faith') ||
        lower.contains('pray') ||
        lower.contains('spiritual')) {
      return 'Faith-based Counsellor';
    }
    if (lower.contains('grief') ||
        lower.contains('heartbreak') ||
        lower.contains('relationship') ||
        lower.contains('family')) {
      return 'Counsellor';
    }
    if (lower.contains('panic') ||
        lower.contains('anxiety') ||
        lower.contains('trauma') ||
        lower.contains('depression')) {
      return 'Psychologist';
    }
    if (lower.contains('stress') ||
        lower.contains('burnout') ||
        lower.contains('overwhelmed') ||
        lower.contains('tired')) {
      return 'Therapist';
    }
    return null;
  }
}
