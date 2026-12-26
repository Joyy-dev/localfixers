import 'package:localfixers/features/auth/domain/entities/app_user.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';

class SessionRestoreResult {
  final UserRole? role;
  final AppUser? user;
  final bool expiredByInactivity;

  const SessionRestoreResult({
    this.role,
    this.user,
    this.expiredByInactivity = false,
  });
}

abstract class AuthRepository {
  Future<AppUser?> signIn({
    required String email,
    required String password,
    required bool keepSignedIn,
  });

  Future<AppUser?> signUp({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String password,
    required UserRole role,
  });

  Future<void> signOut();

  Future<SessionRestoreResult> restoreActiveSession();

  Future<bool> validateAndRefreshSession();

  Future<bool> didExpireDueToInactivity();

  bool get hasCurrentUser;
}
