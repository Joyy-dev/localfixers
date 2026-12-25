import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/date_formatter.dart';
import 'package:localfixers/features/bookings/presentation/widgets/booking_filters.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/presentation/controllers/chat_controller.dart';
import 'package:localfixers/features/chat/presentation/pages/chat_detail_page.dart';
import 'package:localfixers/features/chat/presentation/widgets/conversation_card.dart';
import 'package:localfixers/features/marketplace/domain/entities/service.dart';
import 'package:localfixers/features/marketplace/presentation/controllers/service_controller.dart';
import 'package:provider/provider.dart';

class ChatListPage extends StatefulWidget {
  final ChatRole role;

  const ChatListPage({
    super.key,
    required this.role,
  });

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _selectedFilter = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _isBuyer => widget.role == ChatRole.buyer;

  void _openConversation(Conversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatDetailPage(
          conversationId: conversation.id,
          viewerRole: widget.role,
        ),
      ),
    );
  }

  void _startSellerConversation(Service service) {
    final conversation = context.read<ChatController>().startOrGetConversation(
          sellerName: service.sellerName,
          serviceTitle: service.title,
          category: service.serviceCategory,
          servicePrice: service.price,
        );
    _openConversation(conversation);
  }

  Future<void> _showSellerPickerSheet() async {
    final services = context.read<ServiceController>().services;
    final selected = await showModalBottomSheet<Service>(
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

  @override
  Widget build(BuildContext context) {
    final chatController = context.watch<ChatController>();
    final allConversations = chatController.conversationsFor(widget.role);
    final unreadCount = chatController.totalUnreadFor(widget.role);
    final activeJobCount =
        allConversations.where((c) => c.bookingId != null).length;

    final visibleConversations = chatController.conversationsFor(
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
              color: AppColors.navy,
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
              backgroundColor: AppColors.navy,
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
                color: AppColors.navy,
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
                prefixIcon: const Icon(Icons.search, color: AppColors.navy),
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
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
              ),
            ),
            const SizedBox(height: 14),
            BookingFilters(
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
                  child: ConversationCard(
                    conversation: conversation,
                    viewerRole: widget.role,
                    timestampLabel: conversation.lastMessage != null
                        ? DateFormatter.formatConversationTimestamp(
                            conversation.lastMessage!.timestamp,
                          )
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
        color: AppColors.navy,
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
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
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
        border: Border.all(color: AppColors.subtleBorder),
      ),
      child: Column(
        children: [
          Icon(Icons.forum_outlined, size: 40, color: Colors.grey[500]),
          const SizedBox(height: 12),
          Text(
            isBuyer ? 'No matching conversations' : 'No client messages found',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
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
                backgroundColor: AppColors.navy,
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
  final List<Service> services;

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
      return s.sellerName.toLowerCase().contains(q) ||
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
                  color: AppColors.navy,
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
                  fillColor: AppColors.scaffoldBackground,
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
                        side: const BorderSide(color: AppColors.subtleBorder),
                      ),
                      tileColor: Colors.white,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.navy,
                        child: Text(
                          service.sellerName[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        service.sellerName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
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
                          color: AppColors.scaffoldBackground,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Chat',
                          style: TextStyle(
                            color: AppColors.navy,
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
