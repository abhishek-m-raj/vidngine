import 'package:flutter/widgets.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class LoadingOverlay extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;

  const LoadingOverlay({super.key, required this.uiController, required this.style});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: StreamBuilder(
        stream: controller.player.stream.buffering,
        builder: (context, snapshot) {
          final bool providerLoading =
              (controller.player.state.duration == Duration.zero && uiController.providerController.coverImg != null);
          final bool buffering = snapshot.data ?? false;
          return LoadingIndicator(style: style, buffering: buffering || providerLoading);
        },
      ),
    );
  }
}
