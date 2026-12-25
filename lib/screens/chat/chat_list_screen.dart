import 'package:flutter/material.dart';
import 'package:localfixers/models/chat_models.dart';
import 'package:localfixers/provider/chat_provider.dart';
import 'package:localfixers/provider/local_services.dart';
import 'package:localfixers/provider/services.dart';
import 'package:localfixers/screens/chat/chat_detail_screen.dart';
import 'package:localfixers/widget/booking_card_widgets.dart';
import 'package:provider/provider.dart';

class ChatListScreen extends StatefulWidget {
  final ChatRole role;

  const ChatListScreen({
    super.key,
    required this.role,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _selectedFilter = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _isBuyer => widget.role == ChatRole.buyer;

  void _openConversation(ChatConversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatDetailScreen(
          conversationId: conversation.id,
          viewerRole: widget.role,
        ),
      ),
    );
  }

  void _startSellerConversation(Services service) {
    final chatProvider = context.read<ChatProvider>();
    final conversation = chatProvider.startOrGetConversation(
      sellerName: service.sellername,
      serviceTitle: service.title,
      category: service.serviceCategory,
      servicePrice: service.price,
    );
    _openConversation(conversation);
  }

  Future<void> _showSellerPickerSheet() async {
    final services = context.read<LocalServices>().serviceList;
    final selected = await showModalBottomSheet<Services>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _SellerPickerSheet(services: services),
    );

