import 'package:flutter/material.dart';
import 'package:localfixers/models/booking_item.dart';
import 'package:localfixers/models/chat_models.dart';
import 'package:localfixers/provider/chat_provider.dart';
import 'package:localfixers/screens/booking_screens.dart';
import 'package:localfixers/screens/chat/chat_detail_screen.dart';
import 'package:localfixers/widget/booking_card_widgets.dart';
import 'package:provider/provider.dart';

class BookingHistoryScreens extends StatefulWidget {
  const BookingHistoryScreens({super.key});

  @override
  State<BookingHistoryScreens> createState() => _BookingHistoryScreensState();
}

class _BookingHistoryScreensState extends State<BookingHistoryScreens> {
  int _selectedFilter = 0;

  final List<BookingItem> _bookings = [
    const BookingItem(
      id: 'LF-2048',
      serviceTitle: 'Elite Home Sanctuary Package',
      category: 'Cleaning',
      counterpartyName: 'Julian Vance',
      counterpartySubtitle: 'Master Housekeeping Lead • 4.9 ★',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '10:00 AM - 12:30 PM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '2.5 Hours',
      price: 199.00,
      status: BookingStatus.confirmed,
      notes: 'Concierge keycard at front desk. Eco-friendly products requested.',
    ),
    const BookingItem(
      id: 'LF-2051',
      serviceTitle: 'Smart Home Integration',
      category: 'Electrician',
      counterpartyName: 'Lady D',
      counterpartySubtitle: 'Certified Automation Expert • 5.0 ★',
      dateLabel: 'Sun, Dec 28',
      timeSlot: '02:00 PM - 03:30 PM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '1.5 Hours',
      price: 98.00,
      status: BookingStatus.pending,
      notes: 'Bedroom dimmer switch & foyer smart lock calibration.',
    ),
    const BookingItem(
      id: 'LF-1984',
      serviceTitle: 'Artisan Garden Design',
      category: 'Gardening',
      counterpartyName: 'Tim Robbins',
      counterpartySubtitle: 'Estate Landscape Architect • 4.8 ★',
      dateLabel: 'Mon, Dec 15',
      timeSlot: '09:00 AM - 11:00 AM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '2.0 Hours',
      price: 85.00,
      status: BookingStatus.completed,
      rating: 5.0,
    ),
    const BookingItem(
      id: 'LF-1932',
      serviceTitle: 'Master Plumbing Solutions',
      category: 'Plumbing',
      counterpartyName: 'Jack Mayor',
      counterpartySubtitle: 'Senior Fixture Specialist • 4.7 ★',
      dateLabel: 'Wed, Dec 10',
      timeSlot: '04:00 PM - 05:30 PM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '1.5 Hours',
      price: 430.00,
      status: BookingStatus.cancelled,
    ),
  ];

  List<BookingItem> _itemsForTab(int index) {
    switch (index) {
      case 0:
        return _bookings
            .where((b) =>
                b.status == BookingStatus.confirmed ||
                b.status == BookingStatus.inProgress)
            .toList();
      case 1:
        return _bookings
            .where((b) => b.status == BookingStatus.pending)
            .toList();
      case 2:
        return _bookings
            .where((b) => b.status == BookingStatus.completed)
            .toList();
      case 3:
      default:
        return _bookings
            .where((b) =>
                b.status == BookingStatus.cancelled ||
                b.status == BookingStatus.declined)
            .toList();
    }
  }

  void _updateBooking(String id, BookingItem Function(BookingItem) transform) {
    setState(() {
      final idx = _bookings.indexWhere((b) => b.id == id);
      if (idx != -1) {
        _bookings[idx] = transform(_bookings[idx]);
      }
    });
  }

