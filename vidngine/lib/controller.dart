import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_device_kit/flutter_device_kit.dart';
import 'package:vidngine/player/player.dart';
import 'package:vidngine/models/chapter.dart';
import 'package:vidngine/models/datasource.dart';
import 'package:vidngine/models/streams.dart';
import 'package:vidngine/models/settings.dart';
import 'package:vidngine/models/track.dart';
import 'package:vidngine/other/brightness.dart';
import 'package:vidngine/other/volume.dart';
import 'package:vidngine_subtitles/vidngine_subtitles.dart';
import 'package:vidngine/thumbnail/thumbnail_controller.dart';
import 'other/logging.dart';

class Controller {
  final Player player;
  VideoSettings settings;
  List<Chapter> chapters;
  int? quality;

  late final SubtitleController subtitleController;
  late final ThumbnailController thumbnailController;
  Stream<String?> get packageSubtitleStream => subtitleController.packageSubtitleStream;

  Controller({required this.player, this.settings = const VideoSettings(), this.chapters = const [], this.quality}) {
    init();
  }

  late double playbackSpeed;
  late final VideoStreams streams;
  late final VidScreenBrightness brightness;
  late final VidVolume volume;
  Datasource? datasource;

  final List<SubtitleTrack> _externalSubtitles = [];
  final List<AudioTrack> _externalAudioTracks = [];
  int _loadToken = 0;
  bool _disposed = false;

  Uint8List? get thumbnailVtt => thumbnailController.thumbnailVtt;
  String? get thumbnailVttBaseUrl => thumbnailController.thumbnailVttBaseUrl;

  void init() {
    playbackSpeed = 1.0;
    brightness = VidScreenBrightness();
    volume = VidVolume(player);
    subtitleController = SubtitleController();
    thumbnailController = ThumbnailController();
    streams = VideoStreams(controller: this);
  }

  void setSettings(VideoSettings data) {
    settings = data;
  }

  void dispose() {
    _disposed = true;
    _loadToken++;
    subtitleController.dispose();
    thumbnailController.dispose();
    volume.dispose();
    brightness.dispose();
    player.dispose();
    streams.dispose();
  }

  bool get isFullscreen => player.isFullscreen;

  Chapter? get currentChapter {
    if (chapters.isEmpty) {
      return null;
    }
    final int pos = player.state.position.inSeconds;
    final int index = chapters.indexWhere((element) => element.at > pos);
    if (index == 0) {
      return null;
    }
    if (index == -1) {
      return chapters.last;
    }
    return chapters[index - 1];
  }

  List<VideoTrack> get videoTracks {
    final ds = datasource;
    if (ds is MultiDatasource) {
      final List<int> keys = ds.links.keys.toList()..sort((a, b) => b.compareTo(a));
      return keys
          .map((h) => VideoTrack('quality_$h', '${h}P', null, h: h))
          .toList();
    }
    final List<VideoTrack> tracks = List.from(player.state.tracks.video);
    tracks.removeWhere((element) => element.id == 'no');
    return tracks;
  }

  VideoTrack get currentVideoTrack {
    final ds = datasource;
    if (ds is MultiDatasource) {
      final int? q = quality;
      if (q != null) {
        return VideoTrack('quality_$q', '${q}P', null, h: q);
      }
      return VideoTrack.auto();
    }
    return player.state.track.video;
  }

  /// Backward-compatible alias for [currentVideoTrack].
  VideoTrack get currentTrack => currentVideoTrack;

  /// Unified subtitle list containing `auto`, `no`, embedded tracks, and
  /// external tracks added via [Datasource.tracks] or [addSubtitleTrack].
  List<SubtitleTrack> get subtitleTracks {
    final result = <SubtitleTrack>[];
    void addUnique(SubtitleTrack track) {
      if (!result.contains(track)) {
        result.add(track);
      }
    }

    addUnique(SubtitleTrack.auto());
    addUnique(SubtitleTrack.no());
    for (final track in player.state.tracks.subtitle) {
      addUnique(track);
    }
    for (final track in _externalSubtitles) {
      addUnique(track);
    }
    return result;
  }

  SubtitleTrack get currentSubtitleTrack => player.state.track.subtitle;

  /// Audio tracks available for the active media (embedded + external).
  List<AudioTrack> get audioTracks {
    final result = <AudioTrack>[];
    void addUnique(AudioTrack track) {
      if (!result.contains(track)) {
        result.add(track);
      }
    }

    addUnique(AudioTrack.auto());
    for (final track in player.state.tracks.audio) {
      addUnique(track);
    }
    for (final track in _externalAudioTracks) {
      addUnique(track);
    }
    return result;
  }

  AudioTrack get currentAudioTrack => player.state.track.audio;

  void setChapters(List<Chapter> chaptersData) {
    chapters = chaptersData;
  }

  Future<void> setPlaybackSpeed(double speed) async {
    await player.setRate(speed);
    playbackSpeed = speed;
  }

  void _syncExternalTracks() {
    player.setTracks(Tracks(
      subtitle: List.unmodifiable(_externalSubtitles),
      audio: List.unmodifiable(_externalAudioTracks),
    ));
  }

  Future<void> _setTracks(int token) async {
    await thumbnailController.loadThumbnail(datasource);
    if (token != _loadToken || _disposed) return;

    _externalSubtitles.clear();
    _externalAudioTracks.clear();

    for (final track in datasource?.tracks ?? const <VidTrack>[]) {
      if (track.type == VidTrackType.caption) {
        _externalSubtitles.add(
          SubtitleTrack.uri(track.url, title: track.label, language: track.label),
        );
      } else if (track.type == VidTrackType.audio) {
        _externalAudioTracks.add(
          AudioTrack.uri(track.url, title: track.label, language: track.label),
        );
      }
    }

    _syncExternalTracks();

    if (token != _loadToken || _disposed) return;
    if (_externalSubtitles.isNotEmpty) {
      await setSubtitleTrack(_externalSubtitles.first);
    } else {
      await setSubtitleTrack(SubtitleTrack.auto());
    }
  }

