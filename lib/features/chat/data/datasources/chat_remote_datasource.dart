import 'package:localfixers/features/chat/domain/entities/chat_message.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';

class ChatRemoteDatasource {
  final List<Conversation> _conversations = [
    Conversation(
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
          text:
              'Confirmed, Elena! I will bring eco-friendly marble polish as requested.',
          timestamp: DateTime(2026, 12, 25, 9, 28),
          isRead: false,
        ),
      ],
    ),
    Conversation(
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
          text:
              'Also let me know if I need to have the neutral wire checked beforehand.',
          timestamp: DateTime(2026, 12, 25, 10, 7),
          isRead: false,
        ),
      ],
    ),
    Conversation(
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
          text:
              'Hi Sophia, I have the brass faucet gasket ready for tomorrow at 3:30 PM.',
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

  List<Conversation> getConversations() => _conversations;

  void insertAtTop(Conversation conversation) {
    _conversations.insert(0, conversation);
  }

  void replaceAt(int index, Conversation conversation) {
    _conversations[index] = conversation;
  }
}
