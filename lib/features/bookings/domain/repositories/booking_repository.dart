import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';

abstract class BookingRepository {
  List<Booking> getBuyerBookings();

  List<Booking> getSellerBookings();

  Booking createBooking(Booking booking);

  Booking? updateBookingStatus({
    required String bookingId,
    required BookingStatus status,
    required bool isSeller,
  });

  Booking? rateBuyerBooking({
    required String bookingId,
    required double rating,
  });
}
