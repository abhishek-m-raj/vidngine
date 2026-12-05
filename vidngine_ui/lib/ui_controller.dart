import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

enum RippleSide { left, right }

class VidUiController {
  final Controller controller;

  StreamSubscription<Duration>? _posSub;
  Timer? _controlsVisibilityTimer;
  final FocusNode playBtnFocusNode = FocusNode();
  bool isTimestampSkipping = false;
  bool isControlsVisble = true;
  bool isFastForwarding = false;
  bool isDragSeeking = false;
  bool isForwardRewinding = false;
  Duration? seekDragedDur;
  BoxFit fit = BoxFit.contain;

  late final StreamController<BoxFit> fitController = StreamController<BoxFit>.broadcast();
  late final StreamController<bool> isControlsVisbleController = StreamController<bool>.broadcast();
  late final StreamController<bool> fullscreenController = StreamController<bool>.broadcast();

  final SettingsOverlayController settingsOverlayController = SettingsOverlayController();

  final OverlayController episodeOverlayController = OverlayController();
  final OverlayController framesOverlayController = OverlayController();
  final VidProviderController providerController = VidProviderController();
  VidProviderController get animeController => providerController;

  void Function()? onBack;
  void Function(RippleSide side)? seek;

  VidGestureSettings gestureSettings;

  VidUiController({
    required this.controller,
    this.gestureSettings = const VidGestureSettings(),
  }) {
    _posSub = controller.player.stream.position.listen(skipTimestamps);
  }

  void setOnBack(void Function() callback) {
    onBack = callback;
  }

  void cycleFit() {
    const List<BoxFit> fits = [BoxFit.contain, BoxFit.cover, BoxFit.fill];
    final int currentIndex = fits.indexOf(fit);
    fit = fits[(currentIndex + 1) % fits.length];
    fitController.add(fit);
  }

  void setControlsVisibility(bool visible) {
    if (isControlsVisble != visible) {
      if (Device.isTv && visible) {
        playBtnFocusNode.requestFocus();
      }
      isControlsVisble = visible;
      isControlsVisbleController.add(visible);
    }
    _controlsVisibilityTimer?.cancel();
    if (visible) {
      _controlsVisibilityTimer = Timer(const Duration(seconds: 5), () {
        if (isControlsVisble != false) {
          isControlsVisble = false;
          isControlsVisbleController.add(false);
        }
      });
    }
  }

  void fastForward(bool forward) async {
    if (forward && isFastForwarding) {
      return;
    }
    final double speed = controller.settings.fastForwardRate;
    if (forward) {
      isFastForwarding = true;
      if (!Device.isWeb && !Device.isLinux) {
        try {
          if ((await Vibration.hasVibrator()) == true) {
            Vibration.vibrate(amplitude: (255 * (1 / 3)).toInt(), duration: 100);
          }
        } catch (_) {}
      }
      SystemSound.play(SystemSoundType.click);
      controller.player.setRate(speed * controller.playbackSpeed);
    } else {
      isFastForwarding = false;
      controller.player.setRate(controller.playbackSpeed);
    }
  }

  void enFullscreen() async {
    try {
      controller.player.enterFullscreen();
      fullscreenController.add(true);
      SystemChrome.setPreferredOrientations(const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
      if (Device.isTv) {
        await Future.delayed(const Duration(milliseconds: 500), () => playBtnFocusNode.requestFocus());
      }
    } catch (_) {}
  }

  void exFullscreen() {
    try {
      controller.player.exitFullscreen();
      fullscreenController.add(false);
      if (Device.isMobile) {
        SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
      } else {
        SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
      }
    } catch (_) {}
  }

  void skipTimestamps(Duration pos) async {
    if (controller.settings.skipTimestamps) {
      for (Chapter i in controller.chapters) {
        final bool isSkippable = i.isSkippable && !isTimestampSkipping;
        final int index = controller.chapters.indexOf(i);
        if ((pos.inSeconds == i.at.floor()) && isSkippable && controller.player.state.playing) {
          isTimestampSkipping = true;
          late final int nextTimestampInSecond;
          if (index != controller.chapters.length - 1) {
            Chapter nextTimestamp = controller.chapters[index + 1];
            for (Chapter j in controller.chapters.sublist(index)) {
              if (controller.chapters.sublist(index).indexOf(j) == 0) {
                continue;
              }
              if (j.isSkippable) {
                try {
                  Chapter nextnext = controller.chapters.sublist(index)[controller.chapters.sublist(index).indexOf(j) + 1];
                  if (nextnext.isSkippable) {
                    continue;
                  } else {
                    nextTimestamp = j;
                    break;
                  }
                } catch (_) {}
              } else {
                break;
              }
            }
            log.i("skipping till ${nextTimestamp.name}");
            nextTimestampInSecond = nextTimestamp.at.floor();
          } else {
            log.i("skipping to duration");
            nextTimestampInSecond = controller.player.state.duration.inSeconds;
          }
          await controller.player.seek(Duration(seconds: nextTimestampInSecond));
          isTimestampSkipping = false;
        }
      }
    }
  }

  void skipChapter([Chapter? chapter]) async {
    final Chapter? skippingChapter = chapter ?? controller.currentChapter;
    if (skippingChapter == null) return;
    final int index = controller.chapters.indexOf(skippingChapter);
    if (!isTimestampSkipping) {
      isTimestampSkipping = true;
      late final int nextTimestampInSecond;
      if (index != (controller.chapters.length - 1)) {
        Chapter nextTimestamp = controller.chapters[index + 1];
        log.i("skipping till ${nextTimestamp.name}");
        nextTimestampInSecond = nextTimestamp.at.floor();
      } else {
        log.i("skipping to duration");
        nextTimestampInSecond = controller.player.state.duration.inSeconds;
      }
      await controller.player.seek(Duration(seconds: nextTimestampInSecond));
      isTimestampSkipping = false;
    }
  }

  void dispose() {
    _posSub?.cancel();
    _controlsVisibilityTimer?.cancel();
    playBtnFocusNode.dispose();
    fitController.close();
    isControlsVisbleController.close();
    fullscreenController.close();
    settingsOverlayController.dispose();
  }
}
