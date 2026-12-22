import 'dart:async';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart' as mkv;
import 'package:vidngine/vidngine.dart';

class MediaKitPlayerStream implements PlayerStream {
  final MediaKitPlayer _player;
  MediaKitPlayerStream(this._player);

  @override
  Stream<Duration> get position => _player._player.stream.position;
  @override
  Stream<Duration> get duration => _player._player.stream.duration;
  @override
  Stream<bool> get playing => _player._player.stream.playing;
  @override
  Stream<bool> get buffering => _player._player.stream.buffering;
  @override
  Stream<double> get volume => _player._player.stream.volume;
  @override
  Stream<double> get rate => _player._player.stream.rate;
  @override
  Stream<Tracks> get tracks => _player._tracksStreamController.stream;
  @override
  Stream<dynamic> get error => _player._player.stream.error;
  @override
  Stream<bool> get completed => _player._player.stream.completed;
  @override
  Stream<Duration> get buffer => _player._player.stream.buffer;
  @override
  Stream<String?> get subtitleText => _player._player.stream.subtitle
      .map((s) => s.isNotEmpty ? s.join('\n') : null);
}

class MediaKitPlayerState implements PlayerState {
  final MediaKitPlayer _player;
  MediaKitPlayerState(this._player);

  @override
  Duration get position => _player._player.state.position;
  @override
  Duration get duration => _player._player.state.duration;
  @override
  bool get playing => _player._player.state.playing;
  @override
  bool get buffering => _player._player.state.buffering;
  @override
  double get volume => _player._player.state.volume;
  @override
  double get rate => _player._player.state.rate;
  @override
  Tracks get tracks => _player._getCombinedTracks();
  @override
  Track get track => _player._getEffectiveTrack();
  @override
  Duration get buffer => _player._player.state.buffer;
  @override
  String? get subtitleText => _player._player.state.subtitle.isNotEmpty
      ? _player._player.state.subtitle.join('\n')
      : null;
}

Tracks _mapTracks(mk.Tracks t) {
  return Tracks(
    video: t.video
        .map((v) => VideoTrack(v.id, v.title, v.language, h: v.h, w: v.w, bitrate: v.bitrate))
        .toList(),
    audio: t.audio
        .map((a) => AudioTrack(a.id, a.title, a.language))
        .toList(),
    subtitle: t.subtitle
        .map((s) => SubtitleTrack(s.id, s.title, s.language))
        .toList(),
  );
}

Track _mapTrack(mk.Track t) {
  return Track(
    video: VideoTrack(t.video.id, t.video.title, t.video.language,
        h: t.video.h, w: t.video.w, bitrate: t.video.bitrate),
    audio: AudioTrack(t.audio.id, t.audio.title, t.audio.language),
    subtitle:
        SubtitleTrack(t.subtitle.id, t.subtitle.title, t.subtitle.language),
  );
}

class MediaKitPlayer implements Player {
  final mk.Player _player;
  late final MediaKitPlayerStream _stream;
  late final MediaKitPlayerState _state;

  mkv.VideoController? _videoController;
  bool? _videoControllerHwAccel;

  Tracks _externalTracks = const Tracks();
  Track _currentTrack = const Track();
  bool _hasExplicitVideo = false;
  bool _hasExplicitAudio = false;
  bool _hasExplicitSubtitle = false;
  final _tracksStreamController = StreamController<Tracks>.broadcast();

  StreamSubscription? _mkTracksSub;
  StreamSubscription? _mkTrackSub;

  factory MediaKitPlayer({mk.MPVLogLevel logLevel = mk.MPVLogLevel.error}) {
    mk.MediaKit.ensureInitialized();
    return MediaKitPlayer._(logLevel: logLevel);
  }

  MediaKitPlayer._({mk.MPVLogLevel logLevel = mk.MPVLogLevel.error})
      : _player = mk.Player(
            configuration: mk.PlayerConfiguration(logLevel: logLevel)) {
    _stream = MediaKitPlayerStream(this);
    _state = MediaKitPlayerState(this);

    _mkTracksSub = _player.stream.tracks.listen((_) => _notifyTracks());
    _mkTrackSub = _player.stream.track.listen((_) => _notifyTracks());
  }

  static void initialize() {
    mk.MediaKit.ensureInitialized();
  }

  Tracks _getCombinedTracks() {
    final native = _mapTracks(_player.state.tracks);
    final combinedVideo = List<VideoTrack>.from(native.video);
    for (final v in _externalTracks.video) {
      if (!combinedVideo.contains(v)) {
        combinedVideo.add(v);
      }
    }
    final combinedAudio = List<AudioTrack>.from(native.audio);
    for (final a in _externalTracks.audio) {
      if (!combinedAudio.contains(a)) {
        combinedAudio.add(a);
      }
    }
    final combinedSubtitle = List<SubtitleTrack>.from(native.subtitle);
    for (final s in _externalTracks.subtitle) {
      if (!combinedSubtitle.contains(s)) {
        combinedSubtitle.add(s);
      }
    }
    return Tracks(
      video: combinedVideo,
      audio: combinedAudio,
      subtitle: combinedSubtitle,
    );
  }

