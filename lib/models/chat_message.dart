enum ChatSender { user, ai }

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.sender,
    required this.createdAt,
  });

  final String text;
  final ChatSender sender;
  final DateTime createdAt;
}
