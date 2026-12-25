class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => message;
}

class AuthAppException extends AppException {
  const AuthAppException(super.message, {super.code});
}

class NetworkAppException extends AppException {
  const NetworkAppException(super.message, {super.code});
}

class CacheAppException extends AppException {
  const CacheAppException(super.message, {super.code});
}
