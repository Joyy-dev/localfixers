import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/currency_formatter.dart';
import 'package:localfixers/features/auth/presentation/controllers/auth_controller.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';
import 'package:localfixers/features/bookings/presentation/controllers/booking_controller.dart';
import 'package:localfixers/features/chat/domain/entities/conversation.dart';
import 'package:localfixers/features/chat/presentation/controllers/chat_controller.dart';
import 'package:localfixers/features/marketplace/presentation/controllers/service_controller.dart';
import 'package:localfixers/features/marketplace/presentation/pages/seller_services_page.dart';
import 'package:localfixers/features/marketplace/presentation/widgets/add_service_sheet.dart';
import 'package:provider/provider.dart';

class SellerDashboardPage extends StatelessWidget {
  final VoidCallback? onOpenServices;
  final VoidCallback? onOpenBookings;
  final VoidCallback? onOpenChat;

  const SellerDashboardPage({
    super.key,
    this.onOpenServices,
    this.onOpenBookings,
    this.onOpenChat,
  });

  void _openAddService(BuildContext context, String sellerName) {
    showAddServiceSheet(
      context: context,
      sellerName: sellerName,
      onPublished: (created) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Published "${created.title}" to your service menu and buyer marketplace.',
            ),
            backgroundColor: AppColors.green,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authUser = context.watch<AuthController>().currentUser;
    final sellerName =
        (authUser != null && authUser.firstName.isNotEmpty)
            ? authUser.firstName
            : 'Julian Vance';

    final serviceController = context.watch<ServiceController>();
    final myServices = serviceController.servicesForSeller(sellerName);
    final previewServices = myServices.take(3).toList();

    final bookingController = context.watch<BookingController>();
    final jobs = bookingController.sellerJobs;
    final requestsCount =
        jobs.where((j) => j.status == BookingStatus.pending).length;
    final activeCount = jobs
        .where((j) =>
            j.status == BookingStatus.confirmed ||
            j.status == BookingStatus.inProgress)
        .length;
    final completedCount =
        jobs.where((j) => j.status == BookingStatus.completed).length;

    final unreadMessages =
        context.watch<ChatController>().totalUnreadFor(ChatRole.seller);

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
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () => _openAddService(context, sellerName),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.green.withValues(alpha: 0.12),
                foregroundColor: AppColors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Add Service',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            _DashboardHeroCard(
              sellerName: sellerName,
              projectedPayout: bookingController.projectedSellerPayout,
              requestsCount: requestsCount,
              activeCount: activeCount,
              completedCount: completedCount,
              serviceCount: myServices.length,
            ),
            const SizedBox(height: 16),
            _QuickActionsRow(
              requestsCount: requestsCount,
              unreadMessages: unreadMessages,
              onAddService: () => _openAddService(context, sellerName),
              onOpenBookings: onOpenBookings,
              onOpenChat: onOpenChat,
            ),
            if (requestsCount > 0) ...[
              const SizedBox(height: 16),
              _PendingRequestsBanner(
                requestsCount: requestsCount,
                onReview: onOpenBookings,
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SERVICE MENU',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 12,
                        letterSpacing: 1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your Listed Services (${myServices.length})',
                      style: const TextStyle(
                        fontSize: 21,
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (onOpenServices != null)
                  TextButton(
                    onPressed: onOpenServices,
                    child: const Text(
                      'Manage All',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (previewServices.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    const Text(
                      'No services listed yet',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Create your first service to appear on the buyer marketplace.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13.5, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _openAddService(context, sellerName),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add New Service'),
                    ),
                  ],
                ),
              )
            else
              ...previewServices.map(
                (service) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SellerServiceMenuCard(
                    service: service,
                    onRemove: () {
                      context
                          .read<ServiceController>()
                          .removeService(service.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Removed "${service.title}" from your menu.',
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

class _DashboardHeroCard extends StatelessWidget {
  final String sellerName;
  final double projectedPayout;
  final int requestsCount;
  final int activeCount;
  final int completedCount;
  final int serviceCount;

  const _DashboardHeroCard({
    required this.sellerName,
    required this.projectedPayout,
    required this.requestsCount,
    required this.activeCount,
    required this.completedCount,
    required this.serviceCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, AppColors.deepNavy],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'PRO DASHBOARD',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '$completedCount completed',
                style: const TextStyle(
                  color: AppColors.brightMint,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Welcome back, $sellerName',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Track your earnings, incoming requests, and active service menu.',
            style: TextStyle(color: Color(0xFFDBE1FF), fontSize: 13.5),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PROJECTED PAYOUT',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormatter.format(projectedPayout),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.trending_up_rounded,
                  color: AppColors.brightMint,
                  size: 32,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _HeroStatTile(label: 'Services', value: '$serviceCount'),
              const SizedBox(width: 10),
              _HeroStatTile(label: 'Requests', value: '$requestsCount'),
              const SizedBox(width: 10),
              _HeroStatTile(label: 'Active Jobs', value: '$activeCount'),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStatTile extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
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
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  final int requestsCount;
  final int unreadMessages;
  final VoidCallback onAddService;
  final VoidCallback? onOpenBookings;
  final VoidCallback? onOpenChat;

  const _QuickActionsRow({
    required this.requestsCount,
    required this.unreadMessages,
    required this.onAddService,
    this.onOpenBookings,
    this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.add_business_outlined,
            label: 'Add Service',
            accent: AppColors.green,
            onTap: onAddService,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.calendar_today_outlined,
            label: 'Job Queue',
            badgeCount: requestsCount,
            accent: AppColors.navy,
            onTap: onOpenBookings,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.chat_bubble_outline,
            label: 'Client Chat',
            badgeCount: unreadMessages,
            accent: AppColors.blueAccent,
            onTap: onOpenChat,
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badgeCount;
  final Color accent;
  final VoidCallback? onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
    required this.accent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              Badge(
                isLabelVisible: badgeCount > 0,
                label: Text('$badgeCount'),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: accent.withValues(alpha: 0.12),
                  child: Icon(icon, color: accent, size: 20),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PendingRequestsBanner extends StatelessWidget {
  final int requestsCount;
  final VoidCallback? onReview;

  const _PendingRequestsBanner({
    required this.requestsCount,
    this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final label = requestsCount == 1
        ? '1 new client request awaiting your response'
        : '$requestsCount new client requests awaiting your response';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.notifications_active_outlined,
            color: AppColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (onReview != null)
            TextButton(
              onPressed: onReview,
              child: const Text(
                'Review',
                style: TextStyle(
                  color: AppColors.warning,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
