import 'package:animated_visibility/animated_visibility.dart';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class ShadeOverlay extends StatelessWidget {
  final VidUiController uiController;

  const ShadeOverlay({super.key, required this.uiController});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: StreamBuilder<bool>(
        stream: controller.player.stream.buffering,
        builder: (context, snapshot) {
          return AnimatedVisibility(
            visible: uiController.isControlsVisble || (snapshot.data ?? controller.player.state.buffering),
            enterDuration: 400.ms,
            exitDuration: 300.ms,
            enter: fadeIn(curve: Curves.easeOutCubic),
            exit: fadeOut(curve: Curves.easeOutCubic),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.024),
                          Colors.black.withValues(alpha: 0.4),
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.024),
                          Colors.black.withValues(alpha: 0.3),
                          Colors.black.withValues(alpha: 0.6),
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
