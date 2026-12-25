import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/live_subtitle_transcription_controller.dart';
import 'package:rein_player/features/settings/controller/subtitle_styling_controller.dart';

class LiveSubtitleOverlay extends StatelessWidget {
  const LiveSubtitleOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LiveSubtitleTranscriptionController.to;
    final stylingController = SubtitleStylingController.to;
    return Obx(() {
      final caption = controller.currentCaption.value;
      if (caption.isEmpty) return const SizedBox.shrink();

      final settings = stylingController.settings.value;
      return Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: IgnorePointer(
          child: Padding(
            padding: stylingController
                .getSubtitlePadding()
                .add(const EdgeInsets.symmetric(horizontal: 20)),
            child: Text(
              caption,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: settings.textAlign,
              style: stylingController.getSubtitleTextStyle(),
            ),
          ),
        ),
      );
    });
  }
}
