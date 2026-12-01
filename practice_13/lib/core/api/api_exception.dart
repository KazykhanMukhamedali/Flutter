sealed class ApiException implements Exception {
  const ApiException();
}

final class NoConnectionException extends ApiException {
  const NoConnectionException();

  @override
  String toString() => 'No internet connection or request timeout';
}

final class ServerException extends ApiException {
  final int status;

  const ServerException(this.status);

  @override
  String toString() => 'Server error: $status';
}

final class NotFoundException extends ApiException {
  const NotFoundException();

  @override
  String toString() => 'Resource not found';
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException();

  @override
  String toString() => 'Unauthorized request';
}

final class BadResponseException extends ApiException {
  final String detail;

  const BadResponseException(this.detail);

  @override
  String toString() => 'Bad response: $detail';
}
