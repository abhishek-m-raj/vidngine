import 'package:flutter/widgets.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class VideoPopScope extends StatelessWidget {
  final bool noFullscreen;
  final VidUiController uiController;
  final Widget child;

  const VideoPopScope({super.key, this.noFullscreen = false, required this.uiController, required this.child});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: uiController.fullscreenController.stream,
      builder: (context, snapshot) {
        final bool isFullscreen = snapshot.data ?? controller.isFullscreen;
        return PopScope(
          canPop: !isFullscreen && !Device.isTv,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;

            if (uiController.settingsOverlayController.isOpen) {
              uiController.settingsOverlayController.close();
            } else if (uiController.episodeOverlayController.isOpen) {
              uiController.episodeOverlayController.close();
            } else if (uiController.framesOverlayController.isOpen) {
              uiController.framesOverlayController.close();
            } else if (isFullscreen || noFullscreen || Device.isTv) {
              if (uiController.isControlsVisble && Device.isTv) {
                uiController.setControlsVisibility(false);
              } else {
                if (controller.isFullscreen) {
                  uiController.exFullscreen();
                }
                uiController.onBack?.call();
              }
            }
          },
          child: child,
        );
      },
    );
  }
}
