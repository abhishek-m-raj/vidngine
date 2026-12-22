import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'pages/audio.dart';
import 'pages/home.dart';
import 'pages/playback.dart';
import 'pages/provider.dart';
import 'pages/quality.dart';
import 'pages/source_type.dart';
import 'pages/sub_provider.dart';
import 'pages/subtitle.dart';

class SettingsOverlay extends StatefulWidget {
  final VidUiController uiController;
  final VidStyle style;

  const SettingsOverlay({super.key, required this.uiController, required this.style});

  Controller get controller => uiController.controller;

  @override
  State<SettingsOverlay> createState() => SettingsOverlayState();
}

class SettingsOverlayState extends State<SettingsOverlay> {
  Widget getWidget() {
    final page = (widget.uiController.settingsOverlayController).page;
    switch (page) {
      case SettingsOverlayPage.quality:
        return SettingsQualityPage(
          uiController: widget.uiController,
          style: widget.style,
          onBack: () {
            (widget.uiController.settingsOverlayController).setPage(SettingsOverlayPage.home);
          },
        );
      case SettingsOverlayPage.playback:
        return SettingsPlaybackPage(
          uiController: widget.uiController,
          style: widget.style,
          onBack: () {
            (widget.uiController.settingsOverlayController).setPage(SettingsOverlayPage.home);
          },
        );
      case SettingsOverlayPage.audio:
        return SettingsAudioPage(
          uiController: widget.uiController,
          style: widget.style,
          onBack: () {
            widget.uiController.settingsOverlayController.setPage(SettingsOverlayPage.home);
          },
        );
      case SettingsOverlayPage.subtitle:
        return SettingsSubtitlePage(
          uiController: widget.uiController,
          style: widget.style,
          onBack: () {
            (widget.uiController.settingsOverlayController).setPage(SettingsOverlayPage.home);
          },
        );
      case SettingsOverlayPage.provider:
        return SettingsProviderPage(
          uiController: widget.uiController,
          style: widget.style,
          onBack: () {
            (widget.uiController.settingsOverlayController).setPage(SettingsOverlayPage.home);
          },
        );
      case SettingsOverlayPage.subProvider:
        return SettingsSubProviderPage(
          uiController: widget.uiController,
          style: widget.style,
          onBack: () {
            (widget.uiController.settingsOverlayController).setPage(SettingsOverlayPage.home);
          },
        );
      case SettingsOverlayPage.srcType:
        return SettingsSrcTypePage(
          uiController: widget.uiController,
          style: widget.style,
          onBack: () {
            (widget.uiController.settingsOverlayController).setPage(SettingsOverlayPage.home);
          },
        );
      default:
        return SettingsHomePage(
          uiController: widget.uiController,
          style: widget.style,
          onBack: () {
            widget.uiController.settingsOverlayController.toggle();
            if (Device.isTv) {
              widget.uiController.playBtnFocusNode.requestFocus();
            }
          },
          setPage: (pg) {
            (widget.uiController.settingsOverlayController).setPage(pg);
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.uiController.settingsOverlayController,
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final bool isOpen = widget.uiController.settingsOverlayController.isOpen;
            final double panelWidth = ResponsiveValue(
              screenWidth: constraints.maxWidth,
              mobile: constraints.maxWidth / 2,
              tablet: constraints.maxWidth / 3,
              desktop: constraints.maxWidth / 4,
            ).value();

            return IgnorePointer(
              ignoring: !isOpen,
              child: Stack(
                children: [
                  AnimatedPositioned(
                    top: 0,
                    bottom: 0,
                    right: !isOpen ? -panelWidth : 0,
                    curve: Curves.easeInOut,
                    duration: const Duration(milliseconds: 200),
                    child: SizedBox(
                      width: panelWidth,
                      child: Material(
                        color: const Color(0xFF1E1B2E),
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(5), bottomLeft: Radius.circular(5)),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: FocusTraversalGroup(
                              descendantsAreTraversable: isOpen,
                              descendantsAreFocusable: isOpen,
                              child: getWidget(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

enum SettingsOverlayPage { home, quality, audio, playback, subtitle, provider, subProvider, srcType }

class SettingsOverlayController extends OverlayController {
  SettingsOverlayPage page = SettingsOverlayPage.home;

  void setPage(SettingsOverlayPage pg) {
    page = pg;
    notifyListeners();
  }
}
