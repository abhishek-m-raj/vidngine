import 'dart:async';
import 'package:vidngine/controller.dart';
import 'package:vidngine/models/datasource.dart';
import '../other/logging.dart';

class VideoStreams {
  final Controller controller;
  final StreamController<bool> _completedController = StreamController.broadcast();
  final StreamController<Datasource?> videoLoadedController = StreamController.broadcast();

  late List<StreamSubscription> subs;

  VideoStreams({required this.controller}) {
    init();
  }

  void init() {
    subs = [
      controller.player.stream.completed.listen((completed) {
        final duration = controller.player.state.duration;
        final position = controller.player.state.position;
        final bool isVidLoaded = duration.inSeconds > 1;
        final bool isAtEnd = position + const Duration(seconds: 2) >= duration;
        final bool isNotBuffering = !controller.player.state.buffering;
        if (completed && isVidLoaded && isAtEnd && isNotBuffering) {
          log.i("Video finished");
          _completedController.add(true);
        } else {
          _completedController.add(false);
        }
      }),
    ];
  }

  void dispose() {
    for (final i in subs) {
      i.cancel();
    }
    _completedController.close();
    videoLoadedController.close();
  }

  Stream<bool> get onCompleted => _completedController.stream;
  Stream<Datasource?> get onVideoLoaded => videoLoadedController.stream;
}
