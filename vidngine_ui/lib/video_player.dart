import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class VideoPlayer extends StatefulWidget {
  final Controller controller;
  final VidUiController? uiController;
  final VidStyle style;
  final VidShortcuts shortcuts;
  final List<VidBtn> extraBtns;
  final List<Widget> extraOverlays;
  final bool fullScreenBtn;

  /// Optional custom UI builder. Receives the managed [VidUiController] so
  /// custom player UIs reuse state, shortcuts, wakelock, fit, and fullscreen
  /// lifecycle without re-implementing them.
  final Widget Function(BuildContext context, VidUiController uiController)? uiBuilder;

  const VideoPlayer({
    super.key,
    required this.controller,
    this.uiController,
    this.style = const VidStyle(),
    this.shortcuts = const VidShortcuts(),
    this.extraBtns = const [],
    this.extraOverlays = const [],
    this.fullScreenBtn = true,
    this.uiBuilder,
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
    super.initState();
    _uiController =
        widget.uiController ?? VidUiController(controller: widget.controller);
    _keyEventsManager = KeyEventsManager(
      uiController: _uiController,
      noFullscreen: !widget.fullScreenBtn,
      shortcuts: widget.shortcuts,
    );
    _keyEventsManager.init();
    _fitSubscription = _uiController.fitController.stream.listen((_) {
      if (mounted) setState(() {});
    });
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
  }

  @override
  void didUpdateWidget(VideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shortcuts != oldWidget.shortcuts) {
      _keyEventsManager.shortcuts = widget.shortcuts;
    }
    if (widget.fullScreenBtn != oldWidget.fullScreenBtn) {
      _keyEventsManager.dispose();
      _keyEventsManager = KeyEventsManager(
        uiController: _uiController,
        noFullscreen: !widget.fullScreenBtn,
        shortcuts: widget.shortcuts,
      );
      _keyEventsManager.init();
    }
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
        if (widget.uiBuilder != null) {
          return widget.uiBuilder!(context, _uiController);
        }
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
