import 'package:animated_visibility/animated_visibility.dart';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class MiniProgressOverlay extends StatelessWidget {
  final VidUiController uiController;

  const MiniProgressOverlay({super.key, required this.uiController});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: StreamBuilder(
          stream: controller.player.stream.position,
          builder: (context, snapshot) {
            final Duration pos = uiController.seekDragedDur ?? controller.player.state.position;
            final Duration dur = controller.player.state.duration;
            final double? progress = dur.inMilliseconds > 0
                ? (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0)
                : null;
            return AnimatedVisibility(
              visible: uiController.isDragSeeking || uiController.isForwardRewinding,
              enter: scaleIn(initialScale: 0.9, alignment: Alignment.topCenter, curve: Curves.easeInCubic) + fadeIn(),
              exit: scaleOut(targetScale: 0.9, alignment: Alignment.topCenter, curve: Curves.easeInCubic) + fadeOut(),
              enterDuration: const Duration(milliseconds: 100),
              exitDuration: const Duration(milliseconds: 90),
              child: Container(
                width: 250,
                height: 75,
                alignment: Alignment.center,
                margin: const EdgeInsets.all(10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.fast_forward, color: Colors.white, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          "${pos.label()} / ${dur.label()}",
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: progress,
                      borderRadius: BorderRadius.circular(4),
                      minHeight: 8,
                      color: const Color(0xFF6750A4),
                      backgroundColor: Colors.white24,
                      trackGap: 0,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
