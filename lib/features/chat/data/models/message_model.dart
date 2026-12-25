import 'package:localfixers/features/chat/domain/entities/chat_message.dart';

class MessageModel extends ChatMessage {
  const MessageModel({
    required super.id,
    required super.sender,
    required super.text,
    required super.timestamp,
    super.isRead = true,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map, String id) {
    return MessageModel(
      id: map['id'] as String? ?? id,
      sender: map['sender'] == 'seller' ? ChatRole.seller : ChatRole.buyer,
      text: map['text'] as String? ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
      isRead: map['isRead'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender': sender.name,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
    };
  }
}
