enum ChatRole {
  buyer,
  seller,
}

class ChatMessage {
  final String id;
  final ChatRole sender;
  final String text;
  final DateTime timestamp;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isRead = true,
  });
}
