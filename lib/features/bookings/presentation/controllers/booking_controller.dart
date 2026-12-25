import 'package:flutter/material.dart';
import 'package:localfixers/features/bookings/data/repositories/booking_repository_impl.dart';
import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';
import 'package:localfixers/features/bookings/domain/repositories/booking_repository.dart';
import 'package:localfixers/features/bookings/domain/usecases/cancel_booking.dart';
import 'package:localfixers/features/bookings/domain/usecases/create_booking.dart';
import 'package:localfixers/features/bookings/domain/usecases/get_buyer_bookings.dart';
import 'package:localfixers/features/bookings/domain/usecases/get_seller_bookings.dart';
import 'package:localfixers/features/bookings/domain/usecases/update_booking_status.dart';

class BookingController with ChangeNotifier {
  final BookingRepository _repository;
  final CreateBookingUseCase _createBooking;
  final GetBuyerBookingsUseCase _getBuyerBookings;
  final GetSellerBookingsUseCase _getSellerBookings;
  final UpdateBookingStatusUseCase _updateBookingStatus;
  final CancelBookingUseCase _cancelBooking;

  BookingController({BookingRepository? repository})
      : _repository = repository ?? BookingRepositoryImpl(),
        _createBooking =
            CreateBookingUseCase(repository ?? BookingRepositoryImpl()),
        _getBuyerBookings =
            GetBuyerBookingsUseCase(repository ?? BookingRepositoryImpl()),
        _getSellerBookings =
            GetSellerBookingsUseCase(repository ?? BookingRepositoryImpl()),
        _updateBookingStatus =
            UpdateBookingStatusUseCase(repository ?? BookingRepositoryImpl()),
        _cancelBooking =
            CancelBookingUseCase(repository ?? BookingRepositoryImpl());

  List<Booking> get buyerBookings => _getBuyerBookings();

  List<Booking> get sellerJobs => _getSellerBookings();

  double get projectedSellerPayout {
    return sellerJobs
        .where((j) =>
            j.status == BookingStatus.confirmed ||
            j.status == BookingStatus.inProgress ||
            j.status == BookingStatus.completed)
        .fold(0.0, (sum, j) => sum + j.price);
  }

  Booking createBooking(Booking booking) {
    final created = _createBooking(booking);
    notifyListeners();
    return created;
  }

  void cancelBuyerBooking(String bookingId) {
    _cancelBooking(bookingId);
    notifyListeners();
  }

  void rateBuyerBooking(String bookingId, double rating) {
    _repository.rateBuyerBooking(bookingId: bookingId, rating: rating);
    notifyListeners();
  }

  void updateSellerJobStatus(String jobId, BookingStatus status) {
    _updateBookingStatus(
      bookingId: jobId,
      status: status,
      isSeller: true,
    );
    notifyListeners();
  }
}
