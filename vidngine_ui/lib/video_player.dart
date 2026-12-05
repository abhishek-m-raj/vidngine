import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class VideoPlayer extends StatefulWidget {
  final Controller controller;
  final VidUiController? uiController;
  final VidStyle style;
  final List<VidBtn> extraBtns;
  final List<Widget> extraOverlays;
  final bool fullScreenBtn;

  const VideoPlayer({
    super.key,
    required this.controller,
    this.uiController,
    this.style = const VidStyle(),
    this.extraBtns = const [],
    this.extraOverlays = const [],
    this.fullScreenBtn = true,
  });

  @override
  State<VideoPlayer> createState() => _VideoPlayerState();
}

class _VideoPlayerState extends State<VideoPlayer> {
  late final VidUiController _uiController;
  late KeyEventsManager _keyEventsManager;
  late StreamSubscription<BoxFit> _fitSubscription;
  StreamSubscription<bool>? _playingSubscription;

  @override
  void initState() {
    _uiController =
        widget.uiController ?? VidUiController(controller: widget.controller);
    _keyEventsManager = KeyEventsManager(
        uiController: _uiController, noFullscreen: !widget.fullScreenBtn);
    _keyEventsManager.init();
    _fitSubscription =
        _uiController.fitController.stream.listen((_) => setState(() {}));
    if (!widget.controller.player.hasWakelock) {
      _playingSubscription =
          widget.controller.player.stream.playing.listen((isPlaying) {
        if (isPlaying) {
          WakelockPlus.enable();
        } else {
          WakelockPlus.disable();
        }
      });
      if (widget.controller.player.state.playing) {
        WakelockPlus.enable();
      }
    }
    super.initState();
  }

  @override
  void dispose() {
    _keyEventsManager.dispose();
    _fitSubscription.cancel();
    _playingSubscription?.cancel();
    if (!widget.controller.player.hasWakelock) {
      WakelockPlus.disable();
    }
    widget.controller.brightness.reset();
    if (widget.uiController == null) {
      _uiController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool shouldClip = widget.style.playerMode == VidPlayerMode.desktop &&
        widget.fullScreenBtn;
    Widget view = widget.controller.player.buildVideoView(
      context,
      fit: _uiController.fit,
      playback: widget.controller.settings.playback,
      controlsBuilder: (context) {
        return VideoUI(
          style: widget.style,
          uiController: _uiController,
          extraBtns: widget.extraBtns,
          extraOverlays: widget.extraOverlays,
          showFullScreenBtn: widget.fullScreenBtn,
        );
      },
    );

    return Container(
      clipBehavior: shouldClip ? Clip.hardEdge : Clip.none,
      decoration: shouldClip
          ? BoxDecoration(borderRadius: BorderRadius.circular(8))
          : null,
      child: AspectRatio(aspectRatio: 16 / 9, child: view),
    );
  }
}
