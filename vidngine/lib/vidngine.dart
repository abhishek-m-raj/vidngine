library vidngine;

export 'controller.dart';
export 'models/settings.dart';
export 'models/chapter.dart';
export 'models/datasource.dart';
export 'models/streams.dart';
export 'models/track.dart';
export 'player/player.dart';
export 'other/screen_manager.dart';
export 'other/brightness.dart';
export 'other/volume.dart';
export 'other/logging.dart';
export 'utils/extentions.dart';

export 'utils/language.dart';
export 'package:vidngine_subtitles/vidngine_subtitles.dart';
export 'thumbnail/thumbnail_controller.dart';
export 'package:flutter_device_kit/flutter_device_kit.dart';


import 'dart:async';
import 'package:flutter_device_kit/flutter_device_kit.dart';
import 'player/player.dart';

typedef PlayerFactory = Player Function();

class VideoPlayerConfig {
  final PlayerFactory factory;
  final FutureOr<void> Function()? initialize;

  const VideoPlayerConfig({required this.factory, this.initialize});
}

class Video {
  static final Map<PlatformType, VideoPlayerConfig> _platformConfigs = {};
  static VideoPlayerConfig? _webConfig;

  static Future<void> initialize(Map<PlatformType, VideoPlayerConfig> configs, {VideoPlayerConfig? webConfig}) async {
    _platformConfigs.addAll(configs);
    _webConfig = webConfig;

    final config = _currentConfig;
    if (config?.initialize != null) {
      await config!.initialize!();
    }
  }

  static VideoPlayerConfig? get _currentConfig {
    if (Device.isWeb) {
      return _webConfig;
    }
    final platform = Device.value;
    return _platformConfigs[platform];
  }

  static Player createPlayer() {
    final config = _currentConfig;
    if (config == null) {
      throw StateError(
        'No video player configured for the current platform (Platform: ${Device.value}, Web: ${Device.isWeb})',
      );
    }
    return config.factory();
  }
}
