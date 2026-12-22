import 'package:flutter/material.dart';
import 'package:locale_names/locale_names.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

/// Shared display label formatter for subtitle and audio tracks.
String formatTrackTitle({required String id, String? title, String? language}) {
  if (id == 'no') return 'Off';
  if (id == 'auto') return 'Auto';
  if (language != null && language.validateLangCode) {
    final langKey = language.iso6391LangKey;
    if (langKey != null) {
      try {
        return Locale.fromSubtags(languageCode: langKey).defaultDisplayLanguage;
      } catch (_) {}
    }
  }
  if (title != null && title.isNotEmpty) return title;
  if (language != null && language.isNotEmpty) return language;
  return id;
}

class SettingsBtnPage extends StatelessWidget {
  final Function() onTap;
  final int itemCount;
  final EdgeInsets? padding;
  final Function(int) builder;
  final VidStyle style;

  const SettingsBtnPage({
    super.key,
    required this.onTap,
    required this.itemCount,
    this.padding,
    required this.builder,
    this.style = const VidStyle(),
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HqListTile(
          leading: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          title: "Back",
          style: style,
          onTap: onTap,
        ),
        const SizedBox(height: 4),
        Expanded(
          child: ListView(padding: padding, children: List.generate(itemCount, (index) => builder(index))),
        ),
      ],
    );
  }
}
