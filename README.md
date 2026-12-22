# vidngine

Modular, backend-agnostic Flutter video player engine and customizable UI.

## Packages

| Package | Role |
| --- | --- |
| `vidngine` | Core `Controller`, `Player` contract, `Datasource` models, tracks, chapters, brightness/volume, thumbnails |
| `vidngine_media_kit` | `MediaKitPlayer` backend (`media_kit` / mpv) — desktop & multi-track streams (video, audio, subtitle) |
| `vidngine_official` | `OfficialPlayer` backend (`video_player`) — Android, iOS, Web |
| `vidngine_subtitles` | Web-safe subtitle parser (SRT/VTT), `SubtitleController`, and styled `VideoSubtitleView` |
| `vidngine_ui` | Ready-to-use `VideoPlayer`, `VideoUI`, settings overlay, seek bar, gestures, and `VidShortcuts` |

## Quick Start

1. Register backends once at startup:

```dart
import 'package:vidngine_ui/vidngine_ui.dart';
import 'package:vidngine_official/vidngine_official.dart';
import 'package:vidngine_media_kit/vidngine_media_kit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Video.initialize(
    {
      PlatformType.android: VideoPlayerConfig(factory: () => OfficialPlayer()),
      PlatformType.iOS: VideoPlayerConfig(factory: () => OfficialPlayer()),
      PlatformType.macOS: VideoPlayerConfig(
        factory: () => MediaKitPlayer(),
        initialize: () async => MediaKitPlayer.initialize(),
      ),
      PlatformType.windows: VideoPlayerConfig(
        factory: () => MediaKitPlayer(),
        initialize: () async => MediaKitPlayer.initialize(),
      ),
      PlatformType.linux: VideoPlayerConfig(
        factory: () => MediaKitPlayer(),
        initialize: () async => MediaKitPlayer.initialize(),
      ),
    },
    webConfig: VideoPlayerConfig(factory: () => OfficialPlayer()),
  );

  runApp(const MyApp());
}
```

2. Create a `Controller` and load media:

```dart
final player = Video.createPlayer();
final controller = Controller(player: player);

await controller.loadVideo(
  data: SingleDatasource(
    title: 'Sample Video',
    server: 'CDN',
    url: 'https://example.com/video.m3u8',
    tracks: [
      VidTrack(
        type: VidTrackType.caption,
        label: 'English',
        url: 'https://example.com/en.vtt',
      ),
    ],
  ),
);
```

3. Render the player:

```dart
VideoPlayer(
  controller: controller,
  style: const VidStyle(playerMode: VidPlayerMode.desktop),
)
```

4. Dispose when done:

```dart
controller.dispose();
```

## Documentation

- [Custom Datasources](docs/CUSTOM_DATASOURCE.md) — extend `CustomDatasource` for scraped links, signed URLs, or custom providers
- [Tracks, Quality & Streams](docs/TRACKS_AND_STREAMS.md) — unified subtitles (embedded + external), audio tracks, and quality switching
- [Custom UI & Shortcuts](docs/CUSTOM_UI_AND_SHORTCUTS.md) — build custom player UIs with `uiBuilder` or slot overrides and customize keyboard/TV shortcuts

## Example App

```bash
cd example
flutter run -d linux   # or android / ios / macos / windows / chrome
```

> Linux note: building with `vidngine_media_kit` requires system `mpv`, `libepoxy`, and `alsa-lib` development packages.
