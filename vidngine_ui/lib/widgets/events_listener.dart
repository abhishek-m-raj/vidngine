import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class KeyEventsManager {
  final bool noFullscreen;
  final VidUiController uiController;
  VidShortcuts shortcuts;
  bool _tvSelectHeld = false;

  KeyEventsManager({
    required this.uiController,
    required this.noFullscreen,
    this.shortcuts = const VidShortcuts(),
  });

  void init() {
    ServicesBinding.instance.keyboard.addHandler(onKeyEvent);
  }

  void dispose() {
    ServicesBinding.instance.keyboard.removeHandler(onKeyEvent);
    if (uiController.isFastForwarding) {
      uiController.fastForward(false);
    }
  }

  bool _isTextInputFocused() {
    final focus = FocusManager.instance.primaryFocus;
    final context = focus?.context;
    if (context == null) return false;
    if (context.widget is EditableText) return true;
    return context.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool _hasModifierPressed() {
    final kb = HardwareKeyboard.instance;
    return kb.isControlPressed || kb.isMetaPressed || kb.isAltPressed;
  }

  bool onKeyEvent(KeyEvent event) {
    if (!shortcuts.enabled || _isTextInputFocused() || _hasModifierPressed()) {
      return false;
    }

    if (shortcuts.customHandler?.call(event, uiController) == true) {
      return true;
    }

    final bool isKeyUp = event is KeyUpEvent;
    final bool isKeyRepeat = event is KeyRepeatEvent;
    final bool isKeyDown = event is KeyDownEvent;

    if (uiController.settingsOverlayController.isOpen) {
      if (isKeyDown && event.logicalKey == LogicalKeyboardKey.escape) {
        uiController.settingsOverlayController.close();
        if (Device.isTv) {
          uiController.playBtnFocusNode.requestFocus();
        }
        return true;
      }
      return false;
    }

    if (Device.isTv) {
      return _tvControls(event.logicalKey, isKeyDown, isKeyRepeat, isKeyUp);
    }
    return _desktopControls(event.logicalKey, isKeyDown, isKeyRepeat, isKeyUp);
  }

  bool _tvControls(
    LogicalKeyboardKey key,
    bool isKeyDown,
    bool isKeyRepeat,
    bool isKeyUp,
  ) {
    final controller = uiController.controller;
    if (!(controller.isFullscreen || noFullscreen)) {
      return false;
    }

    // Let SeekBar handle its own arrow/select/escape events while scrubbing frames.
    if (uiController.framesOverlayController.isOpen) {
      return false;
    }

    final action = shortcuts.resolve(key, isTv: true);
    if (uiController.isControlsVisble) {
      if (isKeyDown || isKeyRepeat) {
        uiController.setControlsVisibility(true);
      }
      return false;
    }

    switch (action) {
      case VidAction.showControls:
        if (isKeyDown || isKeyRepeat) {
          uiController.setControlsVisibility(true);
          return true;
        }
        return false;
      case VidAction.playPause:
        // Hold select/enter to fast-forward; short press toggles controls.
        if (isKeyDown) {
          _tvSelectHeld = false;
          return true;
        }
        if (isKeyRepeat && !_tvSelectHeld) {
          _tvSelectHeld = true;
          uiController.fastForward(true);
          return true;
        }
        if (isKeyUp) {
          if (_tvSelectHeld) {
            _tvSelectHeld = false;
            uiController.fastForward(false);
          } else {
            uiController.setControlsVisibility(true);
          }
          return true;
        }
        return false;
      case VidAction.seekBackward:
        if (!isKeyUp) {
          uiController.seek?.call(RippleSide.left);
          return true;
        }
        return false;
      case VidAction.seekForward:
        if (!isKeyUp) {
          uiController.seek?.call(RippleSide.right);
          return true;
        }
        return false;
      default:
        return false;
    }
  }

  bool _desktopControls(
    LogicalKeyboardKey key,
    bool isKeyDown,
    bool isKeyRepeat,
    bool isKeyUp,
  ) {
    final controller = uiController.controller;
    final action = shortcuts.resolve(key);
    if (action == null) return false;

    if (action == VidAction.fastForward) {
      if (isKeyDown) {
        uiController.setControlsVisibility(false);
        uiController.fastForward(true);
        return true;
      }
      if (isKeyUp && uiController.isFastForwarding) {
        uiController.fastForward(false);
        return true;
      }
      return isKeyRepeat;
    }

    if (isKeyUp) return false;

    switch (action) {
      case VidAction.playPause:
        if (isKeyRepeat) return true;
        uiController.setControlsVisibility(controller.player.state.playing);
        controller.player.playOrPause();
        return true;
      case VidAction.skipChapter:
        if (isKeyRepeat) return false;
        if (controller.currentChapter?.isSkippable ?? false) {
          uiController.skipChapter();
          return true;
        }
        return false;
      case VidAction.seekBackward:
        uiController.seek?.call(RippleSide.left);
        return true;
      case VidAction.seekForward:
        uiController.seek?.call(RippleSide.right);
        return true;
      case VidAction.volumeUp:
        controller.volume.set(controller.volume.value + shortcuts.volumeStep);
        return true;
      case VidAction.volumeDown:
        controller.volume.set(controller.volume.value - shortcuts.volumeStep);
        return true;
      case VidAction.toggleFullscreen:
        if (isKeyRepeat || noFullscreen) return false;
        if (!controller.isFullscreen) {
          uiController.enFullscreen();
        } else {
          uiController.exFullscreen();
        }
        return true;
      case VidAction.exitFullscreen:
        if (isKeyRepeat) return false;
        if (controller.isFullscreen) {
          uiController.exFullscreen();
          return true;
        }
        return false;
      case VidAction.mute:
        if (isKeyRepeat) return true;
        controller.volume.setMute();
        return true;
      case VidAction.showControls:
        uiController.setControlsVisibility(true);
        return true;
      case VidAction.fastForward:
        return false;
    }
  }
}

class EventsListener extends StatefulWidget {
  final VidUiController uiController;
  final Widget child;

  const EventsListener({super.key, required this.uiController, required this.child});

  @override
  State<EventsListener> createState() => _EventsListenerState();
}

class _EventsListenerState extends State<EventsListener> {
  TapDownDetails? doubleTap;

  @override
  Widget build(BuildContext context) {
    final ui = widget.uiController;

    return ListenableBuilder(
      listenable: ui.settingsOverlayController,
      builder: (context, child) {
        if (!Device.isTv && !ui.settingsOverlayController.isOpen) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return MouseRegion(
                cursor: ui.isControlsVisble ? SystemMouseCursors.basic : SystemMouseCursors.none,
                onHover: onHoverEvent,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTapEvent,
                  onDoubleTap: () {
                    final details = doubleTap;
                    if (details != null) {
                      onDoubleTapEvent(details, constraints.maxWidth);
                    }
                  },
                  onDoubleTapDown: (details) => doubleTap = details,
                  onLongPress: onLongPressEvent,
                  onLongPressUp: onLongPressUpEvent,
                  onVerticalDragUpdate: (e) => onVerticalDragUpdateEvent(e, constraints.maxWidth),
                  onHorizontalDragStart: onHorizontalDragStartEvent,
                  onHorizontalDragUpdate: (e) => onHorizontalDragUpdateEvent(e, constraints.maxWidth),
                  onHorizontalDragEnd: onHorizontalDragEndEvent,
                  child: widget.child,
                ),
              );
            },
          );
        } else {
          return widget.child;
        }
      },
    );
  }

  void onLongPressUpEvent() {
    if (!widget.uiController.gestureSettings.fastForwardOnLongPress) {
      return;
    }
    widget.uiController.fastForward(false);
  }

  void onLongPressEvent() {
    if (!widget.uiController.gestureSettings.fastForwardOnLongPress) {
      return;
    }
    widget.uiController.setControlsVisibility(false);
    widget.uiController.fastForward(true);
  }

  void onHoverEvent(PointerHoverEvent event) {
    if (event.kind == PointerDeviceKind.touch) {
      return;
    }
    if (!widget.uiController.isControlsVisble) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.uiController.setControlsVisibility(true);
      });
    }
  }

  void onDoubleTapEvent(TapDownDetails details, double screenWidth) {
    if (widget.uiController.gestureSettings.seekOnDoubleTap) {
      if (details.globalPosition.dx < (screenWidth / 2)) {
        widget.uiController.seek?.call(RippleSide.left);
      } else {
        widget.uiController.seek?.call(RippleSide.right);
      }
    }
  }

  void onVerticalDragUpdateEvent(DragUpdateDetails details, double screenWidth) async {
    final ui = widget.uiController;
    final controller = ui.controller;
    if (!ui.gestureSettings.brightnesVolumeDrags) {
      return;
    }
    if (!controller.isFullscreen || ui.isControlsVisble) {
      return;
    }
    if (details.globalPosition.dx < (screenWidth / 2)) {
      final double brightnes = controller.brightness.value;
      final double val = brightnes - (details.delta.dy / 2);
      controller.brightness.set(val);
    } else {
      final double volume = controller.volume.value;
      final double val = volume - (details.delta.dy / 2);
      controller.volume.set(val);
    }
  }

  void onHorizontalDragStartEvent(DragStartDetails _) {
    final ui = widget.uiController;
    final controller = ui.controller;
    if (!ui.gestureSettings.seekOnHorizontalDrag) {
      return;
    }
    if (!controller.isFullscreen) {
      return;
    }
    ui.isDragSeeking = true;
    ui.seekDragedDur = controller.player.state.position;
  }

  void onHorizontalDragUpdateEvent(DragUpdateDetails details, double screenWidth) async {
    final ui = widget.uiController;
    final controller = ui.controller;
    if (!ui.gestureSettings.seekOnHorizontalDrag) {
      return;
    }
    if (!controller.isFullscreen) {
      return;
    }
    if (ui.isControlsVisble) {
      ui.setControlsVisibility(true);
    }
    final Duration dur = controller.player.state.duration;
    final double change = (details.delta.dx / screenWidth);
    final int offset = (change * dur.inSeconds).toInt();
    final Duration current = ui.seekDragedDur ?? controller.player.state.position;
    ui.seekDragedDur = (current + Duration(seconds: offset)).clamp(Duration.zero, dur);
    controller.player.seek(ui.seekDragedDur!);
  }

  void onHorizontalDragEndEvent(DragEndDetails _) {
    final ui = widget.uiController;
    final controller = ui.controller;
    if (!ui.gestureSettings.seekOnHorizontalDrag) {
      return;
    }
    if (!controller.isFullscreen) {
      return;
    }
    ui.isDragSeeking = false;
    ui.seekDragedDur = null;
  }

  void onTapEvent() {
    final ui = widget.uiController;
    final controller = ui.controller;
    if (ui.gestureSettings.pauseOnTap) {
      ui.setControlsVisibility(controller.player.state.playing);
      controller.player.playOrPause();
    } else {
      ui.setControlsVisibility(!ui.isControlsVisble);
    }
  }
}
