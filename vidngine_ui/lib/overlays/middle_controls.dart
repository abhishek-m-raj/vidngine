import 'package:animated_visibility/animated_visibility.dart';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class MiddleControlsOverlay extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;

  const MiddleControlsOverlay({super.key, required this.uiController, required this.style});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: controller.player.stream.buffering,
      builder: (context, snapshot) {
        final bool providerLoading =
            (controller.player.state.duration == Duration.zero && uiController.providerController.coverImg != null);
        final bool buffering = snapshot.data ?? false;
        final bool visible = uiController.isControlsVisble && !(buffering || providerLoading);
        return IgnorePointer(
          ignoring: !visible,
          child: Center(
            child: AnimatedVisibility(
              visible: visible,
              enterDuration: 300.ms,
              exitDuration: 300.ms,
              enter: fadeIn(curve: Curves.easeOutCubic) + scaleIn(curve: Curves.easeOutCubic),
              exit: fadeOut(curve: Curves.easeOutCubic),
              child: PauseBtn(uiController: uiController, style: style),
            ),
          ),
        );
      },
    );
  }
}
