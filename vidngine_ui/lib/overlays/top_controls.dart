import 'package:animated_visibility/animated_visibility.dart';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class TopControlsOverlay extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;

  const TopControlsOverlay({super.key, required this.uiController, required this.style});

  Controller get controller => uiController.controller;

  Widget topRow() {
    return Builder(
      builder: (context) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (Navigator.of(context).canPop()) ...[
                    BackBtn(style: style, uiController: uiController),
                    const SizedBox(width: 12),
                  ],
                  if (style.playerMode != VidPlayerMode.mobile || controller.isFullscreen)
                    Expanded(
                      child: StreamBuilder<Datasource?>(
                        stream: controller.streams.onVideoLoaded,
                        builder: (context, snapshot) {
                          final ds = snapshot.data ?? controller.datasource;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (ds?.title != null)
                                Text(
                                  ds!.title!,
                                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              if (ds?.subtitle != null)
                                Text(
                                  ds!.subtitle!,
                                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            if (style.playerMode == VidPlayerMode.mobile)
              Row(
                children: [
                  const SizedBox(width: 24),
                  MuteBtn(controller: controller, style: style),
                  SettingsBtn(uiController: uiController, style: style),
                  if (style.playerMode != VidPlayerMode.mobile || !controller.isFullscreen)
                    FullScreenBtn(uiController: uiController, style: style),
                ],
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedVisibility(
      visible: uiController.isControlsVisble,
      enterDuration: 400.ms,
      exitDuration: 300.ms,
      enter: fadeIn(curve: Curves.easeOutCubic),
      exit: fadeOut(curve: Curves.easeOutCubic),
      child: Builder(
        builder: (context) {
          return topRow();
        },
      ),
    );
  }
}
