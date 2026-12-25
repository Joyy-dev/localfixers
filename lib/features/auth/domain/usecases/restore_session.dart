import 'package:localfixers/features/auth/domain/repositories/auth_repository.dart';

class RestoreSessionUseCase {
  final AuthRepository _repository;

  const RestoreSessionUseCase(this._repository);

  Future<SessionRestoreResult> call() => _repository.restoreActiveSession();
}
