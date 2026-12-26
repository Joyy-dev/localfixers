import 'package:localfixers/core/errors/app_exception.dart';
import 'package:localfixers/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:localfixers/features/auth/data/datasources/session_local_datasource.dart';
import 'package:localfixers/features/auth/data/datasources/user_remote_datasource.dart';
import 'package:localfixers/features/auth/data/models/user_model.dart';
import 'package:localfixers/features/auth/domain/entities/app_user.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';
import 'package:localfixers/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _authRemote;
  final UserRemoteDatasource _userRemote;
  final SessionLocalDatasource _sessionLocal;

  AuthRepositoryImpl({
    AuthRemoteDatasource? authRemote,
    UserRemoteDatasource? userRemote,
    SessionLocalDatasource? sessionLocal,
  })  : _authRemote = authRemote ?? AuthRemoteDatasource(),
        _userRemote = userRemote ?? UserRemoteDatasource(),
        _sessionLocal = sessionLocal ?? SessionLocalDatasource();

  @override
  bool get hasCurrentUser => _authRemote.currentUser != null;

  @override
  Future<AppUser?> signIn({
    required String email,
    required String password,
    required bool keepSignedIn,
  }) async {
    final credential = await _authRemote.signIn(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) return null;

    final profile = await _userRemote.getUserProfile(user.uid);
    final role = profile?.role ??
        UserRoleX.fromString(await _userRemote.getUserRole(user.uid));
    if (role == null) {
      throw const AuthAppException('User role not found');
    }

    await _sessionLocal.saveSession(
      keepSignedIn: keepSignedIn,
      role: role.value,
    );

    return AppUser(
      uid: user.uid,
      fullName: (profile != null && profile.fullName.isNotEmpty)
          ? profile.fullName
          : (user.displayName ?? ''),
      email: (profile != null && profile.email.isNotEmpty)
          ? profile.email
          : (user.email ?? email),
      phoneNumber: (profile != null && profile.phoneNumber.isNotEmpty)
          ? profile.phoneNumber
          : (user.phoneNumber ?? ''),
      role: role,
    );
  }

  @override
  Future<AppUser?> signUp({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String password,
    required UserRole role,
  }) async {
    final credential = await _authRemote.signUp(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) return null;

    final model = UserModel(
      uid: user.uid,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      role: role,
    );

    try {
      await _userRemote.createUserProfile(model);
    } catch (e) {
      // Clean up the newly created Auth user if writing the Firestore profile fails.
      await user.delete();
      rethrow;
    }

    await _sessionLocal.saveSession(
      keepSignedIn: false,
      role: role.value,
    );

    return model;
  }

  @override
  Future<void> signOut() async {
    await _sessionLocal.clearSession();
    await _authRemote.signOut();
  }

  @override
  Future<SessionRestoreResult> restoreActiveSession() async {
    final user = _authRemote.currentUser;
    if (user == null) {
      return const SessionRestoreResult();
    }

    final isValid = await _sessionLocal.isSessionValid();
    if (!isValid) {
      final expired = await _sessionLocal.didExpireDueToInactivity();
      await signOut();
      return SessionRestoreResult(expiredByInactivity: expired);
    }

    await _sessionLocal.recordActivity();
    try {
      final profile = await _userRemote.getUserProfile(user.uid);
      final role = profile?.role ??
          UserRoleX.fromString(await _userRemote.getUserRole(user.uid));
      return SessionRestoreResult(role: role, user: profile);
    } catch (_) {
      final cachedRole = await _sessionLocal.getCachedRole();
      final role = UserRoleX.fromString(cachedRole);
      final fallbackUser = role == null
          ? null
          : AppUser(
              uid: user.uid,
              fullName: user.displayName ?? '',
              email: user.email ?? '',
              phoneNumber: user.phoneNumber ?? '',
              role: role,
            );
      return SessionRestoreResult(role: role, user: fallbackUser);
    }
  }

  @override
  Future<bool> validateAndRefreshSession() async {
    if (!hasCurrentUser) return true;
    final isValid = await _sessionLocal.isSessionValid();
    if (isValid) {
      await _sessionLocal.recordActivity();
      return true;
    }
    return false;
  }

  @override
  Future<bool> didExpireDueToInactivity() {
    return _sessionLocal.didExpireDueToInactivity();
  }
}
