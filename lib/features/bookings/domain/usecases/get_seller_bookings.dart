import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/repositories/booking_repository.dart';

class GetSellerBookingsUseCase {
  final BookingRepository _repository;

  const GetSellerBookingsUseCase(this._repository);

  List<Booking> call() => _repository.getSellerBookings();
}
