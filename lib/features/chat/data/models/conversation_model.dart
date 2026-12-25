import 'package:localfixers/features/chat/data/models/message_model.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';

class ConversationModel extends Conversation {
  const ConversationModel({
    required super.id,
    required super.buyerName,
    required super.sellerName,
    required super.serviceTitle,
    required super.category,
    super.bookingId,
    super.bookingStatusLabel,
    super.servicePrice,
    super.isSellerOnline = true,
    super.unreadForBuyer = 0,
    super.unreadForSeller = 0,
    required super.messages,
  });

  factory ConversationModel.fromMap(Map<String, dynamic> map, String id) {
    final rawMessages = (map['messages'] as List<dynamic>? ?? []);
    return ConversationModel(
      id: map['id'] as String? ?? id,
      buyerName: map['buyerName'] as String? ?? '',
      sellerName: map['sellerName'] as String? ?? '',
      serviceTitle: map['serviceTitle'] as String? ?? '',
      category: map['category'] as String? ?? '',
      bookingId: map['bookingId'] as String?,
      bookingStatusLabel: map['bookingStatusLabel'] as String?,
      servicePrice: (map['servicePrice'] as num?)?.toDouble(),
      isSellerOnline: map['isSellerOnline'] as bool? ?? true,
      unreadForBuyer: map['unreadForBuyer'] as int? ?? 0,
      unreadForSeller: map['unreadForSeller'] as int? ?? 0,
      messages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map((m) => MessageModel.fromMap(m, m['id'] as String? ?? ''))
          .toList(),
    );
  }
}
