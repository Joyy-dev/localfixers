import 'package:localfixers/features/bookings/domain/entities/booking.dart';
import 'package:localfixers/features/bookings/domain/enums/booking_status.dart';

class BookingRemoteDatasource {
  final List<Booking> _buyerBookings = [
    const Booking(
      id: 'LF-2048',
      serviceTitle: 'Elite Home Sanctuary Package',
      category: 'Cleaning',
      counterpartyName: 'Julian Vance',
      counterpartySubtitle: 'Master Housekeeping Lead • 4.9 ★',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '10:00 AM - 12:30 PM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '2.5 Hours',
      price: 199.00,
      status: BookingStatus.confirmed,
      notes: 'Concierge keycard at front desk. Eco-friendly products requested.',
    ),
    const Booking(
      id: 'LF-2051',
      serviceTitle: 'Smart Home Integration',
      category: 'Electrician',
      counterpartyName: 'Lady D',
      counterpartySubtitle: 'Certified Automation Expert • 5.0 ★',
      dateLabel: 'Sun, Dec 28',
      timeSlot: '02:00 PM - 03:30 PM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '1.5 Hours',
      price: 98.00,
      status: BookingStatus.pending,
      notes: 'Bedroom dimmer switch & foyer smart lock calibration.',
    ),
    const Booking(
      id: 'LF-1984',
      serviceTitle: 'Artisan Garden Design',
      category: 'Gardening',
      counterpartyName: 'Tim Robbins',
      counterpartySubtitle: 'Estate Landscape Architect • 4.8 ★',
      dateLabel: 'Mon, Dec 15',
      timeSlot: '09:00 AM - 11:00 AM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '2.0 Hours',
      price: 85.00,
      status: BookingStatus.completed,
      rating: 5.0,
    ),
    const Booking(
      id: 'LF-1932',
      serviceTitle: 'Master Plumbing Solutions',
      category: 'Plumbing',
      counterpartyName: 'Jack Mayor',
      counterpartySubtitle: 'Senior Fixture Specialist • 4.7 ★',
      dateLabel: 'Wed, Dec 10',
      timeSlot: '04:00 PM - 05:30 PM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '1.5 Hours',
      price: 430.00,
      status: BookingStatus.cancelled,
    ),
  ];

  final List<Booking> _sellerJobs = [
    const Booking(
      id: 'JOB-3104',
      serviceTitle: 'Elite Home Sanctuary Package',
      category: 'Cleaning',
      counterpartyName: 'Elena Sterling',
      counterpartySubtitle: 'Concierge Member • 12 past bookings',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '10:00 AM - 12:30 PM',
      address: '42nd Penthouse, Skyline Blvd, Metropolis',
      duration: '2.5 Hours',
      price: 199.00,
      status: BookingStatus.pending,
      notes: 'Gate code #4412. Please bring eco-friendly marble polish.',
    ),
    const Booking(
      id: 'JOB-3109',
      serviceTitle: 'Smart Home Integration',
      category: 'Electrician',
      counterpartyName: 'Marcus Chen',
      counterpartySubtitle: 'Verified Client • 4 past bookings',
      dateLabel: 'Sat, Dec 27',
      timeSlot: '01:00 PM - 02:30 PM',
      address: '18 Harbor View Lofts, Suite 9B',
      duration: '1.5 Hours',
      price: 145.00,
      status: BookingStatus.pending,
      notes: 'Replace 2 hallway dimmers and pair with Apple HomeKit.',
    ),
    const Booking(
      id: 'JOB-3092',
      serviceTitle: 'Master Plumbing Solutions',
      category: 'Plumbing',
      counterpartyName: 'Sophia Laurent',
      counterpartySubtitle: 'Repeat Client • 7 past bookings',
      dateLabel: 'Fri, Dec 26',
      timeSlot: '03:30 PM - 05:00 PM',
      address: '710 Parkside Avenue, Apt 14A',
      duration: '1.5 Hours',
      price: 260.00,
      status: BookingStatus.confirmed,
      notes: 'Kitchen brass faucet upgrade; parts already on-site.',
    ),
    const Booking(
      id: 'JOB-3081',
      serviceTitle: 'Artisan Garden Design',
      category: 'Gardening',
      counterpartyName: 'Arthur Pendelton',
      counterpartySubtitle: 'Estate Owner • 3 past bookings',
      dateLabel: 'Thu, Dec 25',
      timeSlot: '09:00 AM - 11:00 AM',
      address: '55 Oakridge Manor',
      duration: '2.0 Hours',
      price: 170.00,
      status: BookingStatus.inProgress,
    ),
    const Booking(
      id: 'JOB-3055',
      serviceTitle: 'Elite Home Sanctuary Package',
      category: 'Cleaning',
      counterpartyName: 'Claire Vance',
      counterpartySubtitle: 'Concierge Member • 9 past bookings',
      dateLabel: 'Tue, Dec 23',
      timeSlot: '11:00 AM - 01:30 PM',
      address: '120 Mercer Terrace, Floor 6',
      duration: '2.5 Hours',
      price: 199.00,
      status: BookingStatus.completed,
      rating: 5.0,
    ),
  ];

  List<Booking> getBuyerBookings() => List.unmodifiable(_buyerBookings);

  List<Booking> getSellerBookings() => List.unmodifiable(_sellerJobs);

  Booking createBooking(Booking booking) {
    _buyerBookings.insert(0, booking);
    return booking;
  }

  Booking? updateBookingStatus({
    required String bookingId,
    required BookingStatus status,
    required bool isSeller,
  }) {
    final target = isSeller ? _sellerJobs : _buyerBookings;
    final idx = target.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return null;
    target[idx] = target[idx].copyWith(status: status);
    return target[idx];
  }

  Booking? rateBuyerBooking({
    required String bookingId,
    required double rating,
  }) {
    final idx = _buyerBookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return null;
    _buyerBookings[idx] = _buyerBookings[idx].copyWith(rating: rating);
    return _buyerBookings[idx];
  }
}
