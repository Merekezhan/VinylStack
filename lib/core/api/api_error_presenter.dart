import 'api_exception.dart';

abstract final class ApiErrorPresenter {
  static String title(ApiException error) {
    return switch (error) {
      NoConnectionException() => "You're offline",
      UnauthorizedException() => 'Session expired',
      NotFoundException() => 'Record not found',
      ClientException() => 'Request failed',
      ServerException() => 'Server unavailable',
      BadResponseException() => 'Something went wrong',
    };
  }

  static String message(ApiException error) {
    return switch (error) {
      NoConnectionException() =>
        'Check your internet connection and try again.',
      UnauthorizedException() => 'Your session expired. Please sign in again.',
      NotFoundException() =>
        'This record is no longer available. '
            'Go back or refresh the list.',
      ClientException(:final statusCode) =>
        'Request failed ($statusCode). Please try again.',
      ServerException(:final statusCode) =>
        'Server error ($statusCode). Please try again later.',
      BadResponseException() =>
        'We could not process the server response. '
            'Please try again.',
    };
  }

  static String retryLabel(ApiException error) {
    return switch (error) {
      NoConnectionException() => 'Retry connection',
      UnauthorizedException() => 'Sign in again',
      NotFoundException() => 'Refresh records',
      ClientException() => 'Retry',
      ServerException() => 'Retry',
      BadResponseException() => 'Retry',
    };
  }
}
