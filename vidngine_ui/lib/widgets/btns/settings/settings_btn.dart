import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class SettingsBtn extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;

  const SettingsBtn({super.key, required this.uiController, required this.style});

  @override
  Widget build(BuildContext context) {
    return VidBtn(
      onTap: () {
        uiController.settingsOverlayController.toggle();
      },
      icon: const Icon(Icons.settings),
      style: style,
    );
  }
}
