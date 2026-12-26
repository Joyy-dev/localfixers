import 'package:flutter/material.dart';
import 'package:localfixers/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:localfixers/features/auth/domain/entities/app_user.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';
import 'package:localfixers/features/auth/domain/repositories/auth_repository.dart';
import 'package:localfixers/features/auth/domain/usecases/restore_session.dart';
import 'package:localfixers/features/auth/domain/usecases/sign_in.dart';
import 'package:localfixers/features/auth/domain/usecases/sign_out.dart';
import 'package:localfixers/features/auth/domain/usecases/sign_up.dart';

class AuthController with ChangeNotifier {
  final AuthRepository _repository;
  final SignInUseCase _signIn;
  final SignUpUseCase _signUp;
  final SignOutUseCase _signOut;
  final RestoreSessionUseCase _restoreSession;

  AppUser? _currentUser;
  UserRole? _activeRole;
  bool _isLoading = false;
  String? _errorMessage;

  AuthController({AuthRepository? repository})
      : _repository = repository ?? AuthRepositoryImpl(),
        _signIn = SignInUseCase(repository ?? AuthRepositoryImpl()),
        _signUp = SignUpUseCase(repository ?? AuthRepositoryImpl()),
        _signOut = SignOutUseCase(repository ?? AuthRepositoryImpl()),
        _restoreSession =
            RestoreSessionUseCase(repository ?? AuthRepositoryImpl());

  AppUser? get currentUser => _currentUser;
  UserRole? get activeRole => _activeRole;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated =>
      _currentUser != null || _repository.hasCurrentUser;

  Future<AppUser?> signIn({
    required String email,
    required String password,
    required bool keepSignedIn,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _signIn(
        email: email,
        password: password,
        keepSignedIn: keepSignedIn,
      );
      _currentUser = user;
      _activeRole = user?.role;
      return user;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<AppUser?> signUp({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _signUp(
        email: email,
        fullName: fullName,
        phoneNumber: phoneNumber,
        password: password,
        role: role,
      );
      _currentUser = user;
      _activeRole = user?.role;
      return user;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _signOut();
    _currentUser = null;
    _activeRole = null;
    notifyListeners();
  }

  Future<SessionRestoreResult> restoreSession() async {
    final result = await _restoreSession();
    _currentUser = result.user;
    _activeRole = result.role;
    notifyListeners();
    return result;
  }

  Future<bool?> handleAppResumed() async {
    if (!_repository.hasCurrentUser) return null;
    final isValid = await _repository.validateAndRefreshSession();
    if (isValid) return null;

    final expired = await _repository.didExpireDueToInactivity();
    await signOut();
    return expired;
  }
}
