import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/repositories/booking_repository.dart';

class GetBuyerBookingsUseCase {
  final BookingRepository _repository;

  const GetBuyerBookingsUseCase(this._repository);

  List<Booking> call() => _repository.getBuyerBookings();
}
