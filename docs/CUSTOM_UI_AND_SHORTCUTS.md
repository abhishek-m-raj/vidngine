# Custom UI & Shortcuts

## 1. Build a Fully Custom UI

Pass `uiBuilder` to `VideoPlayer` to reuse the managed `VidUiController`, `KeyEventsManager`, wakelock, fit cycling, brightness reset, and fullscreen handling without re-implementing state:

```dart
VideoPlayer(
  controller: controller,
  uiBuilder: (context, ui) {
    return Stack(
      children: [
        Center(child: PauseBtn(uiController: ui, style: const VidStyle())),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: SeekBar(uiController: ui, style: const VidStyle()),
        ),
      ],
    );
  },
)
```

All default building blocks (`EventsListener`, `TopControlsOverlay`, `BottomControlsOverlay`, `MiddleControlsOverlay`, `SettingsOverlay`, `SeekBar`, `TimeLabel`, `PauseBtn`, `MuteBtn`, `FullScreenBtn`, `FitBtn`, `SkipBtn`, `VideoSubtitleView`, etc.) are exported from `package:vidngine_ui/vidngine_ui.dart`.

## 2. Override Individual Slots in `VideoUI`

To customize only part of the default player UI:

```dart
VideoUI(
  uiController: uiController,
  topControlsBuilder: (context) => MyCustomTopBar(ui: uiController),
  subtitleBuilder: (context, text) => MySubtitleWidget(text: text),
  loadingBuilder: (context) => const Center(child: CircularProgressIndicator()),
)
```

Available slot builders on `VideoUI`:
- `topControlsBuilder`
- `middleControlsBuilder`
- `bottomControlsBuilder`
- `loadingBuilder`
- `subtitleBuilder`
- `settingsBuilder`

## 3. Customize Keyboard & TV Shortcuts

Pass `VidShortcuts` to `VideoPlayer`:

```dart
VideoPlayer(
  controller: controller,
  shortcuts: VidShortcuts(
    volumeStep: 10,
    bindings: {
      ...VidShortcuts.defaultBindings,
      VidAction.playPause: [LogicalKeyboardKey.space, LogicalKeyboardKey.keyK],
      VidAction.seekBackward: [LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.keyJ],
      VidAction.seekForward: [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.keyL],
    },
    customHandler: (event, ui) {
      if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.keyN) {
        playNextEpisode();
        return true; // handled
      }
      return false;
    },
  ),
)
```

To disable shortcuts completely:

```dart
VideoPlayer(
  controller: controller,
  shortcuts: const VidShortcuts.disabled(),
)
```

### Default Desktop Shortcuts

| Action | Key |
| --- | --- |
| Play / Pause | `Space` |
| Fast Forward (hold) | `P` |
| Mute | `M` |
| Skip Chapter | `S` |
| Toggle Fullscreen | `F` |
| Exit Fullscreen / Close Settings | `Escape` |
| Seek Backward / Forward | `Arrow Left` / `Arrow Right` |
| Volume Up / Down | `Arrow Up` / `Arrow Down` |

### Default TV Controls

- While controls are hidden: `Arrow Up`/`Down` show controls, `Arrow Left`/`Right` seek, short `Select`/`Enter` shows controls, holding `Select`/`Enter` fast-forwards.
- While controls are visible: directional keys move focus normally and reset the auto-hide timer.
- While the `SeekBar` frame strip is open: `SeekBar` handles arrow/select/escape events exclusively.

### Text Input & Modifier Safety

- Shortcuts are automatically ignored whenever any `EditableText` (`TextField`, `TextFormField`, `SearchBar`, etc.) has focus.
- Shortcuts are ignored when `Ctrl`, `Meta`, or `Alt` is held so browser/OS/app shortcuts continue to work.
- While the settings panel is open, playback shortcuts are paused and only `Escape` closes the panel.
