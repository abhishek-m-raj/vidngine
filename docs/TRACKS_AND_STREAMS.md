# Tracks, Quality & Streams

`Controller` exposes unified lists for video quality, audio tracks, and subtitles across embedded (e.g. HLS `.m3u8`, MKV) and external sources.

## Unified Subtitles (Embedded + External)

Both embedded tracks from the player backend and external tracks from `Datasource.tracks` or `addSubtitleTrack()` appear in the same list:

```dart
// List all available subtitles: Auto, Off, embedded, and external.
final List<SubtitleTrack> subs = controller.subtitleTracks;

// Add an external subtitle at runtime and keep it in the list.
await controller.addSubtitleTrack(
  SubtitleTrack.uri(
    'https://example.com/es.vtt',
    title: 'Spanish',
    language: 'es',
  ),
  select: true,
);

// Or add raw SRT/VTT content (e.g. from a local file).
await controller.addSubtitleTrack(
  SubtitleTrack.data(
    vttText,
    title: 'Local EN',
    language: 'en',
    uri: localPath,
  ),
  select: true,
);

// Switch to any track (embedded, external, Auto, or Off).
await controller.setSubtitleTrack(subs.first);
```

- When an external subtitle is selected on `MediaKitPlayer`, native subtitle rendering is turned off so internal and external captions never overlap.
- In the default settings UI (`SettingsSubtitlePage`), tracks show an `External` or `Embedded` label.

## Audio Tracks

```dart
// List available audio tracks (Auto + embedded + external).
final List<AudioTrack> audio = controller.audioTracks;

// Add an external audio stream.
await controller.addAudioTrack(
  AudioTrack.uri(
    'https://example.com/ja.m4a',
    title: 'Japanese',
    language: 'ja',
  ),
);

// Switch audio track.
await controller.setAudioTrack(audio.last);
```

External audio tracks can also be attached directly via `Datasource.tracks` with `VidTrackType.audio`.

> Note: Track switching for embedded HLS/DASH/MKV streams is supported on `MediaKitPlayer`. `OfficialPlayer` tracks selected state cleanly without native track switching because `video_player` does not expose track APIs.

## Video Quality & Multiple Streams

### Option 1: `MultiDatasource` (separate URL per quality)

```dart
await controller.loadVideo(
  data: MultiDatasource(
    server: 'CDN',
    links: {
      1080: 'https://example.com/1080p.mp4',
      720: 'https://example.com/720p.mp4',
      480: 'https://example.com/480p.mp4',
    },
  ),
);
```

When switching quality on a `MultiDatasource`, `Controller.switchQuality` preserves:
- playback position
- play/pause state
- playback speed
- selected audio track
- selected subtitle track (including external subtitles)

### Option 2: Adaptive streams (HLS `.m3u8`, MKV)

For `SingleDatasource` streams with multiple video tracks, `controller.videoTracks` returns the backend's video tracks (excluding `no`). If multiple streams share the same height, the settings UI appends bitrate in kbps.

```dart
final tracks = controller.videoTracks;
await controller.switchQuality(tracks.first);
```
