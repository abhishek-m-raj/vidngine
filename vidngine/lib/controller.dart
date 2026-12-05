import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_device_kit/flutter_device_kit.dart';
import 'package:http/http.dart' as http;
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

  Uint8List? get thumbnailVtt => thumbnailController.thumbnailVtt;
  String? get thumbnailVttBaseUrl => thumbnailController.thumbnailVttBaseUrl;

  void init() async {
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
    subtitleController.dispose();
    thumbnailController.dispose();
    volume.dispose();
    player.dispose();
    streams.dispose();
  }

  bool get isFullscreen => player.isFullscreen;

  Chapter? get currentChapter {
    if (chapters.isEmpty) {
      return null;
    }
    final int index = chapters.indexWhere((element) {
      return element.at >= player.state.position.inSeconds;
    });
    try {
      if (index == 0) {
        return null;
      } else if (index == chapters.length) {
        return chapters.last;
      } else {
        return chapters[index - 1];
      }
    } catch (e) {\n      return null;
    }
  }

  List<VideoTrack> get videoTracks {
    if (datasource is MultiDatasource) {
      List<VideoTrack> tracks = [];
      final List<int> keys = List.from((datasource as MultiDatasource).links.keys.toList());
      for (int i in keys) {
        tracks.add(VideoTrack((keys.indexOf(i) + 1).toString(), "", "en", h: i));
      }
      return tracks;
    }
    List<VideoTrack> tracks = List.from(player.state.tracks.video);
    tracks.removeWhere((element) => element.id == "no");
    return tracks;
  }

  VideoTrack get currentTrack {
    if (datasource is MultiDatasource) {
      return VideoTrack("0", "", "en", h: quality);
    }
    return player.state.track.video;
  }

  void setChapters(List<Chapter> chaptersData) {
    chapters = chaptersData;
  }

  void setPlaybackSpeed(double speed) async {
    await player.setRate(speed);
    playbackSpeed = speed;
  }

  void _setTracks() async {
    await thumbnailController.loadThumbnail(datasource);
    bool subtitleSet = false;

    final subtitleTracks = (datasource?.tracks ?? [])
        .where((track) => track.type == VidTrackType.caption)
        .map((track) => SubtitleTrack.uri(track.url, title: track.label, language: track.label))
        .toList();
    player.setTracks(Tracks(subtitle: subtitleTracks));

    for (VidTrack track in datasource?.tracks ?? []) {
      if (track.type == VidTrackType.caption) {
        if (track.headers != null && track.headers!.isNotEmpty) {
          try {
            final res = await http.get(Uri.parse(track.url), headers: track.headers!);
            if (res.statusCode == 200) {
              await setSubtitleTrack(SubtitleTrack.data(res.body, title: track.label, language: track.label, uri: track.url));
              subtitleSet = true;
              continue;
            }
          } catch (_) {}
        }
        await setSubtitleTrack(SubtitleTrack.uri(track.url, title: track.label, language: track.label));
        subtitleSet = true;
      }
    }
    if (datasource is MultiDatasource) {
      player.setVideoTrack(const VideoTrack('auto', 'auto', null));
    }
    if (!subtitleSet) {
      setSubtitleTrack(SubtitleTrack.auto());
    }
  }

  Future<void> loadVideo({required Datasource data, Duration? startTime}) async {
    try {
      datasource = data;
      streams.videoLoadedController.add(datasource);
      if (data is SingleDatasource) {
        log.i("loading single datasource: ${data.url} headers=${data.headers?.entries.toList()}");
        await player.open(data.url, headers: data.headers, play: Device.isWeb ? false : settings.autoPlay);
        _setTracks();
      } else if (data is MultiDatasource) {
        log.i("loading multi datasource video");
        final int? targetKey = data.links.containsKey(quality) ? quality : (data.links.isNotEmpty ? data.links.keys.first : null);
        if (targetKey != null && data.links[targetKey] != null) {
          quality = targetKey;
          await player.open(
            data.links[targetKey]!,
            headers: data.headers,
            play: Device.isWeb ? false : settings.autoPlay,
          );
        }
        _setTracks();
      } else if (data is FileDatasource) {
        await player.open(data.path, play: settings.autoPlay);
      }
      await player.stream.buffer.first.timeout(const Duration(seconds: 2), onTimeout: () => Duration.zero);
      if (startTime != null) {
        await player.seek(startTime);
      }
      if (Device.isWeb && settings.autoPlay) {
        await player.play();
      }
    } catch (e) {
      datasource = null;
      log.e(e);
    }
  }

  Future<void> switchQuality(VideoTrack track) async {
    if (datasource is MultiDatasource) {
      quality = track.h;
      final MultiDatasource multi = datasource as MultiDatasource;
      final String? linkToPlay = multi.links[quality] ?? (multi.links.isNotEmpty ? multi.links.values.first : null);
      if (linkToPlay != null) {
        final startTime = player.state.position;
        await player.open(
          linkToPlay,
          headers: datasource?.headers,
          play: Device.isWeb ? false : true,
        );
        await player.stream.buffer.first.timeout(const Duration(seconds: 2), onTimeout: () => Duration.zero);
        await player.seek(startTime);
        if (Device.isWeb) {
          await player.play();
        }
      }
    } else {
      quality = track.h;
      player.setVideoTrack(track);
    }
  }

  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    await player.setSubtitleTrack(track);
    await subtitleController.setSubtitleTrack(track, headers: datasource?.headers, positionStream: player.stream.position);
  }
}