  Future<void> _confirmCancel(BookingItem item) async {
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
              backgroundColor: const Color(0xFFB91C1C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Cancel Service'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _updateBooking(
        item.id,
        (b) => b.copyWith(status: BookingStatus.cancelled),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking ${item.id} cancelled.')),
        );
      }
    }
  }

  Future<void> _openReviewSheet(BookingItem item) async {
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
                      color: BookingColors.navy,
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
                          setSheetState(() {
                            selectedRating = star.toDouble();
                          });
                        },
                        icon: Icon(
                          star <= selectedRating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: const Color(0xFFF59E0B),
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
                        backgroundColor: BookingColors.navy,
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

    if (result != null) {
      _updateBooking(item.id, (b) => b.copyWith(rating: result));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Thanks! Rated ${result.toInt()} ★.')),
        );
      }
    }
  }

  void _showBookingDetails(BookingItem item) {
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
                  BookingStatusPill(status: item.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item.serviceTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: BookingColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Provider: ${item.counterpartyName}',
                style: const TextStyle(
                  color: BookingColors.green,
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
                      color: BookingColors.navy,
                    ),
                  ),
                  Text(
                    '\$${item.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: BookingColors.navy,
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
                    final chatProvider = context.read<ChatProvider>();
                    Navigator.pop(ctx);
                    final conversation = chatProvider.startOrGetConversation(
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
                        builder: (_) => ChatDetailScreen(
                          conversationId: conversation.id,
                          viewerRole: ChatRole.buyer,
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BookingColors.navy,
                    side: const BorderSide(color: BookingColors.navy),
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
      MaterialPageRoute(builder: (_) => const BookingScreens()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = _itemsForTab(0);
    final pending = _itemsForTab(1);
    final completed = _itemsForTab(2);
    final cancelled = _itemsForTab(3);
    final visibleItems = _itemsForTab(_selectedFilter);
    final nextAppointment = upcoming.isNotEmpty ? upcoming.first : null;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: BookingColors.navy,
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
                color: BookingColors.navy,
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
            BookingFilterBar(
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
                  child: _BuyerBookingCard(
                    item: item,
                    onTap: () => _showBookingDetails(item),
                    onCancel: () => _confirmCancel(item),
                    onReschedule: _navigateToBookScreen,
                    onReview: () => _openReviewSheet(item),
                    onMessage: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Opening chat with ${item.counterpartyName}...',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NextAppointmentBanner extends StatelessWidget {
  final BookingItem item;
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
        color: BookingColors.navy,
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
              Row(
                children: const [
                  Icon(Icons.verified_user_outlined,
                      color: Colors.white70, size: 16),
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
                  foregroundColor: BookingColors.navy,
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

class _BuyerBookingCard extends StatelessWidget {
  final BookingItem item;
  final VoidCallback onTap;
  final VoidCallback onCancel;
  final VoidCallback onReschedule;
  final VoidCallback onReview;
  final VoidCallback onMessage;

  const _BuyerBookingCard({
    required this.item,
    required this.onTap,
    required this.onCancel,
    required this.onReschedule,
    required this.onReview,
    required this.onMessage,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = item.status == BookingStatus.confirmed ||
        item.status == BookingStatus.pending ||
        item.status == BookingStatus.inProgress;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: BookingColors.navy.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.category.toUpperCase(),
                  style: const TextStyle(
                    color: BookingColors.green,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                BookingStatusPill(status: item.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.serviceTitle,
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.bold,
                      color: BookingColors.navy,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '\$${item.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BookingColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: BookingColors.softBg,
                  child: Text(
                    item.counterpartyName[0],
                    style: const TextStyle(
                      color: BookingColors.navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.counterpartyName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: BookingColors.navy,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        item.counterpartySubtitle,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            BookingInfoRow(
              icon: Icons.schedule,
              text: '${item.dateLabel} • ${item.timeSlot} (${item.duration})',
            ),
            const SizedBox(height: 6),
            BookingInfoRow(
              icon: Icons.location_on_outlined,
              text: item.address,
            ),
            const SizedBox(height: 14),
            if (isActive)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB91C1C),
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
                      onPressed: onMessage,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BookingColors.navy,
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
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
                      onPressed: onReschedule,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BookingColors.navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Reschedule'),
                    ),
                  ),
                ],
              )
            else if (item.status == BookingStatus.completed)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReview,
                      icon: const Icon(Icons.star_outline, size: 18),
                      label: Text(
                        item.rating != null
                            ? 'Rated ${item.rating!.toInt()} ★'
                            : 'Leave Review',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BookingColors.navy,
                        side: const BorderSide(color: BookingColors.navy),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onReschedule,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BookingColors.navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Book Again'),
                    ),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onReschedule,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BookingColors.navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Book Again'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
