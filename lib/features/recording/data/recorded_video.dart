import 'dart:io';

import 'package:video/core/network/api_exception.dart';
import 'package:video_compress/video_compress.dart';

class RecordedVideo {
  RecordedVideo(this._original);

  static Future<void> _queue = Future.value();

  final File _original;
  Future<File>? _compression;
  bool _isCancelled = false;
  bool _isRunning = false;

  Future<File> compress() {
    final current = _compression;
    if (current != null) return current;

    _isCancelled = false;
    final job = _queue.then((_) => _runCompression());
    _queue = job.then<void>((_) {}, onError: (Object _) {});
    _compression = job;
    return job;
  }

  Future<void> cancelCompression() async {
    final job = _compression;
    if (job == null) return;

    _isCancelled = true;
    if (_isRunning) await VideoCompress.cancelCompression();
    await job.then<void>((_) {}, onError: (Object _) {});
  }

  Future<void> discardCompressed() async {
    await cancelCompression();
    final job = _compression;
    if (job == null) return;

    _compression = null;
    await _delete(await job);
  }

  Future<void> deleteAll() async {
    await discardCompressed();
    await _delete(_original);
  }

  Future<File> _runCompression() async {
    if (!_isCancelled) {
      _isRunning = true;
      final info = await VideoCompress.compressVideo(
        _original.path,
        quality: VideoQuality.LowQuality,
        deleteOrigin: false,
      ).whenComplete(() => _isRunning = false);
      final file = info?.file;
      if (file != null && info?.isCancel != true) return file;
    }
    _compression = null;
    throw const ApiException(ApiError.compression);
  }

  Future<void> _delete(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      return;
    }
  }
}
