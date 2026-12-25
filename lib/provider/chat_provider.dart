import 'package:flutter/material.dart';
import 'package:localfixers/models/chat_models.dart';

class ChatProvider with ChangeNotifier {
  final List<ChatConversation> _conversations = [
    ChatConversation(
      id: 'chat-julian-elena',
      buyerName: 'Elena Sterling',
      sellerName: 'Julian Vance',
      serviceTitle: 'Elite Home Sanctuary Package',
      category: 'Cleaning',
      bookingId: 'LF-2048',
      bookingStatusLabel: 'Confirmed',
      servicePrice: 199,
      isSellerOnline: true,
      unreadForBuyer: 1,
      unreadForSeller: 0,
      messages: [
        ChatMessage(
          id: 'm1',
          sender: ChatRole.buyer,
          text: 'Hi Julian! Confirming our Friday morning slot at 10:00 AM.',
          timestamp: DateTime(2026, 12, 25, 9, 15),
        ),
        ChatMessage(
          id: 'm2',
          sender: ChatRole.seller,
          text: 'Confirmed, Elena! I will bring eco-friendly marble polish as requested.',
          timestamp: DateTime(2026, 12, 25, 9, 28),
          isRead: false,
        ),
      ],
    ),
    ChatConversation(
      id: 'chat-ladyd-marcus',
      buyerName: 'Marcus Chen',
      sellerName: 'Lady D',
      serviceTitle: 'Smart Home Integration',
      category: 'Electrician',
      bookingId: 'JOB-3109',
      bookingStatusLabel: 'Pending',
      servicePrice: 145,
      isSellerOnline: true,
      unreadForBuyer: 0,
      unreadForSeller: 2,
      messages: [
        ChatMessage(
          id: 'm3',
          sender: ChatRole.buyer,
          text: 'Hello! Can you pair 2 hallway dimmers with Apple HomeKit?',
          timestamp: DateTime(2026, 12, 25, 10, 5),
        ),
        ChatMessage(
          id: 'm4',
          sender: ChatRole.buyer,
          text: 'Also let me know if I need to have the neutral wire checked beforehand.',
          timestamp: DateTime(2026, 12, 25, 10, 7),
          isRead: false,
        ),
      ],
    ),
    ChatConversation(
      id: 'chat-jack-sophia',
      buyerName: 'Sophia Laurent',
      sellerName: 'Jack Mayor',
      serviceTitle: 'Master Plumbing Solutions',
      category: 'Plumbing',
      bookingId: 'JOB-3092',
      bookingStatusLabel: 'Confirmed',
      servicePrice: 260,
      isSellerOnline: false,
      unreadForBuyer: 0,
      unreadForSeller: 0,
      messages: [
        ChatMessage(
          id: 'm5',
          sender: ChatRole.seller,
          text: 'Hi Sophia, I have the brass faucet gasket ready for tomorrow at 3:30 PM.',
          timestamp: DateTime(2026, 12, 24, 17, 40),
        ),
        ChatMessage(
          id: 'm6',
          sender: ChatRole.buyer,
          text: 'Perfect, thank you Jack! The concierge will let you up.',
          timestamp: DateTime(2026, 12, 24, 17, 52),
        ),
      ],
    ),
  ];

  List<ChatConversation> conversationsFor(
    ChatRole role, {
    String query = '',
    bool unreadOnly = false,
    bool activeBookingOnly = false,
  }) {
    final normalized = query.trim().toLowerCase();
    final filtered = _conversations.where((conv) {
      if (unreadOnly && conv.unreadCount(role) == 0) {
        return false;
      }
      if (activeBookingOnly && conv.bookingId == null) {
        return false;
      }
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

  int totalUnreadFor(ChatRole role) {
    return _conversations.fold<int>(
      0,
      (sum, conv) => sum + conv.unreadCount(role),
    );
  }

  ChatConversation? findById(String id) {
    for (final conv in _conversations) {
      if (conv.id == id) return conv;
    }
    return null;
  }

  /// Finds an existing conversation between [buyerName] and [sellerName],
  /// or creates a new one so a buyer can immediately message any seller.
  ChatConversation startOrGetConversation({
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
        serviceTitle: serviceTitle.isNotEmpty ? serviceTitle : existing.serviceTitle,
        category: category.isNotEmpty ? category : existing.category,
        bookingId: bookingId ?? existing.bookingId,
        bookingStatusLabel: bookingStatusLabel ?? existing.bookingStatusLabel,
        servicePrice: servicePrice ?? existing.servicePrice,
      );
      _conversations[existingIndex] = updated;
      notifyListeners();
      return updated;
    }

    final created = ChatConversation(
      id: 'chat-${DateTime.now().microsecondsSinceEpoch}',
      buyerName: buyerName,
      sellerName: sellerName,
      serviceTitle: serviceTitle,
      category: category,
      bookingId: bookingId,
      bookingStatusLabel: bookingStatusLabel,
      servicePrice: servicePrice,
      isSellerOnline: true,
      messages: [],
    );

    _conversations.insert(0, created);
    notifyListeners();
    return created;
  }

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

    _conversations[idx] = updated;
    notifyListeners();
  }

  void markAsRead({
    required String conversationId,
    required ChatRole viewerRole,
  }) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;

    final conv = _conversations[idx];
    if (conv.unreadCount(viewerRole) == 0) return;

    _conversations[idx] = conv.copyWith(
      unreadForBuyer: viewerRole == ChatRole.buyer ? 0 : conv.unreadForBuyer,
      unreadForSeller: viewerRole == ChatRole.seller ? 0 : conv.unreadForSeller,
    );
    notifyListeners();
  }
}
