import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class PauseBtn extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;

  const PauseBtn({super.key, required this.uiController, required this.style});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: controller.player.stream.playing,
      builder: (context, snapshot) {
        final bool playing = snapshot.data ?? controller.player.state.playing;
        return VidBtn(
          focusNode: uiController.playBtnFocusNode,
          onTap: () => controller.player.playOrPause(),
          icon: Icon(playing ? Icons.pause : Icons.play_arrow),
          style: style,
          size: overlayMainBtnSize(),
        );
      },
    );
  }
}
