import 'package:localfixers/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:localfixers/features/chat/domain/entities/chat_message.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDatasource _remoteDatasource;

  ChatRepositoryImpl({ChatRemoteDatasource? remoteDatasource})
      : _remoteDatasource = remoteDatasource ?? ChatRemoteDatasource();

  List<Conversation> get _conversations => _remoteDatasource.getConversations();

  @override
  List<Conversation> conversationsFor(
    ChatRole role, {
    String query = '',
    bool unreadOnly = false,
    bool activeBookingOnly = false,
  }) {
    final normalized = query.trim().toLowerCase();
    final filtered = _conversations.where((conv) {
      if (unreadOnly && conv.unreadCount(role) == 0) return false;
      if (activeBookingOnly && conv.bookingId == null) return false;
      if (normalized.isNotEmpty) {
        final counterparty = conv.counterpartyName(role).toLowerCase();
        final service = conv.serviceTitle.toLowerCase();
        final category = conv.category.toLowerCase();
        if (!counterparty.contains(normalized) &&
            !service.contains(normalized) &&
            !category.contains(normalized)) {
          return false;
        }
      }
      return true;
    }).toList();

    filtered.sort((a, b) => b.lastActivityAt.compareTo(a.lastActivityAt));
    return filtered;
  }

  @override
  int totalUnreadFor(ChatRole role) {
    return _conversations.fold<int>(
      0,
      (sum, conv) => sum + conv.unreadCount(role),
    );
  }

  @override
  Conversation? findById(String id) {
    for (final conv in _conversations) {
      if (conv.id == id) return conv;
    }
    return null;
  }

  @override
  Conversation startOrGetConversation({
    required String sellerName,
    required String serviceTitle,
    required String category,
    String buyerName = 'Elena Sterling',
    String? bookingId,
    String? bookingStatusLabel,
    double? servicePrice,
  }) {
    final existingIndex = _conversations.indexWhere(
      (c) =>
          c.sellerName.toLowerCase() == sellerName.toLowerCase() &&
          c.buyerName.toLowerCase() == buyerName.toLowerCase(),
    );

    if (existingIndex != -1) {
      final existing = _conversations[existingIndex];
      final updated = existing.copyWith(
        serviceTitle:
            serviceTitle.isNotEmpty ? serviceTitle : existing.serviceTitle,
        category: category.isNotEmpty ? category : existing.category,
        bookingId: bookingId ?? existing.bookingId,
        bookingStatusLabel: bookingStatusLabel ?? existing.bookingStatusLabel,
        servicePrice: servicePrice ?? existing.servicePrice,
      );
      _remoteDatasource.replaceAt(existingIndex, updated);
      return updated;
    }

    final created = Conversation(
      id: 'chat-${DateTime.now().microsecondsSinceEpoch}',
      buyerName: buyerName,
      sellerName: sellerName,
      serviceTitle: serviceTitle,
      category: category,
      bookingId: bookingId,
      bookingStatusLabel: bookingStatusLabel,
      servicePrice: servicePrice,
      isSellerOnline: true,
      messages: const [],
    );

    _remoteDatasource.insertAtTop(created);
    return created;
  }

  @override
  void sendMessage({
    required String conversationId,
    required ChatRole sender,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;

    final conv = _conversations[idx];
    final newMessage = ChatMessage(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      sender: sender,
      text: trimmed,
      timestamp: DateTime.now(),
      isRead: false,
    );

    final updated = conv.copyWith(
      messages: [...conv.messages, newMessage],
      unreadForBuyer:
          sender == ChatRole.seller ? conv.unreadForBuyer + 1 : 0,
      unreadForSeller:
          sender == ChatRole.buyer ? conv.unreadForSeller + 1 : 0,
    );

    _remoteDatasource.replaceAt(idx, updated);
  }

  @override
  void markAsRead({
    required String conversationId,
    required ChatRole viewerRole,
  }) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;

    final conv = _conversations[idx];
    if (conv.unreadCount(viewerRole) == 0) return;

    _remoteDatasource.replaceAt(
      idx,
      conv.copyWith(
        unreadForBuyer:
            viewerRole == ChatRole.buyer ? 0 : conv.unreadForBuyer,
        unreadForSeller:
            viewerRole == ChatRole.seller ? 0 : conv.unreadForSeller,
      ),
    );
  }
}
