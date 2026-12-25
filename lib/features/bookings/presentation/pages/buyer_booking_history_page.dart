import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/currency_formatter.dart';
import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';
import 'package:localfixers/features/bookings/presentation/controllers/booking_controller.dart';
import 'package:localfixers/features/bookings/presentation/pages/booking_page.dart';
import 'package:localfixers/features/bookings/presentation/widgets/booking_card.dart';
import 'package:localfixers/features/bookings/presentation/widgets/booking_filters.dart';
import 'package:localfixers/features/bookings/presentation/widgets/booking_status_badge.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/presentation/controllers/chat_controller.dart';
import 'package:localfixers/features/chat/presentation/pages/chat_detail_page.dart';
import 'package:provider/provider.dart';

class BuyerBookingHistoryPage extends StatefulWidget {
  const BuyerBookingHistoryPage({super.key});

  @override
  State<BuyerBookingHistoryPage> createState() =>
      _BuyerBookingHistoryPageState();
}

class _BuyerBookingHistoryPageState extends State<BuyerBookingHistoryPage> {
  int _selectedFilter = 0;

  List<Booking> _itemsForTab(List<Booking> bookings, int index) {
    switch (index) {
      case 0:
        return bookings
            .where((b) =>
                b.status == BookingStatus.confirmed ||
                b.status == BookingStatus.inProgress)
            .toList();
      case 1:
        return bookings
            .where((b) => b.status == BookingStatus.pending)
            .toList();
      case 2:
        return bookings
            .where((b) => b.status == BookingStatus.completed)
            .toList();
      case 3:
      default:
        return bookings
            .where((b) =>
                b.status == BookingStatus.cancelled ||
                b.status == BookingStatus.declined)
            .toList();
    }
  }

  Future<void> _confirmCancel(Booking item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: Text(
          'Cancel "${item.serviceTitle}" scheduled for ${item.dateLabel} at ${item.timeSlot}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Booking'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cancel Service'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<BookingController>().cancelBuyerBooking(item.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking ${item.id} cancelled.')),
      );
    }
  }

  Future<void> _openReviewSheet(Booking item) async {
    double selectedRating = item.rating ?? 5.0;
    final result = await showModalBottomSheet<double>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rate ${item.counterpartyName}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.serviceTitle,
                    style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final star = i + 1;
                      return IconButton(
                        iconSize: 36,
                        onPressed: () {
                          setSheetState(() => selectedRating = star.toDouble());
                        },
                        icon: Icon(
                          star <= selectedRating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: AppColors.starAmber,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, selectedRating),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Submit Review'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (result != null && mounted) {
      context.read<BookingController>().rateBuyerBooking(item.id, result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Thanks! Rated ${result.toInt()} ★.')),
      );
    }
  }

  void _openChatForBooking(Booking item) {
    final conversation = context.read<ChatController>().startOrGetConversation(
          sellerName: item.counterpartyName,
          serviceTitle: item.serviceTitle,
          category: item.category,
          bookingId: item.id,
          bookingStatusLabel: item.status.label,
          servicePrice: item.price,
        );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatDetailPage(
          conversationId: conversation.id,
          viewerRole: ChatRole.buyer,
        ),
      ),
    );
  }

  void _showBookingDetails(Booking item) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Booking #${item.id}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  BookingStatusBadge(status: item.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item.serviceTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Provider: ${item.counterpartyName}',
                style: const TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              BookingInfoRow(
                icon: Icons.calendar_today_outlined,
                text: '${item.dateLabel} • ${item.timeSlot} (${item.duration})',
              ),
              const SizedBox(height: 10),
              BookingInfoRow(
                icon: Icons.location_on_outlined,
                text: item.address,
              ),
              if (item.notes != null) ...[
                const SizedBox(height: 10),
                BookingInfoRow(
                  icon: Icons.notes_outlined,
                  text: item.notes!,
                ),
              ],
              const Divider(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Service Fee',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(item.price),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _openChatForBooking(item);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.navy),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: Text('Message ${item.counterpartyName}'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToBookScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookingPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookings = context.watch<BookingController>().buyerBookings;
    final upcoming = _itemsForTab(bookings, 0);
    final pending = _itemsForTab(bookings, 1);
    final completed = _itemsForTab(bookings, 2);
    final cancelled = _itemsForTab(bookings, 3);
    final visibleItems = _itemsForTab(bookings, _selectedFilter);
    final nextAppointment = upcoming.isNotEmpty ? upcoming.first : null;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            child: Icon(Icons.person),
          ),
        ),
        title: const Text('Local Fixers'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text(
              'Bookings',
              style: TextStyle(
                fontSize: 30,
                color: AppColors.navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Manage your premium concierge services and upcoming experiences',
              style: TextStyle(fontSize: 15, color: Colors.grey[700]),
            ),
            if (nextAppointment != null) ...[
              const SizedBox(height: 18),
              _NextAppointmentBanner(
                item: nextAppointment,
                onTapDetails: () => _showBookingDetails(nextAppointment),
              ),
            ],
            const SizedBox(height: 20),
            BookingFilters(
              selectedIndex: _selectedFilter,
              onSelected: (index) => setState(() => _selectedFilter = index),
              tabs: [
                BookingFilterTab(label: 'Upcoming', count: upcoming.length),
                BookingFilterTab(label: 'Pending', count: pending.length),
                BookingFilterTab(label: 'Completed', count: completed.length),
                BookingFilterTab(label: 'Cancelled', count: cancelled.length),
              ],
            ),
            const SizedBox(height: 16),
            if (visibleItems.isEmpty)
              const BookingEmptyState(
                icon: Icons.event_available_outlined,
                title: 'No bookings here yet',
                subtitle:
                    'Explore curated local fixers to schedule your next concierge appointment.',
              )
            else
              ...visibleItems.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: BookingCard.standard(
                    booking: item,
                    onTap: () => _showBookingDetails(item),
                    actions: _buildBuyerActions(item),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBuyerActions(Booking item) {
    final isActive = item.status == BookingStatus.confirmed ||
        item.status == BookingStatus.pending ||
        item.status == BookingStatus.inProgress;

    if (isActive) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _confirmCancel(item),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: Color(0xFFFCA5A5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: () => _openChatForBooking(item),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.slateBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Message'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: _navigateToBookScreen,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Reschedule'),
            ),
          ),
        ],
      );
    }

    if (item.status == BookingStatus.completed) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _openReviewSheet(item),
              icon: const Icon(Icons.star_outline, size: 18),
              label: Text(
                item.rating != null
                    ? 'Rated ${item.rating!.toInt()} ★'
                    : 'Leave Review',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.navy),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: _navigateToBookScreen,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Book Again'),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _navigateToBookScreen,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Text('Book Again'),
      ),
    );
  }
}

class _NextAppointmentBanner extends StatelessWidget {
  final Booking item;
  final VoidCallback onTapDetails;

  const _NextAppointmentBanner({
    required this.item,
    required this.onTapDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'NEXT APPOINTMENT',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11.5,
                  letterSpacing: 1,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(110, 67, 92, 159),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${item.dateLabel} • ${item.timeSlot.split(' - ').first}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.serviceTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'with ${item.counterpartyName} • ${item.duration}',
            style: const TextStyle(color: Colors.white70, fontSize: 13.5),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: Colors.white70,
                    size: 16,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Insured Concierge',
                    style: TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                ],
              ),
              TextButton(
                onPressed: onTapDetails,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.navy,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'View Details',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
