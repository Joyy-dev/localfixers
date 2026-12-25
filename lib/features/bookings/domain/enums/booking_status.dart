enum BookingStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
  declined,
}

extension BookingStatusX on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.inProgress:
        return 'In Progress';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.declined:
        return 'Declined';
    }
  }

  static BookingStatus fromString(String? raw) {
    return BookingStatus.values.firstWhere(
      (s) => s.name == raw || s.label.toLowerCase() == raw?.toLowerCase(),
      orElse: () => BookingStatus.pending,
    );
  }
}
