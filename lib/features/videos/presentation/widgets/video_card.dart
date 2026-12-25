import 'package:flutter/material.dart';
import 'package:video/core/theme/app_colors.dart';
import 'package:video/features/videos/data/patient_video.dart';

class VideoCard extends StatelessWidget {
  const VideoCard({super.key, required this.video, required this.onTap});

  final PatientVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.video_collection, color: AppColors.accent),
        title: Text('Video ${video.id}'),
        trailing: const Icon(Icons.play_arrow, color: AppColors.accent),
      ),
    );
  }
}
