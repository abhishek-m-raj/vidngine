import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class _FakePlayerStream implements PlayerStream {
  final positionController = StreamController<Duration>.broadcast();
  final durationController = StreamController<Duration>.broadcast();
  final playingController = StreamController<bool>.broadcast();
  final bufferingController = StreamController<bool>.broadcast();
  final volumeController = StreamController<double>.broadcast();
  final rateController = StreamController<double>.broadcast();
  final tracksController = StreamController<Tracks>.broadcast();
  final errorController = StreamController<dynamic>.broadcast();
  final completedController = StreamController<bool>.broadcast();
  final bufferController = StreamController<Duration>.broadcast();
  final subtitleTextController = StreamController<String?>.broadcast();

  @override
  Stream<Duration> get position => positionController.stream;
  @override
  Stream<Duration> get duration => durationController.stream;
  @override
  Stream<bool> get playing => playingController.stream;
  @override
  Stream<bool> get buffering => bufferingController.stream;
  @override
  Stream<double> get volume => volumeController.stream;
  @override
  Stream<double> get rate => rateController.stream;
  @override
  Stream<Tracks> get tracks => tracksController.stream;
  @override
  Stream<dynamic> get error => errorController.stream;
  @override
  Stream<bool> get completed => completedController.stream;
  @override
  Stream<Duration> get buffer => bufferController.stream;
  @override
  Stream<String?> get subtitleText => subtitleTextController.stream;

  Future<void> close() async {
    await positionController.close();
    await durationController.close();
    await playingController.close();
    await bufferingController.close();
    await volumeController.close();
    await rateController.close();
    await tracksController.close();
    await errorController.close();
    await completedController.close();
    await bufferController.close();
    await subtitleTextController.close();
  }
}

class _FakePlayerState implements PlayerState {
  @override
  Duration position = Duration.zero;
  @override
  Duration duration = const Duration(minutes: 5);
  @override
  bool playing = false;
  @override
  bool buffering = false;
  @override
  double volume = 100;
  @override
  double rate = 1.0;
  @override
  Tracks tracks = const Tracks();
  @override
  Track track = const Track();
  @override
  Duration buffer = Duration.zero;
  @override
  String? subtitleText;
}

class _FakePlayer implements Player {
  @override
  final _FakePlayerStream stream = _FakePlayerStream();
  @override
  final _FakePlayerState state = _FakePlayerState();

  Tracks nativeTracks = const Tracks();
  Tracks externalTracks = const Tracks();
  String? lastOpenedUrl;
  bool? lastOpenedPlay;
  int playCount = 0;

  void _emitTracks() {
    final video = [...nativeTracks.video, ...externalTracks.video];
    final audio = [...nativeTracks.audio, ...externalTracks.audio];
    final subtitle = [...nativeTracks.subtitle, ...externalTracks.subtitle];
    state.tracks = Tracks(video: video, audio: audio, subtitle: subtitle);
    stream.tracksController.add(state.tracks);
  }

  @override
  Future<void> play() async {
    state.playing = true;
    playCount++;
    stream.playingController.add(true);
  }

  @override
  Future<void> pause() async {
    state.playing = false;
    stream.playingController.add(false);
  }

  @override
  Future<void> playOrPause() => state.playing ? pause() : play();

  @override
  Future<void> seek(Duration position) async {
    state.position = position;
    stream.positionController.add(position);
  }

  @override
  Future<void> setRate(double rate) async {
    state.rate = rate;
    stream.rateController.add(rate);
  }

  @override
  Future<void> setVolume(double volume) async {
    state.volume = volume;
    stream.volumeController.add(volume);
  }

  @override
  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    state.track = Track(
      video: state.track.video,
      audio: state.track.audio,
      subtitle: track,
    );
    _emitTracks();
  }

  @override
  Future<void> setAudioTrack(AudioTrack track) async {
    state.track = Track(
      video: state.track.video,
      audio: track,
      subtitle: state.track.subtitle,
    );
    _emitTracks();
  }

  @override
  Future<void> setVideoTrack(VideoTrack track) async {
    state.track = Track(
      video: track,
      audio: state.track.audio,
      subtitle: state.track.subtitle,
    );
    _emitTracks();
  }

  @override
  Future<void> open(String resource, {Map<String, String>? headers, bool play = true}) async {
    lastOpenedUrl = resource;
    lastOpenedPlay = play;
    state.playing = play;
    stream.bufferController.add(const Duration(seconds: 5));
  }

  @override
  void setTracks(Tracks tracks) {
    externalTracks = tracks;
    _emitTracks();
  }

  @override
  bool get hasWakelock => true;
  @override
  bool isFullscreen = false;
  @override
  void enterFullscreen() => isFullscreen = true;
  @override
  void exitFullscreen() => isFullscreen = false;
  @override
  Future<void> stop() => pause();
  @override
  Future<void> dispose() => stream.close();

  @override
  Widget buildVideoView(
    BuildContext context, {
    required Widget Function(BuildContext) controlsBuilder,
    required PlaybackSettings playback,
    required BoxFit fit,
  }) =>
      controlsBuilder(context);
}

class _TestCustomDatasource extends CustomDatasource {
  final Future<Datasource> Function() resolver;
  _TestCustomDatasource(this.resolver, {super.title});

  @override
  Future<Datasource> resolve() => resolver();
}

