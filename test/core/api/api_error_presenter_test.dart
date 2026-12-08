import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/core/api/api_error_presenter.dart';

void main() {
  group('ApiErrorPresenter', () {
    test('handles no connection', () {
      const error = NoConnectionException();

      expect(ApiErrorPresenter.title(error), "You're offline");

      expect(ApiErrorPresenter.retryLabel(error), 'Retry connection');
    });

    test('handles unauthorized session', () {
      const error = UnauthorizedException();

      expect(ApiErrorPresenter.title(error), 'Session expired');

      expect(ApiErrorPresenter.message(error), contains('sign in again'));
    });

    test('handles missing record', () {
      const error = NotFoundException();

      expect(ApiErrorPresenter.title(error), 'Record not found');

      expect(ApiErrorPresenter.message(error), contains('no longer available'));
    });

    test('displays client error status code', () {
      const error = ClientException(400);

      expect(ApiErrorPresenter.message(error), contains('400'));
    });

    test('displays server error status code', () {
      const error = ServerException(503);

      expect(ApiErrorPresenter.message(error), contains('503'));

      expect(ApiErrorPresenter.retryLabel(error), 'Retry');
    });

    test('hides technical bad response details', () {
      const error = BadResponseException('Invalid field type: artist-credit');

      final message = ApiErrorPresenter.message(error);

      expect(message, isNot(contains('artist-credit')));
      expect(message, contains('server response'));
    });
  });
}
