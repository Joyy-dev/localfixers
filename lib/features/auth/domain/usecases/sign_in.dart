import 'package:localfixers/features/auth/domain/entities/app_user.dart';
import 'package:localfixers/features/auth/domain/repositories/auth_repository.dart';

class SignInUseCase {
  final AuthRepository _repository;

  const SignInUseCase(this._repository);

  Future<AppUser?> call({
    required String email,
    required String password,
    required bool keepSignedIn,
  }) {
    return _repository.signIn(
      email: email,
      password: password,
      keepSignedIn: keepSignedIn,
    );
  }
}
