import 'package:flutter/material.dart';
import 'package:localfixers/models/booking_item.dart';
import 'package:localfixers/models/chat_models.dart';
import 'package:localfixers/provider/chat_provider.dart';
import 'package:localfixers/screens/chat/chat_detail_screen.dart';
import 'package:localfixers/widget/booking_card_widgets.dart';
import 'package:provider/provider.dart';

class SellerBookingsScreen extends StatefulWidget {
  const SellerBookingsScreen({super.key});

  @override
  State<SellerBookingsScreen> createState() => _SellerBookingsScreenState();
}

class _SellerBookingsScreenState extends State<SellerBookingsScreen> {
  int _selectedFilter = 0;

  final List<BookingItem> _jobs = [
    const BookingItem(
      id: 'JOB-3104',
      serviceTitle: 'Elite Home Sanctuary Package',
      category: 'Cleaning',
      counterpartyName: 'Elena Sterling',
      counterpartySubtitle: 'Concierge Member • 12 past bookings',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '10:00 AM - 12:30 PM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '2.5 Hours',
      price: 199.00,
      status: BookingStatus.pending,
      notes: 'Gate code #4412. Please bring eco-friendly marble polish.',
    ),
    const BookingItem(
      id: 'JOB-3109',
      serviceTitle: 'Smart Home Integration',
      category: 'Electrician',
      counterpartyName: 'Marcus Chen',
      counterpartySubtitle: 'Verified Client • 4 past bookings',
      dateLabel: 'Sat, Dec 27',
      timeSlot: '01:00 PM - 02:30 PM',
      address: '18 Harbor View Lofts, Suite 9B',
      duration: '1.5 Hours',
      price: 145.00,
      status: BookingStatus.pending,
      notes: 'Replace 2 hallway dimmers and pair with Apple HomeKit.',
    ),
    const BookingItem(
      id: 'JOB-3092',
      serviceTitle: 'Master Plumbing Solutions',
      category: 'Plumbing',
      counterpartyName: 'Sophia Laurent',
      counterpartySubtitle: 'Repeat Client • 7 past bookings',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '03:30 PM - 05:00 PM',
      address: '710 Parkside Avenue, Apt 14A',
      duration: '1.5 Hours',
      price: 260.00,
      status: BookingStatus.confirmed,
      notes: 'Kitchen brass faucet upgrade; parts already on-site.',
    ),
    const BookingItem(
      id: 'JOB-3081',
      serviceTitle: 'Artisan Garden Design',
      category: 'Gardening',
      counterpartyName: 'Arthur Pendelton',
      counterpartySubtitle: 'Estate Owner • 3 past bookings',
      dateLabel: 'Thu, Dec 25',
      timeSlot: '09:00 AM - 11:00 AM',
      address: '55 Oakridge Manor',
      duration: '2.0 Hours',
      price: 170.00,
      status: BookingStatus.inProgress,
    ),
    const BookingItem(
      id: 'JOB-3055',
      serviceTitle: 'Elite Home Sanctuary Package',
      category: 'Cleaning',
      counterpartyName: 'Claire Vance',
      counterpartySubtitle: 'Concierge Member • 9 past bookings',
      dateLabel: 'Tue, Dec 23',
      timeSlot: '11:00 AM - 01:30 PM',
      address: '120 Mercer Terrace, Floor 6',
      duration: '2.5 Hours',
      price: 199.00,
      status: BookingStatus.completed,
      rating: 5.0,
    ),
  ];

  List<BookingItem> _jobsForTab(int index) {
    switch (index) {
      case 0:
        return _jobs.where((j) => j.status == BookingStatus.pending).toList();
      case 1:
        return _jobs.where((j) => j.status == BookingStatus.confirmed).toList();
      case 2:
        return _jobs
            .where((j) => j.status == BookingStatus.inProgress)
            .toList();
      case 3:
      default:
        return _jobs.where((j) => j.status == BookingStatus.completed).toList();
    }
  }

