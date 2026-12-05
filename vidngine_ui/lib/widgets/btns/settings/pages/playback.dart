import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'settings_page.dart';

class SettingsPlaybackPage extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final VoidCallback onBack;

  const SettingsPlaybackPage({super.key, required this.uiController, required this.style, required this.onBack});

  Controller get controller => uiController.controller;

  static const playBacks = [0.5, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 4.0];

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: controller.player.stream.rate,
      builder: (context, snapshot) {
        return SettingsBtnPage(
          onTap: () => onBack(),
          itemCount: playBacks.length,
          builder: (index) {
            final double item = playBacks[index];
            final bool isSelected = (item == controller.player.state.rate);
            return HqListTile(
              title: "${item}x",
              isSelected: isSelected,
              style: style,
              onTap: () {
                controller.setPlaybackSpeed(item);
              },
            );
          },
        );
      },
    );
  }
}
