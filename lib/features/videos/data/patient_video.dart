import 'package:video/core/network/api_config.dart';

class PatientVideo {
  const PatientVideo({required this.id, required this.source});

  factory PatientVideo.fromJson(Map<String, dynamic> json) {
    final source = json['source'];
    if (source is! String || source.isEmpty) {
      throw const FormatException('Invalid video source');
    }
    return PatientVideo(id: '${json['id']}', source: source);
  }

  final String id;
  final String source;

  Uri get url => ApiConfig.baseUrl.resolve(source);

  static List<PatientVideo> listFromResponse(Object? body) {
    if (body case {'data': {'videos': final List<dynamic> videos}}) {
      return videos
          .whereType<Map<String, dynamic>>()
          .map(PatientVideo.fromJson)
          .toList();
    }
    throw const FormatException('Invalid patient response');
  }
}
