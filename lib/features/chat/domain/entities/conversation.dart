import 'package:localfixers/features/chat/domain/entities/chat_message.dart';

export 'package:localfixers/features/chat/domain/entities/chat_message.dart'
    show ChatRole;

class Conversation {
  final String id;
  final String buyerName;
  final String sellerName;
  final String serviceTitle;
  final String category;
  final String? bookingId;
  final String? bookingStatusLabel;
  final double? servicePrice;
  final bool isSellerOnline;
  final int unreadForBuyer;
  final int unreadForSeller;
  final List<ChatMessage> messages;

  const Conversation({
    required this.id,
    required this.buyerName,
    required this.sellerName,
    required this.serviceTitle,
    required this.category,
    this.bookingId,
    this.bookingStatusLabel,
    this.servicePrice,
    this.isSellerOnline = true,
    this.unreadForBuyer = 0,
    this.unreadForSeller = 0,
    required this.messages,
  });

  String counterpartyName(ChatRole viewerRole) {
    return viewerRole == ChatRole.buyer ? sellerName : buyerName;
  }

  int unreadCount(ChatRole viewerRole) {
    return viewerRole == ChatRole.buyer ? unreadForBuyer : unreadForSeller;
  }

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  DateTime get lastActivityAt => messages.isEmpty
      ? DateTime.fromMillisecondsSinceEpoch(0)
      : messages.last.timestamp;

  Conversation copyWith({
    String? serviceTitle,
    String? category,
    String? bookingId,
    String? bookingStatusLabel,
    double? servicePrice,
    bool? isSellerOnline,
    int? unreadForBuyer,
    int? unreadForSeller,
    List<ChatMessage>? messages,
  }) {
    return Conversation(
      id: id,
      buyerName: buyerName,
      sellerName: sellerName,
      serviceTitle: serviceTitle ?? this.serviceTitle,
      category: category ?? this.category,
      bookingId: bookingId ?? this.bookingId,
      bookingStatusLabel: bookingStatusLabel ?? this.bookingStatusLabel,
      servicePrice: servicePrice ?? this.servicePrice,
      isSellerOnline: isSellerOnline ?? this.isSellerOnline,
      unreadForBuyer: unreadForBuyer ?? this.unreadForBuyer,
      unreadForSeller: unreadForSeller ?? this.unreadForSeller,
      messages: messages ?? this.messages,
    );
  }
}
