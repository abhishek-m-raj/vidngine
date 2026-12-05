import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class KeyEventsManager {
  final bool noFullscreen;
  final VidUiController uiController;

  KeyEventsManager({required this.uiController, required this.noFullscreen});

  static const pauseKey = LogicalKeyboardKey.space;
  static const fastForwardKey = LogicalKeyboardKey.keyP;
  static const muteKey = LogicalKeyboardKey.keyM;
  static const timestampSkipKey = LogicalKeyboardKey.keyS;
  static const tvSelectBtn = LogicalKeyboardKey.select;
  static const arrowUp = LogicalKeyboardKey.arrowUp;
  static const fullscreenKey = LogicalKeyboardKey.keyF;
  static const fullscreenexitKey = LogicalKeyboardKey.escape;
  static const doubleSeekRewindKey = LogicalKeyboardKey.arrowLeft;
  static const doubleSeekForwardKey = LogicalKeyboardKey.arrowRight;
  static const volumeUpKey = LogicalKeyboardKey.arrowUp;
  static const volumeDownKey = LogicalKeyboardKey.arrowDown;

  void init() {
    ServicesBinding.instance.keyboard.addHandler(onKeyEvent);
  }

  void dispose() {
    ServicesBinding.instance.keyboard.removeHandler(onKeyEvent);
  }

  bool onKeyEvent(KeyEvent event) {
    final LogicalKeyboardKey key = event.logicalKey;
    final bool isKeyUp = (event is KeyUpEvent);
    final bool isKeyRepeat = (event is KeyDownEvent);
    final bool isKeyDown = (event is KeyDownEvent);
    if (Device.isTv) {
      _tvControls(key, isKeyDown, isKeyRepeat, isKeyUp);
    } else {
      _desktopControls(key, isKeyDown, isKeyRepeat, isKeyUp);
    }
    return false;
  }

  bool _tvControls(LogicalKeyboardKey key, bool isKeyDown, bool isKeyRepeat, bool isKeyUp) {
    final controller = uiController.controller;
    if (controller.isFullscreen || noFullscreen) {
      if (key == arrowUp) {
        uiController.setControlsVisibility(true);
        return true;
      }
      if (!uiController.isControlsVisble) {
        if (key == tvSelectBtn) {
          if (isKeyDown) {
            uiController.fastForward(true);
            return true;
          } else if (isKeyUp) {
            uiController.fastForward(false);
            return true;
          }
        }
        if (!isKeyUp) {
          if (key == doubleSeekRewindKey) {
            uiController.seek?.call(RippleSide.left);
            return true;
          }
          if (key == doubleSeekForwardKey) {
            uiController.seek?.call(RippleSide.right);
            return true;
          }
        }
      } else {
        uiController.setControlsVisibility(true);
      }
    } else {
      uiController.setControlsVisibility(true);
    }
    return false;
  }

  Future<bool> _desktopControls(LogicalKeyboardKey key, bool isKeyDown, bool isKeyRepeat, bool isKeyUp) async {
    final controller = uiController.controller;
    if (key == fastForwardKey) {
      if (isKeyDown) {
        uiController.setControlsVisibility(false);
        uiController.fastForward(true);
        return true;
      } else if (isKeyUp) {
        uiController.fastForward(false);
        return true;
      }
    }
    if (!isKeyUp) {
      if (key == pauseKey) {
        uiController.setControlsVisibility(controller.player.state.playing);
        controller.player.playOrPause();
        return true;
      }
      if (key == timestampSkipKey) {
        if (controller.currentChapter?.isSkippable ?? false) {
          uiController.skipChapter();
          return true;
        }
      }
      if (key == doubleSeekRewindKey) {
        uiController.seek?.call(RippleSide.left);
        return true;
      }
      if (key == doubleSeekForwardKey) {
        uiController.seek?.call(RippleSide.right);
        return true;
      }
      if (key == volumeUpKey) {
        final double value = (controller.volume.value) + 0.5;
        controller.volume.set(value);
        return true;
      }
      if (key == volumeDownKey) {
        final double value = (controller.volume.value) - 0.5;
        controller.volume.set(value);
        return true;
      }
      if (key == fullscreenKey) {
        if (!controller.isFullscreen) {
          uiController.enFullscreen();
        } else {
          uiController.exFullscreen();
        }
        return true;
      }
      if (key == fullscreenexitKey) {
        if (controller.isFullscreen) {
          uiController.exFullscreen();
        }
        return true;
      }
      if (key == muteKey) {
        controller.volume.setMute();
        return true;
      }
    }
    return false;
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
                  onDoubleTap: () => onDoubleTapEvent(doubleTap!, constraints.maxWidth),
                  onDoubleTapDown: (details) => doubleTap = details,
                  onLongPress: onLongPressEvent,
                  onLongPressUp: onLongPressUpEvent,
                  onVerticalDragUpdate: (e) => onVerticalDragUpdateEvent(e, constraints.maxWidth),
                  onHorizontalDragStart: onHorizontalDragStartEvent,
                  onHorizontalDragUpdate: (e) => onHorizontalDragUpdateEvent(e, constraints.maxWidth),
                  onHorizontalDragEnd: onHorizontalDragEndEvent,
                  child: Focus(autofocus: true, child: widget.child),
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
    ui.seekDragedDur = (ui.seekDragedDur! + Duration(seconds: offset)).clamp(Duration.zero, dur);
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
