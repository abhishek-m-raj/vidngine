import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class VideoUI extends StatefulWidget {
  final VidUiController uiController;
  final VidStyle style;
  final List<VidBtn> extraBtns;
  final List<Widget> extraOverlays;
  final bool showFullScreenBtn;

  const VideoUI({
    super.key = const ValueKey("video"),
    required this.uiController,
    this.style = const VidStyle(),
    this.extraBtns = const [],
    this.extraOverlays = const [],
    this.showFullScreenBtn = true,
  });

  Controller get controller => uiController.controller;

  @override
  State<VideoUI> createState() => VideoUIState();
}

class VideoUIState extends State<VideoUI> {
  late List<StreamSubscription> subs;

  @override
  void initState() {
    super.initState();
    subs = [
      widget.controller.player.stream.error.listen((e) => log.e(e)),
      widget.uiController.isControlsVisbleController.stream
          .listen((e) => setState(() {})),
    ];
    widget.uiController.setControlsVisibility(true);
  }

  @override
  void dispose() {
    for (final sub in subs) {
      sub.cancel();
    }
    super.dispose();
  }

  EdgeInsets get padding {
    if (widget.style.playerMode == VidPlayerMode.mobile) {
      if (!widget.controller.isFullscreen) {
        return const EdgeInsets.only(top: 8, left: 8, right: 8);
      }
      return const EdgeInsets.all(16);
    } else {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
          .copyWith(bottom: 4);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: EventsListener(
        uiController: widget.uiController,
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(navigationMode: NavigationMode.directional),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              CoverImageOverlay(uiController: widget.uiController),
              ShadeOverlay(uiController: widget.uiController),
              StreamBuilder<String?>(
                stream: widget.controller.packageSubtitleStream,
                builder: (context, snapshot) {
                  final text =
                      (snapshot.data != null && snapshot.data!.isNotEmpty)
                          ? snapshot.data
                          : widget.controller.player.state.subtitleText;
                  return VideoSubtitleView(
                      text: text,
                      settings: widget.controller.settings.subtitle);
                },
              ),
              ForwardAndRewindOverlay(uiController: widget.uiController),
              Padding(
                padding: padding,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FocusTraversalOrder(
                      order: const NumericFocusOrder(1),
                      child: TopControlsOverlay(
                          uiController: widget.uiController,
                          style: widget.style),
                    ),
                    FocusTraversalOrder(
                      order: const NumericFocusOrder(3),
                      child: BottomControlsOverlay(
                        uiController: widget.uiController,
                        style: widget.style,
                        extraBtns: widget.extraBtns,
                        showFullScreenBtn: widget.showFullScreenBtn,
                      ),
                    ),
                  ],
                ),
              ),
              if (!Device.isTv)
                VolumeBrightnessOverlay(
                    uiController: widget.uiController, style: widget.style),
              FastForwardOverlay(uiController: widget.uiController),
              MiniProgressOverlay(uiController: widget.uiController),
              FocusTraversalOrder(
                order: const NumericFocusOrder(2),
                child: MiddleControlsOverlay(
                    uiController: widget.uiController, style: widget.style),
              ),
              LoadingOverlay(
                  uiController: widget.uiController, style: widget.style),
              SettingsOverlay(
                  uiController: widget.uiController, style: widget.style),
              ...widget.extraOverlays,
            ],
          ),
        ),
      ),
    );
  }
}
