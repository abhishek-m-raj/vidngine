import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'settings_page.dart';

class SettingsAudioPage extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final VoidCallback onBack;

  const SettingsAudioPage({
    super.key,
    required this.uiController,
    required this.style,
    required this.onBack,
  });

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: controller.player.stream.tracks,
      builder: (context, snapshot) {
        final List<AudioTrack> tracks = controller.audioTracks;
        final AudioTrack currentAudio = controller.currentAudioTrack;

        return SettingsBtnPage(
          onTap: onBack,
          itemCount: tracks.length,
          builder: (index) {
            final AudioTrack item = tracks[index];
            final bool isSelected = item == currentAudio;
            final String? sourceLabel = (item.id == 'auto' || item.id == 'no')
                ? null
                : (item.isExternal ? 'External' : 'Embedded');

            return HqListTile(
              title: formatTrackTitle(
                id: item.id,
                title: item.title,
                language: item.language,
              ),
              subtitle: sourceLabel,
              isSelected: isSelected,
              style: style,
              onTap: () => controller.setAudioTrack(item),
            );
          },
        );
      },
    );
  }
}
