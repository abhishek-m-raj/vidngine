import 'package:flutter/services.dart';
import 'package:vidngine_ui/ui_controller.dart';

/// Built-in player actions triggered by keyboard or TV remote input.
enum VidAction {
  playPause,
  fastForward,
  mute,
  skipChapter,
  toggleFullscreen,
  exitFullscreen,
  seekBackward,
  seekForward,
  volumeUp,
  volumeDown,
  showControls,
}

/// Customizable keyboard and TV remote shortcut bindings for [VideoPlayer].
///
/// Shortcuts are automatically ignored while any [EditableText] (such as a
/// `TextField`) has focus, or when Ctrl/Meta/Alt modifiers are held.
class VidShortcuts {
  final bool enabled;
  final double volumeStep;
  final Map<VidAction, List<LogicalKeyboardKey>> bindings;
  final Map<VidAction, List<LogicalKeyboardKey>> tvBindings;

  /// Optional hook invoked before built-in shortcuts. Return `true` to mark
  /// the event as handled and skip default handling.
  final bool Function(KeyEvent event, VidUiController uiController)? customHandler;

  const VidShortcuts({
    this.enabled = true,
    this.volumeStep = 5.0,
    this.bindings = defaultBindings,
    this.tvBindings = defaultTvBindings,
    this.customHandler,
  });

  const VidShortcuts.disabled()
      : enabled = false,
        volumeStep = 5.0,
        bindings = const {},
        tvBindings = const {},
        customHandler = null;

  static const Map<VidAction, List<LogicalKeyboardKey>> defaultBindings = {
    VidAction.playPause: [LogicalKeyboardKey.space],
    VidAction.fastForward: [LogicalKeyboardKey.keyP],
    VidAction.mute: [LogicalKeyboardKey.keyM],
    VidAction.skipChapter: [LogicalKeyboardKey.keyS],
    VidAction.toggleFullscreen: [LogicalKeyboardKey.keyF],
    VidAction.exitFullscreen: [LogicalKeyboardKey.escape],
    VidAction.seekBackward: [LogicalKeyboardKey.arrowLeft],
    VidAction.seekForward: [LogicalKeyboardKey.arrowRight],
    VidAction.volumeUp: [LogicalKeyboardKey.arrowUp],
    VidAction.volumeDown: [LogicalKeyboardKey.arrowDown],
  };

  static const Map<VidAction, List<LogicalKeyboardKey>> defaultTvBindings = {
    VidAction.showControls: [LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown],
    VidAction.playPause: [LogicalKeyboardKey.select, LogicalKeyboardKey.enter],
    VidAction.seekBackward: [LogicalKeyboardKey.arrowLeft],
    VidAction.seekForward: [LogicalKeyboardKey.arrowRight],
  };

  VidAction? resolve(LogicalKeyboardKey key, {bool isTv = false}) {
    final map = isTv ? tvBindings : bindings;
    for (final entry in map.entries) {
      if (entry.value.contains(key)) {
        return entry.key;
      }
    }
    return null;
  }

  VidShortcuts copyWith({
    bool? enabled,
    double? volumeStep,
    Map<VidAction, List<LogicalKeyboardKey>>? bindings,
    Map<VidAction, List<LogicalKeyboardKey>>? tvBindings,
    bool Function(KeyEvent event, VidUiController uiController)? customHandler,
  }) {
    return VidShortcuts(
      enabled: enabled ?? this.enabled,
      volumeStep: volumeStep ?? this.volumeStep,
      bindings: bindings ?? this.bindings,
      tvBindings: tvBindings ?? this.tvBindings,
      customHandler: customHandler ?? this.customHandler,
    );
  }
}
