import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video/core/widgets/error_view.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({super.key, required this.videoUrl});

  final Uri videoUrl;

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final controller = VideoPlayerController.networkUrl(widget.videoUrl);
    _videoController = controller;
    try {
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _chewieController = ChewieController(videoPlayerController: controller);
      });
    } on Exception {
      if (!mounted) return;
      setState(() => _hasError = true);
    }
  }

  void _retry() {
    _videoController?.dispose();
    setState(() => _hasError = false);
    _initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: _buildContent()));
  }

  Widget _buildContent() {
    if (_hasError) {
      return ErrorView(
        message: 'Videony açyp bolmady.',
        actionLabel: 'Täzeden synanyş',
        onAction: _retry,
      );
    }
    final controller = _chewieController;
    if (controller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Chewie(controller: controller);
  }
}