  Future<Datasource> _resolveDatasource(Datasource data) async {
    Datasource resolved = data;
    int depth = 0;
    while (resolved is CustomDatasource) {
      if (++depth > 5) {
        throw StateError('CustomDatasource resolution exceeded max depth (5).');
      }
      resolved = await resolved.resolve();
    }
    return resolved;
  }

  Future<void> loadVideo({required Datasource data, Duration? startTime}) async {
    final int token = ++_loadToken;
    try {
      final resolved = await _resolveDatasource(data);
      if (token != _loadToken || _disposed) return;

      datasource = resolved;
      _externalSubtitles.clear();
      _externalAudioTracks.clear();
      streams.videoLoadedController.add(datasource);

      final bool autoPlay = Device.isWeb ? false : settings.autoPlay;
      if (resolved is SingleDatasource) {
        log.i("loading single datasource: ${resolved.url}");
        await player.open(resolved.url, headers: resolved.headers, play: autoPlay);
      } else if (resolved is MultiDatasource) {
        log.i("loading multi datasource video");
        final int? targetKey = resolved.links.containsKey(quality)
            ? quality
            : (resolved.links.isNotEmpty ? resolved.links.keys.first : null);
        if (targetKey != null && resolved.links[targetKey] != null) {
          quality = targetKey;
          await player.open(
            resolved.links[targetKey]!,
            headers: resolved.headers,
            play: autoPlay,
          );
        }
      } else if (resolved is FileDatasource) {
        await player.open(resolved.path, play: settings.autoPlay);
      }

      if (token != _loadToken || _disposed) return;
      await _setTracks(token);

      await player.stream.buffer.first.timeout(const Duration(seconds: 2), onTimeout: () => Duration.zero);
      if (token != _loadToken || _disposed) return;

      if (startTime != null) {
        await player.seek(startTime);
      }
      if (Device.isWeb && settings.autoPlay) {
        await player.play();
      }
    } catch (e) {
      if (token == _loadToken) {
        datasource = null;
      }
      log.e(e);
      rethrow;
    }
  }

  Future<void> switchQuality(VideoTrack track) async {
    final ds = datasource;
    if (ds is MultiDatasource) {
      final int? targetKey = track.h ?? int.tryParse(track.id.replaceFirst('quality_', ''));
      final String? linkToPlay = (targetKey != null ? ds.links[targetKey] : null) ??
          (ds.links.isNotEmpty ? ds.links.values.first : null);
      if (linkToPlay == null) return;

      final int token = ++_loadToken;
      final Duration startTime = player.state.position;
      final bool wasPlaying = player.state.playing;
      final double currentRate = playbackSpeed;
      final SubtitleTrack currentSub = currentSubtitleTrack;
      final AudioTrack currentAudio = currentAudioTrack;
      quality = targetKey ?? ds.links.keys.first;

      await player.open(
        linkToPlay,
        headers: ds.headers,
        play: false,
      );
      if (token != _loadToken || _disposed) return;

      _syncExternalTracks();
      await player.stream.buffer.first.timeout(const Duration(seconds: 3), onTimeout: () => Duration.zero);
      if (token != _loadToken || _disposed) return;

      if (startTime > Duration.zero) {
        await player.seek(startTime);
      }
      if (currentRate != 1.0) {
        await player.setRate(currentRate);
      }
      if (currentAudio.id != 'auto') {
        await setAudioTrack(currentAudio);
      }
      if (currentSub.id != 'auto') {
        await setSubtitleTrack(currentSub);
      }
      if (wasPlaying) {
        await player.play();
      }
    } else {
      quality = track.h;
      await player.setVideoTrack(track);
    }
  }

  Future<void> addSubtitleTrack(SubtitleTrack track, {bool select = false}) async {
    if (track.isExternal && !_externalSubtitles.contains(track)) {
      _externalSubtitles.add(track);
      _syncExternalTracks();
    }
    if (select) {
      await setSubtitleTrack(track);
    }
  }

  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    if (track.isExternal && !_externalSubtitles.contains(track)) {
      _externalSubtitles.add(track);
      _syncExternalTracks();
    }
    await player.setSubtitleTrack(track);
    if (track.isExternal) {
      await subtitleController.setSubtitleTrack(
        track,
        headers: _headersForSubtitle(track),
        positionStream: player.stream.position,
      );
    } else {
      await subtitleController.setSubtitleTrack(
        SubtitleTrack.no(),
        positionStream: player.stream.position,
      );
    }
  }

  Map<String, String>? _headersForSubtitle(SubtitleTrack track) {
    final dsTracks = datasource?.tracks;
    if (dsTracks != null && track.uri != null) {
      for (final t in dsTracks) {
        if (t.type == VidTrackType.caption && t.url == track.uri && t.headers != null) {
          return t.headers;
        }
      }
    }
    return datasource?.headers;
  }

  Future<void> addAudioTrack(AudioTrack track, {bool select = false}) async {
    if (track.isExternal && !_externalAudioTracks.contains(track)) {
      _externalAudioTracks.add(track);
      _syncExternalTracks();
    }
    if (select) {
      await setAudioTrack(track);
    }
  }

  Future<void> setAudioTrack(AudioTrack track) async {
    if (track.isExternal && !_externalAudioTracks.contains(track)) {
      _externalAudioTracks.add(track);
      _syncExternalTracks();
    }
    await player.setAudioTrack(track);
  }
}
