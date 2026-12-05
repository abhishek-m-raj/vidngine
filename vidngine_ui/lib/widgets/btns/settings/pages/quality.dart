import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'settings_page.dart';

class SettingsQualityPage extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final VoidCallback onBack;

  const SettingsQualityPage({super.key, required this.uiController, required this.style, required this.onBack});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: controller.player.stream.tracks,
      builder: (context, snapshot) {
        return SettingsBtnPage(
          onTap: () => onBack(),
          itemCount: controller.videoTracks.length,
          builder: (index) {
            final VideoTrack videoTrack = controller.videoTracks[index];
            final VideoTrack currentTrack = controller.currentTrack;
            final int? quality = videoTrack.h;
            final String id = videoTrack.id;
            final bool isSelected = (quality == currentTrack.h);
            return HqListTile(
              title: id != "auto" ? "${quality}P" : "Auto",
              isSelected: isSelected,
              style: style,
              onTap: () {
                controller.switchQuality(videoTrack);
              },
            );
          },
        );
      },
    );
  }
}
