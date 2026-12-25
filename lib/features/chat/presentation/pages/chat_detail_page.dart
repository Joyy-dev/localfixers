import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/currency_formatter.dart';
import 'package:localfixers/core/utils/date_formatter.dart';
import 'package:localfixers/features/bookings/presentation/pages/booking_page.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/presentation/controllers/chat_controller.dart';
import 'package:localfixers/features/chat/presentation/widgets/message_bubble.dart';
import 'package:localfixers/features/chat/presentation/widgets/message_input.dart';
import 'package:provider/provider.dart';

class ChatDetailPage extends StatefulWidget {
  final String conversationId;
  final ChatRole viewerRole;

  const ChatDetailPage({
    super.key,
    required this.conversationId,
    required this.viewerRole,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ChatController>().markAsRead(
              conversationId: widget.conversationId,
              viewerRole: widget.viewerRole,
            );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    context.read<ChatController>().sendMessage(
          conversationId: widget.conversationId,
          sender: widget.viewerRole,
          text: text,
        );
    _messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  List<String> get _quickReplies {
    if (widget.viewerRole == ChatRole.buyer) {
      return const [
        'Are you available this week?',
        'Can you share a quote?',
        'What should I prepare?',
      ];
    }
    return const [
      'I can do that time slot.',
      'On my way!',
      'Could you share the gate code?',
    ];
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final conversation =
        context.watch<ChatController>().findById(widget.conversationId);

    if (conversation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: const Center(child: Text('Conversation not found.')),
      );
    }

    final isBuyer = widget.viewerRole == ChatRole.buyer;
    final counterparty = conversation.counterpartyName(widget.viewerRole);
    final subtitle = isBuyer
        ? '${conversation.category} Expert${conversation.isSellerOnline ? ' • Online' : ''}'
        : 'Client • ${conversation.serviceTitle}';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: isBuyer ? AppColors.navy : AppColors.green,
                  child: Text(
                    _initials(counterparty),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (isBuyer && conversation.isSellerOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: AppColors.emerald,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    counterparty,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    subtitle,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isBuyer && conversation.isSellerOnline
                          ? AppColors.green
                          : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (isBuyer)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BookingPage()),
                  );
                },
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(Icons.calendar_today, size: 14),
                label: const Text(
                  'Book',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            )
          else if (conversation.bookingId != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    conversation.bookingId!,
                    style: const TextStyle(
                      color: AppColors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          _ContextBanner(
            conversation: conversation,
            viewerRole: widget.viewerRole,
          ),
          Expanded(
            child: conversation.messages.isEmpty
                ? _EmptyThreadPrompt(
                    counterpartyName: counterparty,
                    serviceTitle: conversation.serviceTitle,
                    viewerRole: widget.viewerRole,
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    itemCount: conversation.messages.length,
                    itemBuilder: (context, index) {
                      final message = conversation.messages[index];
                      final isMe = message.sender == widget.viewerRole;
                      return MessageBubble(
                        message: message,
                        isMe: isMe,
                        timeLabel:
                            DateFormatter.formatTime(message.timestamp),
                      );
                    },
                  ),
          ),
          _QuickReplyBar(
            replies: _quickReplies,
            onTapReply: (reply) {
              _messageController.text = reply;
              _messageController.selection = TextSelection.fromPosition(
                TextPosition(offset: reply.length),
              );
            },
          ),
          MessageInput(
            controller: _messageController,
            hintText: 'Message $counterparty...',
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }
}

class _ContextBanner extends StatelessWidget {
  final Conversation conversation;
  final ChatRole viewerRole;

  const _ContextBanner({
    required this.conversation,
    required this.viewerRole,
  });

  @override
  Widget build(BuildContext context) {
    final isBuyer = viewerRole == ChatRole.buyer;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isBuyer ? Icons.home_repair_service_outlined : Icons.work_outline,
              size: 18,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conversation.serviceTitle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    conversation.category,
                    if (conversation.bookingStatusLabel != null)
                      conversation.bookingStatusLabel!,
                  ].join(' • '),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (conversation.servicePrice != null)
            Text(
              CurrencyFormatter.formatWhole(conversation.servicePrice!),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppColors.green,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyThreadPrompt extends StatelessWidget {
  final String counterpartyName;
  final String serviceTitle;
  final ChatRole viewerRole;

  const _EmptyThreadPrompt({
    required this.counterpartyName,
    required this.serviceTitle,
    required this.viewerRole,
  });

  @override
  Widget build(BuildContext context) {
    final isBuyer = viewerRole == ChatRole.buyer;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 32,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isBuyer
                  ? 'Start chatting with $counterpartyName'
                  : 'Message $counterpartyName',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isBuyer
                  ? 'Ask about availability, pricing, or special requests for $serviceTitle.'
                  : 'Share arrival updates or clarify job details for $serviceTitle.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickReplyBar extends StatelessWidget {
  final List<String> replies;
  final ValueChanged<String> onTapReply;

  const _QuickReplyBar({
    required this.replies,
    required this.onTapReply,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        itemCount: replies.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final reply = replies[index];
          return ActionChip(
            label: Text(
              reply,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.navy,
                fontWeight: FontWeight.w500,
              ),
            ),
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.cardBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            onPressed: () => onTapReply(reply),
          );
        },
      ),
    );
  }
}
