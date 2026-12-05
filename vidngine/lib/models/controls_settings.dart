class ControlsSettings {
  final int seekSeconds;
  final double fastForwardRate;

  const ControlsSettings({
    this.seekSeconds = 10,
    this.fastForwardRate = 2.0,
  });

  ControlsSettings copyWith({
    int? seekSeconds,
    double? fastForwardRate,
  }) {
    return ControlsSettings(
      seekSeconds: seekSeconds ?? this.seekSeconds,
      fastForwardRate: fastForwardRate ?? this.fastForwardRate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'seekSeconds': seekSeconds,
      'fastForwardRate': fastForwardRate,
    };
  }

  factory ControlsSettings.fromMap(Map<String, dynamic> map) {
    return ControlsSettings(
      seekSeconds: map['seekSeconds'] as int? ?? 10,
      fastForwardRate: (map['fastForwardRate'] as num?)?.toDouble() ?? 2.0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ControlsSettings &&
          runtimeType == other.runtimeType &&
          seekSeconds == other.seekSeconds &&
          fastForwardRate == other.fastForwardRate;

  @override
  int get hashCode => Object.hash(seekSeconds, fastForwardRate);
}
