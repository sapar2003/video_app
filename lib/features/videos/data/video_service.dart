import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:video/core/network/api_config.dart';
import 'package:video/core/network/api_exception.dart';
import 'package:video/core/network/http_client.dart';
import 'package:video/features/auth/data/session_storage.dart';
import 'package:video/features/videos/data/patient_video.dart';

class VideoService {
  VideoService({
    http.Client? client,
    http.Client Function() createUploadClient = http.Client.new,
    SessionStorage session = const SessionStorage(),
  })  : _client = client ?? sharedHttpClient,
        _createUploadClient = createUploadClient,
        _session = session;

  final http.Client _client;
  final http.Client Function() _createUploadClient;
  final SessionStorage _session;

  Future<List<PatientVideo>> fetchVideos() async {
    final headers = await _authorizedHeaders();
    return guardApiCall(() async {
      final response = await _client
          .get(ApiConfig.patient, headers: headers)
          .timeout(ApiConfig.requestTimeout);
      _checkStatus(response.statusCode);
      return PatientVideo.listFromResponse(
        jsonDecode(utf8.decode(response.bodyBytes)),
      );
    });
  }

  Future<void> uploadVideo(File video) async {
    final headers = await _authorizedHeaders();
    final client = _createUploadClient();
    try {
      await guardApiCall(() async {
        final request = http.MultipartRequest('POST', ApiConfig.uploadVideo)
          ..headers.addAll(headers)
          ..files.add(await http.MultipartFile.fromPath('file', video.path));
        final response =
            await client.send(request).timeout(ApiConfig.uploadTimeout);
        _checkStatus(response.statusCode);
      });
    } finally {
      client.close();
    }
  }

  Future<Map<String, String>> _authorizedHeaders() async {
    final token = await _session.readToken();
    if (token == null) {
      throw const ApiException(ApiError.unauthorized);
    }
    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }

  void _checkStatus(int statusCode) {
    if (statusCode == 401) {
      throw const ApiException(ApiError.unauthorized);
    }
    if (statusCode != 200 && statusCode != 201) {
      throw const ApiException(ApiError.server);
    }
  }
}
