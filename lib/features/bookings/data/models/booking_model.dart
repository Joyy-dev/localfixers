import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';

class BookingModel extends Booking {
  const BookingModel({
    required super.id,
    required super.serviceTitle,
    required super.category,
    required super.counterpartyName,
    required super.counterpartySubtitle,
    required super.dateLabel,
    required super.timeSlot,
    required super.address,
    required super.duration,
    required super.price,
    required super.status,
    super.notes,
    super.rating,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    return BookingModel(
      id: map['id'] as String? ?? id,
      serviceTitle: map['serviceTitle'] as String? ?? '',
      category: map['category'] as String? ?? '',
      counterpartyName: map['counterpartyName'] as String? ?? '',
      counterpartySubtitle: map['counterpartySubtitle'] as String? ?? '',
      dateLabel: map['dateLabel'] as String? ?? '',
      timeSlot: map['timeSlot'] as String? ?? '',
      address: map['address'] as String? ?? '',
      duration: map['duration'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      status: BookingStatusX.fromString(map['status'] as String?),
      notes: map['notes'] as String?,
      rating: (map['rating'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'serviceTitle': serviceTitle,
      'category': category,
      'counterpartyName': counterpartyName,
      'counterpartySubtitle': counterpartySubtitle,
      'dateLabel': dateLabel,
      'timeSlot': timeSlot,
      'address': address,
      'duration': duration,
      'price': price,
      'status': status.name,
      'notes': notes,
      'rating': rating,
    };
  }
}
