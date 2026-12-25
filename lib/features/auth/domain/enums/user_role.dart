enum UserRole {
  buyer,
  seller,
}

extension UserRoleX on UserRole {
  String get value {
    switch (this) {
      case UserRole.buyer:
        return 'Purchase A Service';
      case UserRole.seller:
        return 'Sell a Service';
    }
  }

  static UserRole? fromString(String? raw) {
    if (raw == null) return null;
    if (raw == UserRole.buyer.value) return UserRole.buyer;
    if (raw == UserRole.seller.value) return UserRole.seller;
    return null;
  }
}
