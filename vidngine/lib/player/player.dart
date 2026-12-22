import 'package:flutter/widgets.dart';
import '../models/playback_settings.dart';

import 'package:vidngine_subtitles/vidngine_subtitles.dart';

class VideoTrack {
  final String id;
  final String? title;
  final String? language;
  final int? h;
  final int? w;
  final int? bitrate;

  const VideoTrack(this.id, this.title, this.language, {this.h, this.w, this.bitrate});

  factory VideoTrack.auto() => const VideoTrack('auto', 'auto', null);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VideoTrack && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class AudioTrack {
  final String id;
  final String? title;
  final String? language;
  final String? uri;

  const AudioTrack(this.id, this.title, this.language, {this.uri});

  factory AudioTrack.auto() => const AudioTrack('auto', 'auto', null);
  factory AudioTrack.no() => const AudioTrack('no', 'no', null);

  factory AudioTrack.uri(String uri, {String? title, String? language}) =>
      AudioTrack(uri, title, language, uri: uri);

  bool get isExternal => uri != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AudioTrack &&
          runtimeType == other.runtimeType &&
          (id == other.id || (uri != null && other.uri != null && uri == other.uri));

  @override
  int get hashCode => (uri ?? id).hashCode;
}

class Tracks {
  final List<VideoTrack> video;
  final List<AudioTrack> audio;
  final List<SubtitleTrack> subtitle;

  const Tracks({this.video = const [], this.audio = const [], this.subtitle = const []});
}

class Track {
  final VideoTrack video;
  final AudioTrack audio;
  final SubtitleTrack subtitle;

  const Track({
    this.video = const VideoTrack('auto', 'auto', null),
    this.audio = const AudioTrack('auto', 'auto', null),
    this.subtitle = const SubtitleTrack('auto', 'auto', null),
  });
}

abstract class PlayerStream {
  Stream<Duration> get position;
  Stream<Duration> get duration;
  Stream<bool> get playing;
  Stream<bool> get buffering;
  Stream<double> get volume;
  Stream<double> get rate;
  Stream<Tracks> get tracks;
  Stream<dynamic> get error;
  Stream<bool> get completed;
  Stream<Duration> get buffer;
  Stream<String?> get subtitleText;
}

abstract class PlayerState {
  Duration get position;
  Duration get duration;
  bool get playing;
  bool get buffering;
  double get volume;
  double get rate;
  Tracks get tracks;
  Track get track;
  Duration get buffer;
  String? get subtitleText;
}

abstract class Player {
  PlayerStream get stream;
  PlayerState get state;

  Future<void> play();
  Future<void> pause();
  Future<void> playOrPause();
  Future<void> seek(Duration position);
  Future<void> setRate(double rate);
  Future<void> setVolume(double volume);
  Future<void> setSubtitleTrack(SubtitleTrack track);
  Future<void> setAudioTrack(AudioTrack track);
  Future<void> setVideoTrack(VideoTrack track);
  Future<void> open(String resource,
      {Map<String, String>? headers, bool play = true});
  void setTracks(Tracks tracks);
  bool get hasWakelock;
  bool get isFullscreen;
  void enterFullscreen();
  void exitFullscreen();
  Future<void> stop();
  Future<void> dispose();

  Widget buildVideoView(
    BuildContext context, {
    required Widget Function(BuildContext) controlsBuilder,
    required PlaybackSettings playback,
    required BoxFit fit,
  });
}
