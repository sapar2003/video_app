import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video/core/network/api_exception.dart';
import 'package:video/features/auth/data/auth_service.dart';
import 'package:video/features/auth/data/session_storage.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  AuthService serviceReturning(int status, String body) {
    return AuthService(client: MockClient((_) async => http.Response(body, status)));
  }

  Matcher throwsApiError(ApiError error) {
    return throwsA(isA<ApiException>().having((e) => e.error, 'error', error));
  }

  test('successful login saves the token', () async {
    await serviceReturning(200, '{"token":"abc"}').login('user', 'pass');
    expect(await const SessionStorage().readToken(), 'abc');
  });

  test('401 is reported as invalid credentials', () async {
    await expectLater(
      serviceReturning(401, '{}').login('user', 'pass'),
      throwsApiError(ApiError.invalidCredentials),
    );
    expect(await const SessionStorage().readToken(), isNull);
  });

  test('missing token is reported as a server error', () {
    return expectLater(
      serviceReturning(200, '{}').login('user', 'pass'),
      throwsApiError(ApiError.server),
    );
  });

  test('connection failure is reported as a network error', () {
    final service = AuthService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    return expectLater(
      service.login('user', 'pass'),
      throwsApiError(ApiError.network),
    );
  });
}