    if (selected != null && mounted) {
      _startSellerConversation(selected);
    }
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    }
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final allConversations = chatProvider.conversationsFor(widget.role);
    final unreadCount = chatProvider.totalUnreadFor(widget.role);
    final activeJobCount =
        allConversations.where((c) => c.bookingId != null).length;

    final visibleConversations = chatProvider.conversationsFor(
      widget.role,
      query: _query,
      unreadOnly: _selectedFilter == 1,
      activeBookingOnly: !_isBuyer && _selectedFilter == 2,
    );

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(
              _isBuyer ? Icons.person : Icons.storefront_outlined,
              color: BookingColors.navy,
            ),
          ),
        ),
        title: Text(_isBuyer ? 'Local Fixers' : 'Local Fixers • Pro'),
        actions: [
          if (_isBuyer)
            TextButton.icon(
              onPressed: _showSellerPickerSheet,
              icon: const Icon(Icons.add_comment_outlined, size: 18),
              label: const Text(
                'New Chat',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          else
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_outlined),
            ),
        ],
      ),
      floatingActionButton: _isBuyer
          ? FloatingActionButton.extended(
              onPressed: _showSellerPickerSheet,
              backgroundColor: BookingColors.navy,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text(
                'Message Seller',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          children: [
            Text(
              _isBuyer ? 'Messages' : 'Client Messages',
              style: const TextStyle(
                fontSize: 30,
                color: BookingColors.navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isBuyer
                  ? 'Chat directly with service experts and track booking updates'
                  : 'Respond to client inquiries, confirm job details, and share arrival updates',
              style: TextStyle(fontSize: 15, color: Colors.grey[700]),
            ),
            if (!_isBuyer) ...[
              const SizedBox(height: 16),
              _SellerChatOverviewCard(
                totalThreads: allConversations.length,
                unreadThreads: unreadCount,
                activeJobThreads: activeJobCount,
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: _isBuyer
                    ? 'Search experts or services...'
                    : 'Search clients or job titles...',
                prefixIcon: const Icon(Icons.search, color: BookingColors.navy),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close, size: 18),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFD6DCF5)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFD6DCF5)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            BookingFilterBar(
              selectedIndex: _selectedFilter,
              onSelected: (index) => setState(() => _selectedFilter = index),
              tabs: [
                BookingFilterTab(
                  label: _isBuyer ? 'All' : 'All Clients',
                  count: allConversations.length,
                ),
                BookingFilterTab(label: 'Unread', count: unreadCount),
                if (!_isBuyer)
                  BookingFilterTab(
                    label: 'Active Jobs',
                    count: activeJobCount,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (visibleConversations.isEmpty)
              _ChatEmptyState(
                isBuyer: _isBuyer,
                onStartConversation: _isBuyer ? _showSellerPickerSheet : null,
              )
            else
              ...visibleConversations.map(
                (conversation) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ConversationCard(
                    conversation: conversation,
                    viewerRole: widget.role,
                    timestampLabel: conversation.lastMessage != null
                        ? _formatTimestamp(conversation.lastMessage!.timestamp)
                        : 'New',
                    onTap: () => _openConversation(conversation),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SellerChatOverviewCard extends StatelessWidget {
  final int totalThreads;
  final int unreadThreads;
  final int activeJobThreads;

  const _SellerChatOverviewCard({
    required this.totalThreads,
    required this.unreadThreads,
    required this.activeJobThreads,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BookingColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _MetricItem(label: 'Open Threads', value: '$totalThreads'),
          _MetricItem(label: 'Unread', value: '$unreadThreads'),
          _MetricItem(label: 'Linked Jobs', value: '$activeJobThreads'),
        ],
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;

  const _MetricItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _ConversationCard extends StatelessWidget {
  final ChatConversation conversation;
  final ChatRole viewerRole;
  final String timestampLabel;
  final VoidCallback onTap;

  const _ConversationCard({
    required this.conversation,
    required this.viewerRole,
    required this.timestampLabel,
    required this.onTap,
  });

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isBuyer = viewerRole == ChatRole.buyer;
    final counterparty = conversation.counterpartyName(viewerRole);
    final unread = conversation.unreadCount(viewerRole);
    final lastMsg = conversation.lastMessage;
    final preview = lastMsg == null
        ? 'Tap to send your first message'
        : (lastMsg.sender == viewerRole ? 'You: ${lastMsg.text}' : lastMsg.text);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: unread > 0
                  ? BookingColors.navy.withValues(alpha: 0.35)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor:
                        isBuyer ? BookingColors.navy : BookingColors.green,
                    child: Text(
                      _initials(counterparty),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  if (isBuyer && conversation.isSellerOnline)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            counterparty,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: BookingColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timestampLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: unread > 0
                                ? BookingColors.navy
                                : Colors.grey[600],
                            fontWeight:
                                unread > 0 ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: BookingColors.softBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isBuyer
                                ? conversation.category
                                : (conversation.bookingId ??
                                    conversation.category),
                            style: const TextStyle(
                              fontSize: 11,
                              color: BookingColors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            conversation.serviceTitle,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: unread > 0
                                  ? const Color(0xFF0F172A)
                                  : Colors.grey[600],
                              fontWeight: unread > 0
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (unread > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: BookingColors.navy,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatEmptyState extends StatelessWidget {
  final bool isBuyer;
  final VoidCallback? onStartConversation;

  const _ChatEmptyState({
    required this.isBuyer,
    this.onStartConversation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.forum_outlined,
            size: 40,
            color: Colors.grey[500],
          ),
          const SizedBox(height: 12),
          Text(
            isBuyer ? 'No matching conversations' : 'No client messages found',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: BookingColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isBuyer
                ? 'Start a conversation with any service expert to ask questions or request a quote.'
                : 'Client inquiries and active job threads will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: Colors.grey[600]),
          ),
          if (isBuyer && onStartConversation != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onStartConversation,
              style: ElevatedButton.styleFrom(
                backgroundColor: BookingColors.navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_comment_outlined, size: 18),
              label: const Text('Start a Conversation'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SellerPickerSheet extends StatefulWidget {
  final List<Services> services;

  const _SellerPickerSheet({required this.services});

  @override
  State<_SellerPickerSheet> createState() => _SellerPickerSheetState();
}

class _SellerPickerSheetState extends State<_SellerPickerSheet> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.services.where((s) {
      final q = _filter.trim().toLowerCase();
      if (q.isEmpty) return true;
      return s.sellername.toLowerCase().contains(q) ||
          s.title.toLowerCase().contains(q) ||
          s.serviceCategory.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.45,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Start a Conversation',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: BookingColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Choose a seller to message about their service',
                style: TextStyle(fontSize: 13.5, color: Colors.grey[700]),
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (value) => setState(() => _filter = value),
                decoration: InputDecoration(
                  hintText: 'Filter sellers or categories...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: BookingColors.softBg,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final service = filtered[index];
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      tileColor: Colors.white,
                      leading: CircleAvatar(
                        backgroundColor: BookingColors.navy,
                        child: Text(
                          service.sellername[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        service.sellername,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: BookingColors.navy,
                        ),
                      ),
                      subtitle: Text(
                        '${service.serviceCategory} • ${service.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: BookingColors.softBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Chat',
                          style: TextStyle(
                            color: BookingColors.navy,
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      onTap: () => Navigator.pop(context, service),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
