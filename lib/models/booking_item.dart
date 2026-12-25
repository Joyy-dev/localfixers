import 'package:flutter/material.dart';

enum BookingStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
  declined,
}

extension BookingStatusX on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.inProgress:
        return 'In Progress';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.declined:
        return 'Declined';
    }
  }

  Color get color {
    switch (this) {
      case BookingStatus.pending:
        return const Color(0xFFB45309);
      case BookingStatus.confirmed:
        return const Color(0xFF005234);
      case BookingStatus.inProgress:
        return const Color(0xFF1D4ED8);
      case BookingStatus.completed:
        return const Color(0xFF00174A);
      case BookingStatus.cancelled:
      case BookingStatus.declined:
        return const Color(0xFFB91C1C);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case BookingStatus.pending:
        return const Color(0xFFFEF3C7);
      case BookingStatus.confirmed:
        return const Color(0xFFD1FAE5);
      case BookingStatus.inProgress:
        return const Color(0xFFDBEAFE);
      case BookingStatus.completed:
        return const Color(0xFFE0E7FF);
      case BookingStatus.cancelled:
      case BookingStatus.declined:
        return const Color(0xFFFEE2E2);
    }
  }
}

class BookingItem {
  final String id;
  final String serviceTitle;
  final String category;
  final String counterpartyName;
  final String counterpartySubtitle;
  final String dateLabel;
  final String timeSlot;
  final String address;
  final String duration;
  final double price;
  final String? notes;
  final double? rating;
  final BookingStatus status;

  const BookingItem({
    required this.id,
    required this.serviceTitle,
    required this.category,
    required this.counterpartyName,
    required this.counterpartySubtitle,
    required this.dateLabel,
    required this.timeSlot,
    required this.address,
    required this.duration,
    required this.price,
    required this.status,
    this.notes,
    this.rating,
  });

  BookingItem copyWith({
    BookingStatus? status,
    double? rating,
  }) {
    return BookingItem(
      id: id,
      serviceTitle: serviceTitle,
      category: category,
      counterpartyName: counterpartyName,
      counterpartySubtitle: counterpartySubtitle,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      address: address,
      duration: duration,
      price: price,
      notes: notes,
      rating: rating ?? this.rating,
      status: status ?? this.status,
    );
  }
}
