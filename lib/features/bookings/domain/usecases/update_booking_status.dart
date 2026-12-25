import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';
import 'package:localfixers/features/bookings/domain/repositories/booking_repository.dart';

class UpdateBookingStatusUseCase {
  final BookingRepository _repository;

  const UpdateBookingStatusUseCase(this._repository);

  Booking? call({
    required String bookingId,
    required BookingStatus status,
    required bool isSeller,
  }) {
    return _repository.updateBookingStatus(
      bookingId: bookingId,
      status: status,
      isSeller: isSeller,
    );
  }
}
