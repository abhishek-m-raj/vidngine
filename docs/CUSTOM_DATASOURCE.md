# Custom Datasources

Built-in datasources cover direct URLs, multi-quality URL maps, and local files:

- `SingleDatasource` — single network URL (MP4, HLS `.m3u8`, DASH `.mpd`, etc.)
- `MultiDatasource` — `Map<int, String>` mapping resolution heights (e.g. `1080`, `720`, `480`) to stream URLs
- `FileDatasource` — local file path

To support custom link schemes, scraped URLs (e.g., YouTube or hosters), expiring tokens, or API-backed streams without bloating the core player, extend `CustomDatasource`:

```dart
import 'package:vidngine/vidngine.dart';

class ResolvedLinkDatasource extends CustomDatasource {
  final String sourceId;

  ResolvedLinkDatasource({
    required this.sourceId,
    super.title,
    super.subtitle,
    super.tracks,
    super.headers,
  });

  @override
  Future<Datasource> resolve() async {
    // Call your scraper or API to get the real playable URL(s).
    final stream = await fetchPlayableStream(sourceId);

    return SingleDatasource(
      title: title,
      subtitle: subtitle,
      server: 'Custom',
      url: stream.url,
      headers: {...?headers, ...stream.headers},
      tracks: [...?tracks, ...stream.tracks],
    );
  }
}
```

Load it identically to any other datasource:

```dart
await controller.loadVideo(
  data: ResolvedLinkDatasource(
    sourceId: 'abc123',
    title: 'My Video',
  ),
);
```

### Multi-quality custom resolution

`resolve()` can return a `MultiDatasource` to enable resolution switching:

```dart
@override
Future<Datasource> resolve() async {
  return MultiDatasource(
    title: title,
    server: 'Custom',
    links: {
      1080: 'https://cdn.example.com/1080.mp4',
      720: 'https://cdn.example.com/720.mp4',
      480: 'https://cdn.example.com/480.mp4',
    },
    headers: headers,
    tracks: tracks,
  );
}
```

### Notes

- `CustomDatasource` chains are resolved up to a depth of 5 to avoid accidental infinite loops.
- If `resolve()` throws, `Controller.loadVideo` logs the error, clears `controller.datasource`, and rethrows so your UI can display an error state.
- Racing calls to `loadVideo` are guarded by an internal load token; only the latest request updates state.
