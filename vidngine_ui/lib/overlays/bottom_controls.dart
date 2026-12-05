import 'package:animated_visibility/animated_visibility.dart';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class BottomControlsOverlay extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final List<VidBtn> extraBtns;
  final bool showFullScreenBtn;

  const BottomControlsOverlay({
    super.key,
    required this.uiController,
    required this.style,
    this.extraBtns = const [],
    this.showFullScreenBtn = true,
  });

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [SkipBtn(visible: !uiController.isControlsVisble, uiController: uiController)],
        ),
        if (style.playerMode == VidPlayerMode.mobile) const SizedBox(height: 12),
        AnimatedVisibility(
          visible: uiController.isControlsVisble,
          enterDuration: 500.ms,
          exitDuration: 300.ms,
          enter: fadeIn(curve: Curves.easeOutCubic) + slideInVertically(curve: Curves.easeOutCubic),
          exit: fadeOut(curve: Curves.easeOutCubic),
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    FocusTraversalOrder(
                      order: const NumericFocusOrder(2),
                      child: _BottomRow(
                        uiController: uiController,
                        style: style,
                        extraBtns: extraBtns,
                        showFullScreenBtn: showFullScreenBtn,
                      ),
                    ),
                    if (Device.isTv)
                      FocusTraversalOrder(
                        order: const NumericFocusOrder(1),
                        child: Focus(
                          onFocusChange: (focused) {
                            if (focused) {
                              FocusScope.of(context).nextFocus();
                            }
                          },
                          child: const SizedBox(width: 100, height: 10),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                FocusTraversalOrder(
                  order: const NumericFocusOrder(3),
                  child: SeekBar(uiController: uiController, style: style),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomRow extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final List<VidBtn> extraBtns;
  final bool showFullScreenBtn;

  const _BottomRow({
    required this.uiController,
    required this.style,
    required this.extraBtns,
    required this.showFullScreenBtn,
  });

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [TimeLabel(isVisible: controller.player.state.duration != Duration.zero, controller: controller)],
        ),
        if (style.playerMode != VidPlayerMode.mobile)
          Row(
            children: [
              SkipBtn(uiController: uiController),
              const SizedBox(width: 8),
              ...extraBtns,
              FitBtn(uiController: uiController, style: style),
              MuteBtn(controller: controller, style: style),
              SettingsBtn(uiController: uiController, style: style),
              if (showFullScreenBtn) FullScreenBtn(uiController: uiController, style: style),
            ],
          ),
        if (style.playerMode == VidPlayerMode.mobile) SkipBtn(uiController: uiController),
      ],
    );
  }
}
