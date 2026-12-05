import 'playback_settings.dart';
import 'controls_settings.dart';
import 'package:vidngine_subtitles/vidngine_subtitles.dart';

export 'playback_settings.dart';
export 'controls_settings.dart';

class VideoSettings {
  final PlaybackSettings playback;
  final ControlsSettings controls;
  final SubtitleSettings subtitle;

  const VideoSettings({
    this.playback = const PlaybackSettings(),
    this.controls = const ControlsSettings(),
    this.subtitle = const SubtitleSettings(),
  });

  int get seekSeconds => controls.seekSeconds;
  double get fastForwardRate => controls.fastForwardRate;
  bool get autoPlay => playback.autoPlay;
  bool get skipTimestamps => playback.skipTimestamps;
  bool get hardwareAcceleration => playback.hardwareAcceleration;
  double get subtitleFontSize => subtitle.fontSize;
  String get subtitleColorHex => subtitle.colorHex;
  String get subtitleBackgroundColorHex => subtitle.backgroundColorHex;
  double get subtitleBackgroundOpacity => subtitle.backgroundOpacity;
  String get subtitleOutlineColorHex => subtitle.outlineColorHex;
  double get subtitleOutlineWidth => subtitle.outlineWidth;
  double get subtitleGlassBlur => subtitle.glassBlur;
  String get subtitleGlassTintHex => subtitle.glassTintHex;
  String get subtitleGoogleFontName => subtitle.googleFontName;
  double get subtitleBottomPadding => subtitle.bottomPadding;
  bool get usePackageSubtitleViewer => subtitle.usePackageSubtitleViewer;
  SubtitleShadowIntensity get subtitleShadowIntensity => subtitle.shadowIntensity;
  SubtitleFont get subtitleFont => subtitle.font;
  String? get subtitleFontFamily => subtitle.customFontFamily;
  SubtitleBackgroundType get subtitleBackgroundType => subtitle.backgroundType;
  double get subtitleBackgroundRoundness => subtitle.backgroundRoundness;
  double get subtitleBackgroundPaddingHorizontal => subtitle.backgroundPaddingHorizontal;
  double get subtitleBackgroundPaddingVertical => subtitle.backgroundPaddingVertical;

  VideoSettings copyWith({
    PlaybackSettings? playback,
    ControlsSettings? controls,
    SubtitleSettings? subtitle,
  }) {
    return VideoSettings(
      playback: playback ?? this.playback,
      controls: controls ?? this.controls,
      subtitle: subtitle ?? this.subtitle,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'playback': playback.toMap(),
      'controls': controls.toMap(),
      'subtitle': subtitle.toMap(),
    };
  }

  factory VideoSettings.fromMap(Map<String, dynamic> map) {
    return VideoSettings(
      playback: map['playback'] != null ? PlaybackSettings.fromMap(Map<String, dynamic>.from(map['playback'])) : const PlaybackSettings(),
      controls: map['controls'] != null ? ControlsSettings.fromMap(Map<String, dynamic>.from(map['controls'])) : const ControlsSettings(),
      subtitle: map['subtitle'] != null ? SubtitleSettings.fromMap(Map<String, dynamic>.from(map['subtitle'])) : const SubtitleSettings(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VideoSettings &&
          runtimeType == other.runtimeType &&
          playback == other.playback &&
          controls == other.controls &&
          subtitle == other.subtitle;

  @override
  int get hashCode => Object.hash(playback, controls, subtitle);
}
