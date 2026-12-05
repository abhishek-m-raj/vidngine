import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../subtitle_track.dart';
import 'subtitle_cue.dart';

class SubtitleController {
  final _packageSubtitleStreamController = StreamController<String?>.broadcast();
  Stream<String?> get packageSubtitleStream => _packageSubtitleStreamController.stream;

  List<SubtitleCue> _packageSubtitleCues = [];
  StreamSubscription? _posSub;

  SubtitleController();

  Future<void> setSubtitleTrack(SubtitleTrack track, {Map<String, String>? headers, required Stream<Duration> positionStream}) async {
    await updatePackageSubtitle(track, headers: headers, positionStream: positionStream);
  }

  Future<void> updatePackageSubtitle(SubtitleTrack track, {Map<String, String>? headers, required Stream<Duration> positionStream}) async {
    _posSub?.cancel();
    _packageSubtitleCues.clear();
    _packageSubtitleStreamController.add(null);

    if (track.id == 'no' || track.id == 'auto') {
      return;
    }

    String? content = track.data;
    if (content == null && track.uri != null) {
      try {
        final res = await http.get(Uri.parse(track.uri!), headers: headers);
        if (res.statusCode == 200) {
          content = res.body;
        }
      } catch (e) {
        debugPrint('[SubtitleController] Failed to download package subtitle: $e');
      }
    }

    if (content != null) {
      _packageSubtitleCues = parseSubtitles(content);
      _packageSubtitleCues.sort((a, b) => a.start.compareTo(b.start));

      _posSub = positionStream.listen((pos) {
        String? activeText;
        for (final cue in _packageSubtitleCues) {
          if (pos >= cue.start && pos <= cue.end) {
            activeText = cue.text;
            break;
          }
        }
        _packageSubtitleStreamController.add(activeText);
      });
    }
  }

  void dispose() {
    _posSub?.cancel();
    _packageSubtitleStreamController.close();
  }
}
