import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../subtitle_track.dart';
import 'subtitle_cue.dart';

class SubtitleController {
  final _packageSubtitleStreamController = StreamController<String?>.broadcast();
  Stream<String?> get packageSubtitleStream => _packageSubtitleStreamController.stream;

  List<SubtitleCue> _packageSubtitleCues = [];
  StreamSubscription? _posSub;
  int _loadToken = 0;
  String? _lastText;
  bool _disposed = false;

  SubtitleController();

  void _emit(String? text) {
    if (_disposed || _lastText == text) return;
    _lastText = text;
    _packageSubtitleStreamController.add(text);
  }

  Future<void> setSubtitleTrack(SubtitleTrack track, {Map<String, String>? headers, required Stream<Duration> positionStream}) async {
    await updatePackageSubtitle(track, headers: headers, positionStream: positionStream);
  }

  Future<void> updatePackageSubtitle(SubtitleTrack track, {Map<String, String>? headers, required Stream<Duration> positionStream}) async {
    final int token = ++_loadToken;
    await _posSub?.cancel();
    _posSub = null;
    _packageSubtitleCues.clear();
    _emit(null);

    if (track.id == 'no' || track.id == 'auto' || !track.isExternal) {
      return;
    }

    String? content = track.data;
    if (content == null && track.uri != null) {
      try {
        final res = await http.get(Uri.parse(track.uri!), headers: headers);
        if (res.statusCode == 200) {
          content = utf8.decode(res.bodyBytes, allowMalformed: true);
        } else {
          debugPrint('[SubtitleController] Failed to download subtitle (HTTP ${res.statusCode}): ${track.uri}');
        }
      } catch (e) {
        debugPrint('[SubtitleController] Failed to download package subtitle: $e');
      }
    }

    if (token != _loadToken || _disposed) return;

    if (content != null) {
      _packageSubtitleCues = parseSubtitles(content)
        ..sort((a, b) => a.start.compareTo(b.start));

      _posSub = positionStream.listen((pos) {
        final active = <String>[];
        for (final cue in _packageSubtitleCues) {
          if (pos < cue.start) break;
          if (pos <= cue.end && cue.text.isNotEmpty) {
            active.add(cue.text);
          }
        }
        _emit(active.isEmpty ? null : active.join('\n'));
      });
    }
  }

  void dispose() {
    _disposed = true;
    _loadToken++;
    _posSub?.cancel();
    _packageSubtitleStreamController.close();
  }
}
