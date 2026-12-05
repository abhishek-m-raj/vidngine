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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (controller.datasource?.title != null)
                            Text(
                              controller.datasource!.title!,
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          if (controller.datasource?.subtitle != null)
                            Text(
                              controller.datasource!.subtitle!,
                              style: const TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                        ],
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
