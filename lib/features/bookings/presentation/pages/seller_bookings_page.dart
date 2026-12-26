import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/currency_formatter.dart';
import 'package:localfixers/features/auth/presentation/controllers/auth_controller.dart';
import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';
import 'package:localfixers/features/bookings/presentation/controllers/booking_controller.dart';
import 'package:localfixers/features/bookings/presentation/widgets/booking_card.dart';
import 'package:localfixers/features/bookings/presentation/widgets/booking_filters.dart';
import 'package:localfixers/features/bookings/presentation/widgets/booking_status_badge.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/presentation/controllers/chat_controller.dart';
import 'package:localfixers/features/chat/presentation/pages/chat_detail_page.dart';
import 'package:provider/provider.dart';

class SellerBookingsPage extends StatefulWidget {
  const SellerBookingsPage({super.key});

  @override
  State<SellerBookingsPage> createState() => _SellerBookingsPageState();
}

class _SellerBookingsPageState extends State<SellerBookingsPage> {
  int _selectedFilter = 0;

  List<Booking> _jobsForTab(List<Booking> jobs, int index) {
    switch (index) {
      case 0:
        return jobs.where((j) => j.status == BookingStatus.pending).toList();
      case 1:
        return jobs.where((j) => j.status == BookingStatus.confirmed).toList();
      case 2:
        return jobs.where((j) => j.status == BookingStatus.inProgress).toList();
      case 3:
      default:
        return jobs.where((j) => j.status == BookingStatus.completed).toList();
    }
  }

  void _updateStatus(Booking job, BookingStatus nextStatus, String toast) {
    context.read<BookingController>().updateSellerJobStatus(job.id, nextStatus);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(toast)));
  }

  void _openClientChat(Booking job) {
    final authUser = context.read<AuthController>().currentUser;
    final sellerName = (authUser != null && authUser.firstName.isNotEmpty)
        ? authUser.firstName
        : 'Julian Vance';
    final conversation = context.read<ChatController>().startOrGetConversation(
          buyerName: job.counterpartyName,
          sellerName: sellerName,
          serviceTitle: job.serviceTitle,
          category: job.category,
          bookingId: job.id,
          bookingStatusLabel: job.status.label,
          servicePrice: job.price,
        );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatDetailPage(
          conversationId: conversation.id,
          viewerRole: ChatRole.seller,
        ),
      ),
    );
  }

  void _showJobDetails(Booking job) {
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
                  BookingStatusBadge(status: job.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                job.serviceTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Client: ${job.counterpartyName}',
                style: const TextStyle(
                  color: AppColors.green,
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
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format(job.price),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green,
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
                    _openClientChat(job);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.navy),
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
    final bookingController = context.watch<BookingController>();
    final jobs = bookingController.sellerJobs;
    final requests = _jobsForTab(jobs, 0);
    final upcoming = _jobsForTab(jobs, 1);
    final inProgress = _jobsForTab(jobs, 2);
    final completed = _jobsForTab(jobs, 3);
    final visibleJobs = _jobsForTab(jobs, _selectedFilter);

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: AppColors.green,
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
                color: AppColors.navy,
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
              projectedPayout: bookingController.projectedSellerPayout,
              requestsCount: requests.length,
              upcomingCount: upcoming.length + inProgress.length,
              completedCount: completed.length,
            ),
            const SizedBox(height: 20),
            BookingFilters(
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
                  child: BookingCard.standard(
                    booking: job,
                    showJobId: true,
                    prefixPlusOnPrice: true,
                    onTap: () => _showJobDetails(job),
                    extraContent: job.notes != null
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.scaffoldBackground,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Client Note: ${job.notes!}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.navy,
                              ),
                            ),
                          )
                        : null,
                    actions: _buildSellerActions(job),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSellerActions(Booking job) {
    switch (job.status) {
      case BookingStatus.pending:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _updateStatus(
                  job,
                  BookingStatus.declined,
                  'Declined request #${job.id}.',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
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
                onPressed: () => _updateStatus(
                  job,
                  BookingStatus.confirmed,
                  'Accepted ${job.serviceTitle} for ${job.dateLabel}.',
                ),
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Accept Job'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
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
                onPressed: () => _openClientChat(job),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  side: const BorderSide(color: AppColors.slateBorder),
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
                onPressed: () => _updateStatus(
                  job,
                  BookingStatus.inProgress,
                  'Started job #${job.id}.',
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Start Job'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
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
                onPressed: () => _openClientChat(job),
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
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => _updateStatus(
                  job,
                  BookingStatus.completed,
                  'Completed job #${job.id}! Payout added.',
                ),
                icon: const Icon(Icons.task_alt, size: 18),
                label: const Text('Mark Completed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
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
            onPressed: () => _showJobDetails(job),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navy,
              side: const BorderSide(color: AppColors.slateBorder),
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
                  color: AppColors.green,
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
            CurrencyFormatter.format(projectedPayout),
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
