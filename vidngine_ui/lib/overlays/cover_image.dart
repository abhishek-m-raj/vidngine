import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class CoverImageOverlay extends StatelessWidget {
  final VidUiController uiController;

  const CoverImageOverlay({super.key, required this.uiController});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Builder(
          builder: (context) {
            final cover = uiController.providerController.coverImg;
            if (controller.player.state.duration == Duration.zero && cover != null) {
              return Container(
                decoration: BoxDecoration(
                  image: DecorationImage(image: NetworkImage(cover), fit: BoxFit.cover),
                ),
              );
            } else {
              if (controller.datasource == null && !controller.player.state.buffering) {
                return const SizedBox.shrink();
              }
              if (controller.player.state.position != Duration.zero) {
                return const SizedBox.shrink();
              }
              if (controller.player.state.duration != Duration.zero) {
                return const SizedBox.shrink();
              }
              return controller.thumbnailVtt == null
                  ? const SizedBox.shrink()
                  : VttThumbnail(
                      vtt: controller.thumbnailVtt!,
                      baseUrl: controller.thumbnailVttBaseUrl ?? '',
                      currentTime: controller.player.state.position,
                      loading: const SizedBox.shrink(),
                      error: const SizedBox.shrink(),
                    );
            }
          },
        ),
      ),
    );
  }
}
