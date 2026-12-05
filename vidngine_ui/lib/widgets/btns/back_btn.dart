import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class BackBtn extends StatelessWidget {
  const BackBtn({super.key, required this.style, required this.uiController});

  final VidStyle style;
  final VidUiController uiController;

  @override
  Widget build(BuildContext context) {
    return VidBtn(
      icon: const Icon(Icons.arrow_back),
      style: style,
      onTap: () async {
        if (Device.isTv) {
          if (uiController.controller.isFullscreen) {
            uiController.exFullscreen();
          }
          uiController.onBack?.call();
        } else {
          Navigator.of(context).maybePop();
        }
      },
    );
  }
}
