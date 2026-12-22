import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class FullScreenBtn extends StatefulWidget {
  final VidUiController uiController;
  final VidStyle style;

  const FullScreenBtn({super.key, required this.style, required this.uiController});

  @override
  State<FullScreenBtn> createState() => FullScreenBtnState();
}

class FullScreenBtnState extends State<FullScreenBtn> {
  void fullScreen() {
    if (!widget.uiController.controller.isFullscreen) {
      widget.uiController.enFullscreen();
    } else {
      widget.uiController.exFullscreen();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: widget.uiController.fullscreenController.stream,
      builder: (context, snapshot) {
        final bool isFullscreen = snapshot.data ?? widget.uiController.controller.isFullscreen;
        return VidBtn(
          onTap: fullScreen,
          icon: Icon(isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen),
          style: widget.style,
        );
      },
    );
  }
}
