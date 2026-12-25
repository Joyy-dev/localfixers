import 'package:localfixers/features/auth/domain/entities/app_user.dart';
import 'package:localfixers/features/auth/domain/enums/user_role.dart';
import 'package:localfixers/features/auth/domain/repositories/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository _repository;

  const SignUpUseCase(this._repository);

  Future<AppUser?> call({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String password,
    required UserRole role,
  }) {
    return _repository.signUp(
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
      password: password,
      role: role,
    );
  }
}
