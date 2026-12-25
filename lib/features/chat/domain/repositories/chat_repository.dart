import 'package:localfixers/features/chat/domain/entities/chat_message.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';

abstract class ChatRepository {
  List<Conversation> conversationsFor(
    ChatRole role, {
    String query = '',
    bool unreadOnly = false,
    bool activeBookingOnly = false,
  });

  int totalUnreadFor(ChatRole role);

  Conversation? findById(String id);

  Conversation startOrGetConversation({
    required String sellerName,
    required String serviceTitle,
    required String category,
    String buyerName = 'Elena Sterling',
    String? bookingId,
    String? bookingStatusLabel,
    double? servicePrice,
  });

  void sendMessage({
    required String conversationId,
    required ChatRole sender,
    required String text,
  });

  void markAsRead({
    required String conversationId,
    required ChatRole viewerRole,
  });
}
