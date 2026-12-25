import 'package:flutter/material.dart';
import 'package:video/core/widgets/primary_button.dart';
import 'package:video/features/recording/presentation/video_capture_page.dart';

class RecordingGuidePage extends StatelessWidget {
  const RecordingGuidePage({super.key, this.step = 0});

  static const List<String> _images = ['assets/9.jpg', 'assets/7.jpg'];

  final int step;

  void _openNext(BuildContext context) {
    final isLastStep = step == _images.length - 1;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => isLastStep
            ? const VideoCapturePage()
            : RecordingGuidePage(step: step + 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset(
              _images[step],
              width: double.infinity,
              height: MediaQuery.sizeOf(context).height / 2,
              fit: BoxFit.fill,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 20),
              child: PrimaryButton(
                label: 'Indiki',
                onPressed: () => _openNext(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
