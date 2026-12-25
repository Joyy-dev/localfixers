import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/core/utils/currency_formatter.dart';
import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/presentation/widgets/booking_status_badge.dart';

class BookingInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? iconColor;

  const BookingInfoRow({
    super.key,
    required this.icon,
    required this.text,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: iconColor ?? AppColors.green),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF334155),
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class BookingEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const BookingEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.scaffoldBackground,
            child: Icon(icon, size: 28, color: AppColors.navy),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  final Booking booking;
  final String headerLabel;
  final String priceLabel;
  final VoidCallback onTap;
  final Widget? extraContent;
  final Widget actions;

  const BookingCard({
    super.key,
    required this.booking,
    required this.headerLabel,
    required this.priceLabel,
    required this.onTap,
    required this.actions,
    this.extraContent,
  });

  factory BookingCard.standard({
    Key? key,
    required Booking booking,
    required VoidCallback onTap,
    required Widget actions,
    bool showJobId = false,
    bool prefixPlusOnPrice = false,
    Widget? extraContent,
  }) {
    final header = showJobId
        ? '${booking.category.toUpperCase()} • #${booking.id}'
        : booking.category.toUpperCase();
    final price = prefixPlusOnPrice
        ? '+${CurrencyFormatter.formatWhole(booking.price)}'
        : CurrencyFormatter.formatWhole(booking.price);
    return BookingCard(
      key: key,
      booking: booking,
      headerLabel: header,
      priceLabel: price,
      onTap: onTap,
      extraContent: extraContent,
      actions: actions,
    );
  }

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
              color: AppColors.navy.withValues(alpha: 0.05),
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
                  headerLabel,
                  style: const TextStyle(
                    color: AppColors.green,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                BookingStatusBadge(status: booking.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    booking.serviceTitle,
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  priceLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: priceLabel.startsWith('+')
                        ? AppColors.green
                        : AppColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.scaffoldBackground,
                  child: Text(
                    booking.counterpartyName[0],
                    style: const TextStyle(
                      color: AppColors.navy,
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
                        booking.counterpartyName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        booking.counterpartySubtitle,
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
              text:
                  '${booking.dateLabel} • ${booking.timeSlot} (${booking.duration})',
            ),
            const SizedBox(height: 6),
            BookingInfoRow(
              icon: Icons.location_on_outlined,
              text: booking.address,
            ),
            if (extraContent != null) ...[
              const SizedBox(height: 10),
              extraContent!,
            ],
            const SizedBox(height: 14),
            actions,
          ],
        ),
      ),
    );
  }
}