  Track _getEffectiveTrack() {
    final nativeTrack = _mapTrack(_player.state.track);
    return Track(
      video: _hasExplicitVideo ? _currentTrack.video : nativeTrack.video,
      audio: _hasExplicitAudio ? _currentTrack.audio : nativeTrack.audio,
      subtitle:
          _hasExplicitSubtitle ? _currentTrack.subtitle : nativeTrack.subtitle,
    );
  }

  void _notifyTracks() {
    if (!_tracksStreamController.isClosed) {
      _tracksStreamController.add(_getCombinedTracks());
    }
  }

  @override
  PlayerStream get stream => _stream;
  @override
  PlayerState get state => _state;

  @override
  Future<void> play() => _player.play();
  @override
  Future<void> pause() => _player.pause();
  @override
  Future<void> playOrPause() => _player.playOrPause();
  @override
  Future<void> seek(Duration position) => _player.seek(position);
  @override
  Future<void> setRate(double rate) => _player.setRate(rate);
  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    _hasExplicitSubtitle = track.id != 'auto';
    _currentTrack = Track(
      video: _currentTrack.video,
      audio: _currentTrack.audio,
      subtitle: track,
    );
    _notifyTracks();

    if (track.id == 'auto') {
      await _player.setSubtitleTrack(mk.SubtitleTrack.auto());
    } else if (track.id == 'no' || track.isExternal) {
      await _player.setSubtitleTrack(mk.SubtitleTrack.no());
    } else {
      final isNative =
          _player.state.tracks.subtitle.any((s) => s.id == track.id);
      if (isNative) {
        await _player.setSubtitleTrack(
            mk.SubtitleTrack(track.id, track.title, track.language));
      } else {
        await _player.setSubtitleTrack(mk.SubtitleTrack.no());
      }
    }
  }

  @override
  Future<void> setAudioTrack(AudioTrack track) async {
    _hasExplicitAudio = track.id != 'auto';
    _currentTrack = Track(
      video: _currentTrack.video,
      audio: track,
      subtitle: _currentTrack.subtitle,
    );
    _notifyTracks();

    if (track.id == 'auto') {
      await _player.setAudioTrack(mk.AudioTrack.auto());
    } else if (track.id == 'no') {
      await _player.setAudioTrack(mk.AudioTrack.no());
    } else if (track.isExternal && track.uri != null) {
      await _player.setAudioTrack(
          mk.AudioTrack.uri(track.uri!, title: track.title, language: track.language));
    } else {
      await _player.setAudioTrack(
          mk.AudioTrack(track.id, track.title, track.language));
    }
  }

  @override
  Future<void> setVideoTrack(VideoTrack track) async {
    _hasExplicitVideo = track.id != 'auto';
    _currentTrack = Track(
      video: track,
      audio: _currentTrack.audio,
      subtitle: _currentTrack.subtitle,
    );
    _notifyTracks();

    if (track.id == 'auto') {
      await _player.setVideoTrack(mk.VideoTrack.auto());
    } else if (track.id == 'no') {
      await _player.setVideoTrack(mk.VideoTrack.no());
    } else {
      await _player.setVideoTrack(mk.VideoTrack(
        track.id,
        track.title,
        track.language,
        h: track.h,
        w: track.w,
        bitrate: track.bitrate,
      ));
    }
  }

  @override
  Future<void> open(String resource,
      {Map<String, String>? headers, bool play = true}) async {
    _currentTrack = const Track();
    _hasExplicitVideo = false;
    _hasExplicitAudio = false;
    _hasExplicitSubtitle = false;
    _externalTracks = const Tracks();
    _notifyTracks();
    await _player.open(mk.Media(resource, httpHeaders: headers), play: play);
  }

  final _videoKey = GlobalKey<mkv.VideoState>();

  @override
  bool get hasWakelock => true;

  @override
  bool get isFullscreen => _videoKey.currentState?.isFullscreen() ?? false;
  @override
  void enterFullscreen() => _videoKey.currentState?.enterFullscreen();
  @override
  void exitFullscreen() => _videoKey.currentState?.exitFullscreen();

  @override
  void setTracks(Tracks tracks) {
    _externalTracks = tracks;
    _notifyTracks();
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() async {
    await _mkTracksSub?.cancel();
    await _mkTrackSub?.cancel();
    await _tracksStreamController.close();
    await _player.dispose();
  }

  mkv.VideoController _getOrCreateVideoController(PlaybackSettings playback) {
    if (_videoController == null ||
        _videoControllerHwAccel != playback.hardwareAcceleration) {
      _videoControllerHwAccel = playback.hardwareAcceleration;
      _videoController = mkv.VideoController(
        _player,
        configuration: mkv.VideoControllerConfiguration(
          androidAttachSurfaceAfterVideoParameters: false,
          enableHardwareAcceleration: playback.hardwareAcceleration,
        ),
      );
    }
    return _videoController!;
  }

  @override
  Widget buildVideoView(
    BuildContext context, {
    required Widget Function(BuildContext) controlsBuilder,
    required PlaybackSettings playback,
    required BoxFit fit,
  }) {
    final videoController = _getOrCreateVideoController(playback);

    return mkv.Video(
      key: _videoKey,
      controller: videoController,
      fit: fit,
      subtitleViewConfiguration: const mkv.SubtitleViewConfiguration(
        visible: false,
      ),
      controls: (state) => controlsBuilder(context),
      wakelock: true,
      pauseUponEnteringBackgroundMode: true,
      resumeUponEnteringForegroundMode: true,
    );
  }
}
