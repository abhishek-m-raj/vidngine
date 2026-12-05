import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../subtitle_settings.dart';
import '../utils/hex_color.dart';

class VideoSubtitleView extends StatelessWidget {
  final String? text;
  final SubtitleSettings settings;

  const VideoSubtitleView({super.key, this.text, required this.settings});

  TextStyle _applyFont(TextStyle baseStyle) {
    if (settings.font == SubtitleFont.googleFont) {
      try {
        return GoogleFonts.getFont(settings.googleFontName, textStyle: baseStyle);
      } catch (_) {
        return baseStyle;
      }
    } else if (settings.font == SubtitleFont.custom && settings.customFontFamily != null) {
      return baseStyle.copyWith(fontFamily: settings.customFontFamily);
    }
    return baseStyle;
  }

  @override
  Widget build(BuildContext context) {
    if (text == null || text!.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double scale = (constraints.maxWidth / 800.0).clamp(0.4, 2.5);
        final double fontSize = settings.fontSize * scale;

        Widget textWidget = Stack(
          children: [
            if (settings.outlineWidth > 0)
              Text(
                text!,
                textAlign: TextAlign.center,
                style: _applyFont(
                  TextStyle(
                    height: 1.4,
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.0,
                    wordSpacing: 0.0,
                    foreground: Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = settings.outlineWidth * scale
                      ..color = HexColor.fromHex(settings.outlineColorHex),
                  ),
                ),
              ),
            Text(
              text!,
              textAlign: TextAlign.center,
              style: _applyFont(
                TextStyle(
                  height: 1.4,
                  fontSize: fontSize,
                  letterSpacing: 0.0,
                  wordSpacing: 0.0,
                  color: HexColor.fromHex(settings.colorHex),
                  fontWeight: FontWeight.bold,
                  shadows: settings.shadowIntensity.shadows,
                ),
              ),
            ),
          ],
        );

        return Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: settings.bottomPadding * scale, left: 16.0, right: 16.0),
            child: settings.backgroundType.buildBackground(
              child: textWidget,
              settings: settings,
              scale: scale,
            ),
          ),
        );
      },
    );
  }
}