void main() {
  test('SubtitleTrack equality distinguishes embedded vs external with same title/language', () {
    const embedded = SubtitleTrack('1', 'English', 'en');
    final external = SubtitleTrack.uri('https://example.com/en.vtt', title: 'English', language: 'en');
    expect(embedded == external, isFalse);
    expect(embedded.isExternal, isFalse);
    expect(external.isExternal, isTrue);
  });

  test('parseSubtitles handles VTT positioning metadata', () {
    const vtt = '\uFEFFWEBVTT\n\n00:00:01.000 --> 00:00:03.500 align:start position:10%\nHello world\n';
    final cues = parseSubtitles(vtt);
    expect(cues, hasLength(1));
    expect(cues.first.start, const Duration(seconds: 1));
    expect(cues.first.end, const Duration(seconds: 3, milliseconds: 500));
    expect(cues.first.text, 'Hello world');
  });

  test('CustomDatasource resolves to playable source and rejects infinite recursion', () async {
    final player = _FakePlayer();
    final controller = Controller(player: player);
    addTearDown(controller.dispose);

    await controller.loadVideo(
      data: _TestCustomDatasource(
        () async => SingleDatasource(server: 'Resolved', url: 'https://example.com/real.m3u8', title: 'Demo'),
      ),
    );
    expect(player.lastOpenedUrl, 'https://example.com/real.m3u8');
    expect(controller.datasource?.title, 'Demo');

    late _TestCustomDatasource selfLoop;
    selfLoop = _TestCustomDatasource(() async => selfLoop);
    await expectLater(controller.loadVideo(data: selfLoop), throwsStateError);
  });

  test('Controller merges embedded and external subtitle/audio tracks and preserves state on quality switch', () async {
    final player = _FakePlayer()
      ..nativeTracks = const Tracks(
        subtitle: [SubtitleTrack('1', 'English', 'en')],
        audio: [AudioTrack('a1', 'Japanese', 'ja')],
      );
    final controller = Controller(player: player);
    addTearDown(controller.dispose);

    await controller.loadVideo(
      data: MultiDatasource(
        server: 'CDN',
        links: {720: 'https://example.com/720.mp4', 1080: 'https://example.com/1080.mp4'},
        tracks: [
          VidTrack(type: VidTrackType.caption, label: 'Spanish', url: 'https://example.com/es.vtt'),
          VidTrack(type: VidTrackType.audio, label: 'English Dub', url: 'https://example.com/en.m4a'),
        ],
      ),
    );

    expect(controller.videoTracks.map((t) => t.h).toList(), [1080, 720]);
    expect(controller.subtitleTracks.any((s) => !s.isExternal && s.id == '1'), isTrue);
    expect(controller.subtitleTracks.any((s) => s.isExternal && s.uri == 'https://example.com/es.vtt'), isTrue);
    expect(controller.audioTracks.any((a) => !a.isExternal && a.id == 'a1'), isTrue);
    expect(controller.audioTracks.any((a) => a.isExternal && a.uri == 'https://example.com/en.m4a'), isTrue);

    await controller.setPlaybackSpeed(1.5);
    await player.seek(const Duration(seconds: 42));
    await player.pause();
    await controller.setAudioTrack(const AudioTrack('a1', 'Japanese', 'ja'));
    await controller.switchQuality(const VideoTrack('quality_1080', '1080P', null, h: 1080));

    expect(player.lastOpenedUrl, 'https://example.com/1080.mp4');
    expect(player.lastOpenedPlay, isFalse);
    expect(player.state.playing, isFalse);
    expect(player.state.position, const Duration(seconds: 42));
    expect(player.state.rate, 1.5);
    expect(player.state.track.audio.id, 'a1');
  });

  test('Controller.currentChapter handles before-first, middle, and after-last positions', () {
    final player = _FakePlayer();
    final controller = Controller(
      player: player,
      chapters: const [
        Chapter(at: 10, name: 'Intro', isSkippable: true),
        Chapter(at: 60, name: 'Main', isSkippable: false),
      ],
    );
    addTearDown(controller.dispose);

    player.state.position = const Duration(seconds: 5);
    expect(controller.currentChapter, isNull);
    player.state.position = const Duration(seconds: 25);
    expect(controller.currentChapter?.name, 'Intro');
    player.state.position = const Duration(seconds: 90);
    expect(controller.currentChapter?.name, 'Main');
  });

  test('VideoStreams.onCompleted does not fire early within same minute', () async {
    final player = _FakePlayer()
      ..state.duration = const Duration(seconds: 119)
      ..state.position = const Duration(seconds: 61);
    final controller = Controller(player: player);
    addTearDown(controller.dispose);

    final events = <bool>[];
    final sub = controller.streams.onCompleted.listen(events.add);
    addTearDown(sub.cancel);

    player.stream.completedController.add(true);
    await Future<void>.delayed(Duration.zero);
    expect(events, [false]);

    player.state.position = const Duration(seconds: 118);
    player.stream.completedController.add(true);
    await Future<void>.delayed(Duration.zero);
    expect(events, [false, true]);
  });

  testWidgets('KeyEventsManager ignores keys while TextField is focused and supports custom shortcuts', (tester) async {
    final player = _FakePlayer();
    final controller = Controller(player: player);
    final uiController = VidUiController(controller: controller);
    final focusNode = FocusNode();
    addTearDown(() {
      focusNode.dispose();
      uiController.dispose();
      controller.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              TextField(focusNode: focusNode),
              Expanded(
                child: VideoPlayer(
                  controller: controller,
                  uiController: uiController,
                  shortcuts: VidShortcuts(
                    bindings: {
                      ...VidShortcuts.defaultBindings,
                      VidAction.playPause: [LogicalKeyboardKey.space, LogicalKeyboardKey.keyK],
                    },
                  ),
                  uiBuilder: (context, ui) => const SizedBox(),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(player.playCount, 0);

    focusNode.unfocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    expect(player.playCount, 1);
  });
}
