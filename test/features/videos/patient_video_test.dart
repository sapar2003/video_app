import 'package:flutter_test/flutter_test.dart';
import 'package:video/features/videos/data/patient_video.dart';

void main() {
  test('parses videos and resolves their urls', () {
    final videos = PatientVideo.listFromResponse({
      'data': {
        'videos': [
          {'id': 1, 'source': 'storage/a.mp4'},
          {'id': 2, 'source': '/storage/b.mp4'},
        ],
      },
    });

    expect(videos.map((v) => v.id), ['1', '2']);
    expect(videos.first.url.toString(), 'https://vot.co.tm/storage/a.mp4');
    expect(videos.last.url.toString(), 'https://vot.co.tm/storage/b.mp4');
  });

  test('rejects an unexpected response', () {
    expect(
      () => PatientVideo.listFromResponse({'data': null}),
      throwsFormatException,
    );
  });
}
