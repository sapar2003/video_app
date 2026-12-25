import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:video/core/network/api_config.dart';
import 'package:video/core/network/api_exception.dart';
import 'package:video/core/network/http_client.dart';
import 'package:video/features/auth/data/session_storage.dart';

class AuthService {
  AuthService({
    http.Client? client,
    SessionStorage session = const SessionStorage(),
  })  : _client = client ?? sharedHttpClient,
        _session = session;

  final http.Client _client;
  final SessionStorage _session;

  Future<void> login(String username, String password) {
    return guardApiCall(() async {
      final response = await _client
          .post(
            ApiConfig.login,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(ApiConfig.requestTimeout);

      if (const {400, 401, 403, 422}.contains(response.statusCode)) {
        throw const ApiException(ApiError.invalidCredentials);
      }
      if (response.statusCode != 200) {
        throw const ApiException(ApiError.server);
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body case {'token': final String token} when token.isNotEmpty) {
        await _session.saveToken(token);
        return;
      }
      throw const ApiException(ApiError.server);
    });
  }

  Future<void> logout() => _session.clear();
}
