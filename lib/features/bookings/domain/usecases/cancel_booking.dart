import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';
import 'package:localfixers/features/bookings/domain/repositories/booking_repository.dart';

class CancelBookingUseCase {
  final BookingRepository _repository;

  const CancelBookingUseCase(this._repository);

  Booking? call(String bookingId) {
    return _repository.updateBookingStatus(
      bookingId: bookingId,
      status: BookingStatus.cancelled,
      isSeller: false,
    );
  }
}
