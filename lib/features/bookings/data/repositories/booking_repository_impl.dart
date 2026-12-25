import 'package:localfixers/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';
import 'package:localfixers/features/bookings/domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDatasource _remoteDatasource;

  BookingRepositoryImpl({BookingRemoteDatasource? remoteDatasource})
      : _remoteDatasource = remoteDatasource ?? BookingRemoteDatasource();

  @override
  List<Booking> getBuyerBookings() => _remoteDatasource.getBuyerBookings();

  @override
  List<Booking> getSellerBookings() => _remoteDatasource.getSellerBookings();

  @override
  Booking createBooking(Booking booking) =>
      _remoteDatasource.createBooking(booking);

  @override
  Booking? updateBookingStatus({
    required String bookingId,
    required BookingStatus status,
    required bool isSeller,
  }) {
    return _remoteDatasource.updateBookingStatus(
      bookingId: bookingId,
      status: status,
      isSeller: isSeller,
    );
  }

  @override
  Booking? rateBuyerBooking({
    required String bookingId,
    required double rating,
  }) {
    return _remoteDatasource.rateBuyerBooking(
      bookingId: bookingId,
      rating: rating,
    );
  }
}
