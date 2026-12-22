import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class SettingsHomePage extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final VoidCallback onBack;
  final Function(SettingsOverlayPage) setPage;

  const SettingsHomePage({
    super.key,
    required this.uiController,
    required this.style,
    required this.onBack,
    required this.setPage,
  });

  Controller get controller => uiController.controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      children: [
        HqListTile(
          leading: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          title: "Settings",
          style: style,
          onTap: () => onBack(),
        ),
        const SizedBox(height: 4),
        if (uiController.providerController.providerInfo.isNotEmpty)
          HqListTile(
            title: "Provider",
            leading: const Icon(Icons.cloud, color: Colors.white, size: 20),
            style: style,
            onTap: () => setPage(SettingsOverlayPage.provider),
          ),
        if (uiController.providerController.subProviders.isNotEmpty)
          HqListTile(
            title: "Sub Provider",
            leading: const Icon(Icons.cloud, color: Colors.white, size: 20),
            style: style,
            onTap: () => setPage(SettingsOverlayPage.subProvider),
          ),
        if (uiController.providerController.srcTypes.isNotEmpty)
          HqListTile(
            title: "SrcTypes",
            leading: const Icon(Icons.source, color: Colors.white, size: 20),
            style: style,
            onTap: () => setPage(SettingsOverlayPage.srcType),
          ),
        HqListTile(
          title: "Quality",
          leading: const Icon(Icons.high_quality, color: Colors.white, size: 20),
          style: style,
          onTap: () => setPage(SettingsOverlayPage.quality),
        ),
        HqListTile(
          title: "Audio",
          leading: const Icon(Icons.audiotrack, color: Colors.white, size: 20),
          style: style,
          onTap: () => setPage(SettingsOverlayPage.audio),
        ),
        HqListTile(
          title: "Subtitle",
          leading: const Icon(Icons.subtitles, color: Colors.white, size: 20),
          style: style,
          onTap: () => setPage(SettingsOverlayPage.subtitle),
        ),
        HqListTile(
          title: "Playback Speed",
          leading: const Icon(Icons.speed, color: Colors.white, size: 20),
          style: style,
          onTap: () => setPage(SettingsOverlayPage.playback),
        ),
      ],
    );
  }
}
