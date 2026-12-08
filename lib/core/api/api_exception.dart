sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No internet connection.']);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Please sign in again.']);
}

final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'This item no longer exists.']);
}

final class ClientException extends ApiException {
  const ClientException(this.statusCode)
    : super('Request failed ($statusCode).');

  final int statusCode;
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode)
    : super('Server error ($statusCode). Please try again.');

  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException([super.message = 'Invalid server response.']);
}
