import 'package:flutter/material.dart';
import 'package:video/core/network/api_exception.dart';
import 'package:video/core/theme/app_colors.dart';
import 'package:video/core/widgets/error_view.dart';
import 'package:video/features/videos/data/patient_video.dart';
import 'package:video/features/videos/data/video_service.dart';
import 'package:video/features/videos/presentation/video_player_page.dart';
import 'package:video/features/videos/presentation/widgets/video_card.dart';

class VideoListPage extends StatefulWidget {
  const VideoListPage({super.key, required this.onLoginRequired});

  final VoidCallback onLoginRequired;

  @override
  State<VideoListPage> createState() => _VideoListPageState();
}

class _VideoListPageState extends State<VideoListPage> {
  final _videoService = VideoService();
  List<PatientVideo>? _videos;
  ApiError? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final videos = await _videoService.fetchVideos();
      if (!mounted) return;
      setState(() {
        _videos = videos;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.error);
    }
  }

  void _retry() {
    setState(() {
      _videos = null;
      _error = null;
    });
    _load();
  }

  void _openVideo(PatientVideo video) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => VideoPlayerPage(videoUrl: video.url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: _buildContent());
  }

  Widget _buildContent() {
    final error = _error;
    if (error != null) {
      final needsLogin = error == ApiError.unauthorized;
      return ErrorView(
        message: error.message,
        actionLabel: needsLogin ? 'Girmek' : 'Täzeden synanyş',
        onAction: needsLogin ? widget.onLoginRequired : _retry,
      );
    }

    final videos = _videos;
    if (videos == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }

    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: _load,
      child: videos.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(48),
              children: const [
                Text('Entek video ýok.', textAlign: TextAlign.center),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: videos.length,
              itemBuilder: (_, index) => VideoCard(
                video: videos[index],
                onTap: () => _openVideo(videos[index]),
              ),
            ),
    );
  }
}
