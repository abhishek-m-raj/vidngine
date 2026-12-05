class VidGestureSettings {
  final bool fastForwardOnLongPress;
  final bool seekOnDoubleTap;
  final bool pauseOnTap;
  final bool seekOnHorizontalDrag;
  final bool brightnesVolumeDrags;

  const VidGestureSettings({
    this.fastForwardOnLongPress = true,
    this.seekOnDoubleTap = true,
    this.pauseOnTap = false,
    this.seekOnHorizontalDrag = true,
    this.brightnesVolumeDrags = true,
  });

  VidGestureSettings copyWith({
    bool? fastForwardOnLongPress,
    bool? seekOnDoubleTap,
    bool? pauseOnTap,
    bool? seekOnHorizontalDrag,
    bool? brightnesVolumeDrags,
  }) {
    return VidGestureSettings(
      fastForwardOnLongPress: fastForwardOnLongPress ?? this.fastForwardOnLongPress,
      seekOnDoubleTap: seekOnDoubleTap ?? this.seekOnDoubleTap,
      pauseOnTap: pauseOnTap ?? this.pauseOnTap,
      seekOnHorizontalDrag: seekOnHorizontalDrag ?? this.seekOnHorizontalDrag,
      brightnesVolumeDrags: brightnesVolumeDrags ?? this.brightnesVolumeDrags,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fastForwardOnLongPress': fastForwardOnLongPress,
      'seekOnDoubleTap': seekOnDoubleTap,
      'pauseOnTap': pauseOnTap,
      'seekOnHorizontalDrag': seekOnHorizontalDrag,
      'brightnesVolumeDrags': brightnesVolumeDrags,
    };
  }

  factory VidGestureSettings.fromMap(Map<String, dynamic> map) {
    return VidGestureSettings(
      fastForwardOnLongPress: map['fastForwardOnLongPress'] as bool? ?? true,
      seekOnDoubleTap: map['seekOnDoubleTap'] as bool? ?? true,
      pauseOnTap: map['pauseOnTap'] as bool? ?? false,
      seekOnHorizontalDrag: map['seekOnHorizontalDrag'] as bool? ?? true,
      brightnesVolumeDrags: map['brightnesVolumeDrags'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VidGestureSettings &&
          runtimeType == other.runtimeType &&
          fastForwardOnLongPress == other.fastForwardOnLongPress &&
          seekOnDoubleTap == other.seekOnDoubleTap &&
          pauseOnTap == other.pauseOnTap &&
          seekOnHorizontalDrag == other.seekOnHorizontalDrag &&
          brightnesVolumeDrags == other.brightnesVolumeDrags;

  @override
  int get hashCode => Object.hash(
        fastForwardOnLongPress,
        seekOnDoubleTap,
        pauseOnTap,
        seekOnHorizontalDrag,
        brightnesVolumeDrags,
      );
}
