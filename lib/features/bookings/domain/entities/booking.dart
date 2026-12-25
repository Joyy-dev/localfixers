import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';

class Booking {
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

  const Booking({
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

  Booking copyWith({
    BookingStatus? status,
    double? rating,
  }) {
    return Booking(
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
