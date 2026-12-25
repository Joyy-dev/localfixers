import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';

extension BookingStatusStyle on BookingStatus {
  Color get color {
    switch (this) {
      case BookingStatus.pending:
        return AppColors.warning;
      case BookingStatus.confirmed:
        return AppColors.green;
      case BookingStatus.inProgress:
        return AppColors.info;
      case BookingStatus.completed:
        return AppColors.navy;
      case BookingStatus.cancelled:
      case BookingStatus.declined:
        return AppColors.error;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case BookingStatus.pending:
        return AppColors.warningLight;
      case BookingStatus.confirmed:
        return AppColors.successLight;
      case BookingStatus.inProgress:
        return AppColors.infoLight;
      case BookingStatus.completed:
        return AppColors.completedLight;
      case BookingStatus.cancelled:
      case BookingStatus.declined:
        return AppColors.errorLight;
    }
  }
}

class BookingStatusBadge extends StatelessWidget {
  final BookingStatus status;

  const BookingStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: TextStyle(
          color: status.color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
