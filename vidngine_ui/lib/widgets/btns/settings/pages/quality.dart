import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'settings_page.dart';

class SettingsQualityPage extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final VoidCallback onBack;

  const SettingsQualityPage({super.key, required this.uiController, required this.style, required this.onBack});

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: controller.player.stream.tracks,
      builder: (context, snapshot) {
        final List<VideoTrack> tracks = controller.videoTracks;
        final VideoTrack currentTrack = controller.currentVideoTrack;
        final Map<int, int> heightCounts = {};
        for (final t in tracks) {
          if (t.h != null) {
            heightCounts[t.h!] = (heightCounts[t.h!] ?? 0) + 1;
          }
        }

        return SettingsBtnPage(
          onTap: onBack,
          itemCount: tracks.length,
          builder: (index) {
            final VideoTrack videoTrack = tracks[index];
            final bool isSelected = videoTrack.id == currentTrack.id ||
                (controller.datasource is MultiDatasource &&
                    videoTrack.h != null &&
                    videoTrack.h == currentTrack.h);

            final String title;
            if (videoTrack.id == 'auto') {
              title = 'Auto';
            } else if (videoTrack.h != null) {
              final bool duplicateHeight = (heightCounts[videoTrack.h!] ?? 0) > 1;
              if (duplicateHeight && videoTrack.bitrate != null && videoTrack.bitrate! > 0) {
                title = '${videoTrack.h}P (${(videoTrack.bitrate! / 1000).round()} kbps)';
              } else {
                title = '${videoTrack.h}P';
              }
            } else if (videoTrack.title != null && videoTrack.title!.isNotEmpty) {
              title = videoTrack.title!;
            } else {
              title = 'Track ${videoTrack.id}';
            }

            return HqListTile(
              title: title,
              isSelected: isSelected,
              style: style,
              onTap: () => controller.switchQuality(videoTrack),
            );
          },
        );
      },
    );
  }
}
