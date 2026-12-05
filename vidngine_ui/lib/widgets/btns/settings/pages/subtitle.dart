import 'package:flutter/material.dart';
import 'package:locale_names/locale_names.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'settings_page.dart';

class SettingsSubtitlePage extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final VoidCallback onBack;

  const SettingsSubtitlePage({super.key, required this.uiController, required this.style, required this.onBack});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: controller.player.stream.tracks,
      builder: (context, snapshot) {
        final List<SubtitleTrack> tracks = snapshot.data?.subtitle ?? controller.player.state.tracks.subtitle;
        final SubtitleTrack currentSub = controller.player.state.track.subtitle;

        return SettingsBtnPage(
          onTap: () => onBack(),
          itemCount: tracks.length,
          builder: (index) {
            final SubtitleTrack item = tracks[index];
            final bool isSelected = (item == currentSub);

            String title;
            if (item.id == 'no') {
              title = 'Off';
            } else if (item.id == 'auto') {
              title = 'Auto';
            } else if (item.language != null && item.language!.validateLangCode) {
              final langKey = item.language!.iso6391LangKey;
              String? displayLang;
              if (langKey != null) {
                try {
                  displayLang = Locale.fromSubtags(languageCode: langKey).defaultDisplayLanguage;
                } catch (_) {}
              }
              title = displayLang ?? item.title ?? item.id;
            } else {
              title = item.title ?? item.id;
            }

            return HqListTile(
              title: title,
              isSelected: isSelected,
              style: style,
              onTap: () {
                controller.setSubtitleTrack(item);
              },
            );
          },
        );
      },
    );
  }
}
