import 'package:animated_visibility/animated_visibility.dart';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class FastForwardOverlay extends StatelessWidget {
  final VidUiController uiController;

  const FastForwardOverlay({super.key, required this.uiController});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: StreamBuilder(
          stream: controller.player.stream.rate,
          builder: (context, snapshot) {
            final double playbackRate = snapshot.data ?? 0;
            return AnimatedVisibility(
              visible: uiController.isFastForwarding,
              enter: scaleIn(initialScale: 0.8, alignment: Alignment.topCenter, curve: Curves.easeInCubic) + fadeIn(),
              exit: scaleOut(targetScale: 0.8, alignment: Alignment.topCenter, curve: Curves.easeInCubic) + fadeOut(),
              enterDuration: const Duration(milliseconds: 100),
              exitDuration: const Duration(milliseconds: 80),
              child: Container(
                width: 70,
                height: 40,
                alignment: Alignment.center,
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black54.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${playbackRate.toString()} x",
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
