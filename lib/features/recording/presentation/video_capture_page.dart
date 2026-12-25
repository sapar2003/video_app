import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:video/core/network/api_exception.dart';
import 'package:video/core/widgets/app_dialogs.dart';
import 'package:video/core/widgets/error_view.dart';
import 'package:video/features/home/presentation/home_page.dart';
import 'package:video/features/recording/data/recorded_video.dart';
import 'package:video/features/recording/presentation/widgets/capture_button.dart';
import 'package:video/features/videos/data/video_service.dart';

class VideoCapturePage extends StatefulWidget {
  const VideoCapturePage({super.key});

  @override
  State<VideoCapturePage> createState() => _VideoCapturePageState();
}

class _VideoCapturePageState extends State<VideoCapturePage>
    with WidgetsBindingObserver {
  final _videoService = VideoService();
  Future<void> _cameraQueue = Future.value();
  CameraController? _controller;
  RecordedVideo? _recordedVideo;
  bool _isRecording = false;
  bool _isBusy = false;
  bool _wasPaused = false;
  bool _hasCameraError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _enqueue(_openCamera);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _recordedVideo?.discardCompressed();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _wasPaused = true;
      _enqueue(_closeCamera);
    } else if (state == AppLifecycleState.resumed && _wasPaused) {
      _wasPaused = false;
      _enqueue(_openCamera);
    }
  }

  void _enqueue(Future<void> Function() action) {
    _cameraQueue = _cameraQueue.then((_) => action());
  }

  Future<void> _openCamera() async {
    if (!mounted || _controller != null) return;
    setState(() => _hasCameraError = false);

    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _showCameraError();
        return;
      }
      controller = CameraController(cameras.first, ResolutionPreset.high);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } on Exception {
      await controller?.dispose();
      _showCameraError();
    }
  }

  Future<void> _closeCamera() async {
    final controller = _controller;
    if (!mounted || controller == null) return;

    final wasRecording = controller.value.isRecordingVideo;
    setState(() {
      _controller = null;
      _isRecording = false;
    });
    try {
      if (wasRecording) {
        final file = await controller.stopVideoRecording();
        if (mounted) _keepRecording(file);
      }
    } on Exception {
      if (mounted) _showMessage('Video ýazgysy kesildi.');
    } finally {
      await controller.dispose();
    }
  }

  void _showCameraError() {
    if (mounted) setState(() => _hasCameraError = true);
  }

  Future<void> _toggleRecording() async {
    final controller = _controller;
    if (controller == null || _isBusy) return;

    setState(() => _isBusy = true);
    try {
      if (controller.value.isRecordingVideo) {
        final file = await controller.stopVideoRecording();
        if (!mounted) return;
        _keepRecording(file);
        _showMessage('Video ýatda saklandy!');
      } else {
        await _recordedVideo?.cancelCompression();
        await controller.startVideoRecording();
        if (!mounted || _controller != controller) return;
        setState(() => _isRecording = true);
      }
    } on CameraException {
      if (!mounted) return;
      setState(() => _isRecording = false);
      _showMessage('Video ýazgysynda näsazlyk ýüze çykdy.');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _keepRecording(XFile file) {
    _recordedVideo?.discardCompressed();
    final video = RecordedVideo(File(file.path));
    setState(() {
      _isRecording = false;
      _recordedVideo = video;
    });
    video.compress().ignore();
  }

  Future<void> _upload(RecordedVideo video) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    unawaited(showLoadingDialog(context, 'Ýüklenýär...'));

    String message;
    try {
      await _videoService.uploadVideo(await video.compress());
      unawaited(video.deleteAll());
      message = '✅ Video üstünlikli ugradyldy!';
      if (mounted) setState(() => _recordedVideo = null);
    } on ApiException catch (e) {
      message = '❌ Ugratmak başartmady. ${e.message}';
    } on Exception {
      message = '❌ Ugratmak başartmady.';
    }

    if (!mounted) return;
    navigator.pop();
    _showMessage(message);
  }

  void _showMessage(String message) {
    unawaited(showMessageDialog(context, message));
  }

  void _returnHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(builder: (_) => const HomePage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final video = _recordedVideo;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _returnHome();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(child: _buildPreview()),
              if (_controller != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 90,
                  child: CaptureButton(
                    icon: _isRecording ? Icons.stop : Icons.videocam,
                    label: _isRecording ? 'Duruzmak' : 'Video almak',
                    color: _isRecording ? Colors.red : Colors.orange,
                    onPressed: _toggleRecording,
                  ),
                ),
              if (video != null && !_isRecording && !_isBusy)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 20,
                  child: CaptureButton(
                    icon: Icons.upload,
                    label: 'Ugratmak',
                    color: Colors.green,
                    onPressed: () => _upload(video),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    if (_hasCameraError) {
      return ErrorView(
        message: 'Kamerany açyp bolmady. Kamera we mikrofon rugsadyny barlaň.',
        actionLabel: 'Täzeden synanyş',
        textColor: Colors.white,
        onAction: () => _enqueue(_openCamera),
      );
    }
    final controller = _controller;
    if (controller == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.orange),
      );
    }
    return Center(child: CameraPreview(controller));
  }
}
