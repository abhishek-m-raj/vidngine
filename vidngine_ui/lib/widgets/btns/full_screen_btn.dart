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
    return VidBtn(
      onTap: () => fullScreen(),
      icon: Icon(widget.uiController.controller.isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen),
      style: widget.style,
    );
  }
}
