import 'package:animated_visibility/animated_visibility.dart';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class SkipBtn extends StatelessWidget {
  const SkipBtn({super.key, this.visible = true, required this.uiController});

  final bool visible;
  final VidUiController uiController;

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedVisibility(
      visible: (visible && (controller.currentChapter?.isSkippable ?? false)),
      enterDuration: 300.ms,
      exitDuration: 300.ms,
      enter: fadeIn(curve: Curves.easeInCubic) + slideInHorizontally(curve: Curves.easeOutCubic),
      exit: fadeOut(curve: Curves.easeOutCubic),
      child: OutlinedButton(
        onPressed: () {
          uiController.skipChapter();
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.black.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          side: const BorderSide(color: Colors.white24),
        ),
        child: Text(
          "Skip ${controller.currentChapter?.name ?? ""}",
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