  void _updateStatus(BookingItem job, BookingStatus nextStatus, String toast) {
    setState(() {
      final idx = _jobs.indexWhere((j) => j.id == job.id);
      if (idx != -1) {
        _jobs[idx] = _jobs[idx].copyWith(status: nextStatus);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(toast)),
    );
  }

  double get _projectedPayout {
    return _jobs
        .where((j) =>
            j.status == BookingStatus.confirmed ||
            j.status == BookingStatus.inProgress ||
            j.status == BookingStatus.completed)
        .fold(0.0, (sum, j) => sum + j.price);
  }

  void _showJobDetails(BookingItem job) {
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
                    'Job #${job.id}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  BookingStatusPill(status: job.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                job.serviceTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: BookingColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Client: ${job.counterpartyName}',
                style: const TextStyle(
                  color: BookingColors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              BookingInfoRow(
                icon: Icons.calendar_today_outlined,
                text: '${job.dateLabel} • ${job.timeSlot} (${job.duration})',
              ),
              const SizedBox(height: 10),
              BookingInfoRow(
                icon: Icons.location_on_outlined,
                text: job.address,
              ),
              if (job.notes != null) ...[
                const SizedBox(height: 10),
                BookingInfoRow(
                  icon: Icons.sticky_note_2_outlined,
                  text: job.notes!,
                ),
              ],
              const Divider(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Estimated Payout',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: BookingColors.navy,
                    ),
                  ),
                  Text(
                    '\$${job.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: BookingColors.green,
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
                      buyerName: job.counterpartyName,
                      sellerName: 'Julian Vance',
                      serviceTitle: job.serviceTitle,
                      category: job.category,
                      bookingId: job.id,
                      bookingStatusLabel: job.status.label,
                      servicePrice: job.price,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatDetailScreen(
                          conversationId: conversation.id,
                          viewerRole: ChatRole.seller,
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
                  label: Text('Message ${job.counterpartyName}'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final requests = _jobsForTab(0);
    final upcoming = _jobsForTab(1);
    final inProgress = _jobsForTab(2);
    final completed = _jobsForTab(3);
    final visibleJobs = _jobsForTab(_selectedFilter);

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: BookingColors.green,
            foregroundColor: Colors.white,
            child: Icon(Icons.handyman),
          ),
        ),
        title: const Text('Local Fixers • Pro'),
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
              'Job Schedule',
              style: TextStyle(
                fontSize: 30,
                color: BookingColors.navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Review incoming requests, manage active appointments, and track payouts',
              style: TextStyle(fontSize: 15, color: Colors.grey[700]),
            ),
            const SizedBox(height: 18),
            _SellerOverviewCard(
              projectedPayout: _projectedPayout,
              requestsCount: requests.length,
              upcomingCount: upcoming.length + inProgress.length,
              completedCount: completed.length,
            ),
            const SizedBox(height: 20),
            BookingFilterBar(
              selectedIndex: _selectedFilter,
              onSelected: (index) => setState(() => _selectedFilter = index),
              tabs: [
                BookingFilterTab(label: 'Requests', count: requests.length),
                BookingFilterTab(label: 'Upcoming', count: upcoming.length),
                BookingFilterTab(
                  label: 'In Progress',
                  count: inProgress.length,
                ),
                BookingFilterTab(label: 'Completed', count: completed.length),
              ],
            ),
            const SizedBox(height: 16),
            if (visibleJobs.isEmpty)
              const BookingEmptyState(
                icon: Icons.work_outline,
                title: 'No jobs in this queue',
                subtitle:
                    'New client requests and scheduled appointments will appear here.',
              )
            else
              ...visibleJobs.map(
                (job) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _SellerJobCard(
                    job: job,
                    onTap: () => _showJobDetails(job),
                    onAccept: () => _updateStatus(
                      job,
                      BookingStatus.confirmed,
                      'Accepted ${job.serviceTitle} for ${job.dateLabel}.',
                    ),
                    onDecline: () => _updateStatus(
                      job,
                      BookingStatus.declined,
                      'Declined request #${job.id}.',
                    ),
                    onStart: () => _updateStatus(
                      job,
                      BookingStatus.inProgress,
                      'Started job #${job.id}.',
                    ),
                    onComplete: () => _updateStatus(
                      job,
                      BookingStatus.completed,
                      'Completed job #${job.id}! Payout added.',
                    ),
                    onMessage: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Messaging ${job.counterpartyName}...',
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

class _SellerOverviewCard extends StatelessWidget {
  final double projectedPayout;
  final int requestsCount;
  final int upcomingCount;
  final int completedCount;

  const _SellerOverviewCard({
    required this.projectedPayout,
    required this.requestsCount,
    required this.upcomingCount,
    required this.completedCount,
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
                'PROJECTED PAYOUT',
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
                  color: BookingColors.green,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'PRO VERIFIED',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '\$${projectedPayout.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _OverviewMetric(label: 'Requests', value: '$requestsCount'),
              const SizedBox(width: 12),
              _OverviewMetric(label: 'Active', value: '$upcomingCount'),
              const SizedBox(width: 12),
              _OverviewMetric(label: 'Done', value: '$completedCount'),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  final String label;
  final String value;

  const _OverviewMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _SellerJobCard extends StatelessWidget {
  final BookingItem job;
  final VoidCallback onTap;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onStart;
  final VoidCallback onComplete;
  final VoidCallback onMessage;

  const _SellerJobCard({
    required this.job,
    required this.onTap,
    required this.onAccept,
    required this.onDecline,
    required this.onStart,
    required this.onComplete,
    required this.onMessage,
  });

  @override
  Widget build(BuildContext context) {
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
                  '${job.category.toUpperCase()} • #${job.id}',
                  style: const TextStyle(
                    color: BookingColors.green,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.7,
                  ),
                ),
                BookingStatusPill(status: job.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    job.serviceTitle,
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.bold,
                      color: BookingColors.navy,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '+\$${job.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BookingColors.green,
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
                    job.counterpartyName[0],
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
                        job.counterpartyName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: BookingColors.navy,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        job.counterpartySubtitle,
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
              text: '${job.dateLabel} • ${job.timeSlot} (${job.duration})',
            ),
            const SizedBox(height: 6),
            BookingInfoRow(
              icon: Icons.location_on_outlined,
              text: job.address,
            ),
            if (job.notes != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: BookingColors.softBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Client Note: ${job.notes!}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: BookingColors.navy,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    switch (job.status) {
      case BookingStatus.pending:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onDecline,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFB91C1C),
                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Decline'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: onAccept,
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Accept Job'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BookingColors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        );
      case BookingStatus.confirmed:
        return Row(
          children: [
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
                child: const Text('Message Client'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onStart,
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Start Job'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BookingColors.navy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        );
      case BookingStatus.inProgress:
        return Row(
          children: [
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
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: onComplete,
                icon: const Icon(Icons.task_alt, size: 18),
                label: const Text('Mark Completed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BookingColors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        );
      case BookingStatus.completed:
      case BookingStatus.cancelled:
      case BookingStatus.declined:
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: BookingColors.navy,
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('View Job Summary'),
          ),
        );
    }
  }
}
