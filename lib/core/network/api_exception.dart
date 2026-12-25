import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

enum ApiError {
  network('Internet baglanyşygyny barlaň we täzeden synanyşyň.'),
  invalidCredentials('Ulanyjy adyňyz ýa-da parolyňyz nädogry!'),
  unauthorized('Ulgama täzeden girmeli.'),
  compression('Videony taýýarlap bolmady.'),
  server('Serwerde näsazlyk ýüze çykdy. Soňrak synanyşyň.');

  const ApiError(this.message);

  final String message;
}

class ApiException implements Exception {
  const ApiException(this.error);

  final ApiError error;

  String get message => error.message;

  @override
  String toString() => 'ApiException(${error.name})';
}

Future<T> guardApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on SocketException {
    throw const ApiException(ApiError.network);
  } on TlsException {
    throw const ApiException(ApiError.network);
  } on TimeoutException {
    throw const ApiException(ApiError.network);
  } on http.ClientException {
    throw const ApiException(ApiError.network);
  } on FormatException {
    throw const ApiException(ApiError.server);
  }
}
