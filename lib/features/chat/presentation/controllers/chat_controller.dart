import 'package:flutter/material.dart';
import 'package:localfixers/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:localfixers/features/chat/domain/entities/chat_message.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/domain/repositories/chat_repository.dart';

class ChatController with ChangeNotifier {
  final ChatRepository _repository;

  ChatController({ChatRepository? repository})
      : _repository = repository ?? ChatRepositoryImpl();

  List<Conversation> conversationsFor(
    ChatRole role, {
    String query = '',
    bool unreadOnly = false,
    bool activeBookingOnly = false,
  }) {
    return _repository.conversationsFor(
      role,
      query: query,
      unreadOnly: unreadOnly,
      activeBookingOnly: activeBookingOnly,
    );
  }

  int totalUnreadFor(ChatRole role) => _repository.totalUnreadFor(role);

  Conversation? findById(String id) => _repository.findById(id);

  Conversation startOrGetConversation({
    required String sellerName,
    required String serviceTitle,
    required String category,
    String buyerName = 'Elena Sterling',
    String? bookingId,
    String? bookingStatusLabel,
    double? servicePrice,
  }) {
    final result = _repository.startOrGetConversation(
      sellerName: sellerName,
      serviceTitle: serviceTitle,
      category: category,
      buyerName: buyerName,
      bookingId: bookingId,
      bookingStatusLabel: bookingStatusLabel,
      servicePrice: servicePrice,
    );
    notifyListeners();
    return result;
  }

  void sendMessage({
    required String conversationId,
    required ChatRole sender,
    required String text,
  }) {
    _repository.sendMessage(
      conversationId: conversationId,
      sender: sender,
      text: text,
    );
    notifyListeners();
  }

  void markAsRead({
    required String conversationId,
    required ChatRole viewerRole,
  }) {
    _repository.markAsRead(
      conversationId: conversationId,
      viewerRole: viewerRole,
    );
    notifyListeners();
  }
}
