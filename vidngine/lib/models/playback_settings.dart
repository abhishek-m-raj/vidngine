class PlaybackSettings {
  final bool autoPlay;
  final bool skipTimestamps;
  final bool hardwareAcceleration;

  const PlaybackSettings({
    this.autoPlay = true,
    this.skipTimestamps = true,
    this.hardwareAcceleration = false,
  });

  PlaybackSettings copyWith({
    bool? autoPlay,
    bool? skipTimestamps,
    bool? hardwareAcceleration,
  }) {
    return PlaybackSettings(
      autoPlay: autoPlay ?? this.autoPlay,
      skipTimestamps: skipTimestamps ?? this.skipTimestamps,
      hardwareAcceleration: hardwareAcceleration ?? this.hardwareAcceleration,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'autoPlay': autoPlay,
      'skipTimestamps': skipTimestamps,
      'hardwareAcceleration': hardwareAcceleration,
    };
  }

  factory PlaybackSettings.fromMap(Map<String, dynamic> map) {
    return PlaybackSettings(
      autoPlay: map['autoPlay'] as bool? ?? true,
      skipTimestamps: map['skipTimestamps'] as bool? ?? true,
      hardwareAcceleration: map['hardwareAcceleration'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaybackSettings &&
          runtimeType == other.runtimeType &&
          autoPlay == other.autoPlay &&
          skipTimestamps == other.skipTimestamps &&
          hardwareAcceleration == other.hardwareAcceleration;

  @override
  int get hashCode => Object.hash(autoPlay, skipTimestamps, hardwareAcceleration);
}
