import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:vidngine_subtitles/utils/hex_color.dart';

enum SubtitleShadowIntensity {
  none,
  low,
  medium,
  high;

  @override
  String toString() {
    switch (this) {
      case SubtitleShadowIntensity.none:
        return 'None';
      case SubtitleShadowIntensity.low:
        return 'Low';
      case SubtitleShadowIntensity.medium:
        return 'Medium';
      case SubtitleShadowIntensity.high:
        return 'High';
    }
  }

  List<Shadow> get shadows {
    switch (this) {
      case SubtitleShadowIntensity.none:
        return const [];
      case SubtitleShadowIntensity.low:
        return const [Shadow(color: Colors.black, offset: Offset(1, 1), blurRadius: 2)];
      case SubtitleShadowIntensity.medium:
        return const [
          Shadow(color: Colors.black, offset: Offset(1, 1), blurRadius: 4),
          Shadow(color: Colors.black, offset: Offset(-1, -1), blurRadius: 4),
        ];
      case SubtitleShadowIntensity.high:
        return const [
          Shadow(color: Colors.black, offset: Offset(0, 0), blurRadius: 6),
          Shadow(color: Colors.black, offset: Offset(1, 1), blurRadius: 2),
          Shadow(color: Colors.black, offset: Offset(-1, -1), blurRadius: 2),
        ];
    }
  }

  List<BoxShadow> get boxShadows {
    switch (this) {
      case SubtitleShadowIntensity.none:
        return const [];
      case SubtitleShadowIntensity.low:
        return const [BoxShadow(color: Colors.black, offset: Offset(1, 1), blurRadius: 2)];
      case SubtitleShadowIntensity.medium:
        return const [
          BoxShadow(color: Colors.black, offset: Offset(1, 1), blurRadius: 4),
          BoxShadow(color: Colors.black, offset: Offset(-1, -1), blurRadius: 4),
        ];
      case SubtitleShadowIntensity.high:
        return const [BoxShadow(color: Colors.black, spreadRadius: 2, blurRadius: 6, blurStyle: BlurStyle.solid)];
    }
  }
}

enum SubtitleFont {
  system,
  googleFont,
  custom;

  @override
  String toString() {
    switch (this) {
      case SubtitleFont.system:
        return 'System Default';
      case SubtitleFont.googleFont:
        return 'Google Font';
      case SubtitleFont.custom:
        return 'Custom Font';
    }
  }
}

abstract class SubtitleBackgroundRenderer {
  const SubtitleBackgroundRenderer();

  Widget render({
    required Widget child,
    required SubtitleSettings settings,
    required double scale,
  });
}

class NoneSubtitleBackgroundRenderer extends SubtitleBackgroundRenderer {
  const NoneSubtitleBackgroundRenderer();

  @override
  Widget render({
    required Widget child,
    required SubtitleSettings settings,
    required double scale,
  }) {
    return child;
  }
}

class SolidSubtitleBackgroundRenderer extends SubtitleBackgroundRenderer {
  const SolidSubtitleBackgroundRenderer();

  @override
  Widget render({
    required Widget child,
    required SubtitleSettings settings,
    required double scale,
  }) {
    final roundness = settings.backgroundRoundness * scale;
    final color = HexColor.fromHex(settings.backgroundColorHex);

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(roundness),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: settings.backgroundPaddingHorizontal * scale,
        vertical: settings.backgroundPaddingVertical * scale,
      ),
      child: child,
    );
  }
}

class TranslucentSubtitleBackgroundRenderer extends SubtitleBackgroundRenderer {
  const TranslucentSubtitleBackgroundRenderer();

  @override
  Widget render({
    required Widget child,
    required SubtitleSettings settings,
    required double scale,
  }) {
    final roundness = settings.backgroundRoundness * scale;
    final color = HexColor.fromHex(settings.backgroundColorHex)
        .withValues(alpha: settings.backgroundOpacity);

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(roundness),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: settings.backgroundPaddingHorizontal * scale,
        vertical: settings.backgroundPaddingVertical * scale,
      ),
      child: child,
    );
  }
}

class TranslucentGlassSubtitleBackgroundRenderer extends SubtitleBackgroundRenderer {
  const TranslucentGlassSubtitleBackgroundRenderer();

  @override
  Widget render({
    required Widget child,
    required SubtitleSettings settings,
    required double scale,
  }) {
    final roundness = settings.backgroundRoundness * scale;
    final tintColor = HexColor.fromHex(settings.glassTintHex);
    final blur = settings.glassBlur * scale;

    return ClipRRect(
      borderRadius: BorderRadius.circular(roundness),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: tintColor.withValues(alpha: settings.backgroundOpacity),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 1),
            borderRadius: BorderRadius.circular(roundness),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: settings.backgroundPaddingHorizontal * scale,
            vertical: settings.backgroundPaddingVertical * scale,
          ),
          child: child,
        ),
      ),
    );
  }
}

enum SubtitleBackgroundType {
  none,
  solid,
  translucent,
  translucentGlass;

  SubtitleBackgroundRenderer get renderer {
    switch (this) {
      case SubtitleBackgroundType.none:
        return const NoneSubtitleBackgroundRenderer();
      case SubtitleBackgroundType.solid:
        return const SolidSubtitleBackgroundRenderer();
      case SubtitleBackgroundType.translucent:
        return const TranslucentSubtitleBackgroundRenderer();
      case SubtitleBackgroundType.translucentGlass:
        return const TranslucentGlassSubtitleBackgroundRenderer();
    }
  }

  Widget buildBackground({
    required Widget child,
    required SubtitleSettings settings,
    required double scale,
  }) {
    return renderer.render(child: child, settings: settings, scale: scale);
  }

  @override
  String toString() {
    switch (this) {
      case SubtitleBackgroundType.none:
        return 'None';
      case SubtitleBackgroundType.solid:
        return 'Solid';
      case SubtitleBackgroundType.translucent:
        return 'Translucent';
      case SubtitleBackgroundType.translucentGlass:
        return 'Translucent Glass';
    }
  }
}

class SubtitleSettings {
  final double fontSize;
  final String colorHex;
  final String backgroundColorHex;
  final double backgroundOpacity;
  final String outlineColorHex;
  final double outlineWidth;
  final double glassBlur;
  final String glassTintHex;
  final String googleFontName;
  final String? customFontFamily;
  final double bottomPadding;
  final bool usePackageSubtitleViewer;
  final SubtitleShadowIntensity shadowIntensity;
  final SubtitleFont font;
  final SubtitleBackgroundType backgroundType;
  final double backgroundRoundness;
  final double backgroundPaddingHorizontal;
  final double backgroundPaddingVertical;

  const SubtitleSettings({
    this.fontSize = 18.0,
    this.colorHex = 'ffffff',
    this.backgroundColorHex = '000000',
    this.backgroundOpacity = 0.5,
    this.outlineColorHex = '000000',
    this.outlineWidth = 2.0,
    this.glassBlur = 10.0,
    this.glassTintHex = 'ffffff',
    this.googleFontName = 'Nunito',
    this.customFontFamily,
    this.bottomPadding = 24.0,
    this.usePackageSubtitleViewer = true,
    this.shadowIntensity = SubtitleShadowIntensity.high,
    this.font = SubtitleFont.system,
    this.backgroundType = SubtitleBackgroundType.none,
    this.backgroundRoundness = 8.0,
    this.backgroundPaddingHorizontal = 16.0,
    this.backgroundPaddingVertical = 8.0,
  });

  String? get fontFamily {
    if (font == SubtitleFont.custom) {
      return customFontFamily;
    }
    return null;
  }

  SubtitleSettings copyWith({
    double? fontSize,
    String? colorHex,
    String? backgroundColorHex,
    double? backgroundOpacity,
    String? outlineColorHex,
    double? outlineWidth,
    double? glassBlur,
    String? glassTintHex,
    String? googleFontName,
    String? customFontFamily,
    double? bottomPadding,
    bool? usePackageSubtitleViewer,
    SubtitleShadowIntensity? shadowIntensity,
    SubtitleFont? font,
    SubtitleBackgroundType? backgroundType,
    double? backgroundRoundness,
    double? backgroundPaddingHorizontal,
    double? backgroundPaddingVertical,
  }) {
    return SubtitleSettings(
      fontSize: fontSize ?? this.fontSize,
      colorHex: colorHex ?? this.colorHex,
      backgroundColorHex: backgroundColorHex ?? this.backgroundColorHex,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      outlineColorHex: outlineColorHex ?? this.outlineColorHex,
      outlineWidth: outlineWidth ?? this.outlineWidth,
      glassBlur: glassBlur ?? this.glassBlur,
      glassTintHex: glassTintHex ?? this.glassTintHex,
      googleFontName: googleFontName ?? this.googleFontName,
      customFontFamily: customFontFamily ?? this.customFontFamily,
      bottomPadding: bottomPadding ?? this.bottomPadding,
      usePackageSubtitleViewer: usePackageSubtitleViewer ?? this.usePackageSubtitleViewer,
      shadowIntensity: shadowIntensity ?? this.shadowIntensity,
      font: font ?? this.font,
      backgroundType: backgroundType ?? this.backgroundType,
      backgroundRoundness: backgroundRoundness ?? this.backgroundRoundness,
      backgroundPaddingHorizontal: backgroundPaddingHorizontal ?? this.backgroundPaddingHorizontal,
      backgroundPaddingVertical: backgroundPaddingVertical ?? this.backgroundPaddingVertical,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fontSize': fontSize,
      'colorHex': colorHex,
      'backgroundColorHex': backgroundColorHex,
      'backgroundOpacity': backgroundOpacity,
      'outlineColorHex': outlineColorHex,
      'outlineWidth': outlineWidth,
      'glassBlur': glassBlur,
      'glassTintHex': glassTintHex,
      'googleFontName': googleFontName,
      'customFontFamily': customFontFamily,
      'bottomPadding': bottomPadding,
      'usePackageSubtitleViewer': usePackageSubtitleViewer,
      'shadowIntensity': shadowIntensity.name,
      'font': font.name,
      'backgroundType': backgroundType.name,
      'backgroundRoundness': backgroundRoundness,
      'backgroundPaddingHorizontal': backgroundPaddingHorizontal,
      'backgroundPaddingVertical': backgroundPaddingVertical,
    };
  }

  factory SubtitleSettings.fromMap(Map<String, dynamic> map) {
    return SubtitleSettings(
      fontSize: (map['fontSize'] as num?)?.toDouble() ?? 18.0,
      colorHex: map['colorHex'] as String? ?? 'ffffff',
      backgroundColorHex: map['backgroundColorHex'] as String? ?? '000000',
      backgroundOpacity: (map['backgroundOpacity'] as num?)?.toDouble() ?? 0.5,
      outlineColorHex: map['outlineColorHex'] as String? ?? '000000',
      outlineWidth: (map['outlineWidth'] as num?)?.toDouble() ?? 2.0,
      glassBlur: (map['glassBlur'] as num?)?.toDouble() ?? 10.0,
      glassTintHex: map['glassTintHex'] as String? ?? 'ffffff',
      googleFontName: map['googleFontName'] as String? ?? 'Nunito',
      customFontFamily: map['customFontFamily'] as String?,
      bottomPadding: (map['bottomPadding'] as num?)?.toDouble() ?? 24.0,
      usePackageSubtitleViewer: map['usePackageSubtitleViewer'] as bool? ?? true,
      shadowIntensity: SubtitleShadowIntensity.values.firstWhere(
        (e) => e.name == map['shadowIntensity'],
        orElse: () => SubtitleShadowIntensity.high,
      ),
      font: SubtitleFont.values.firstWhere(
        (e) => e.name == map['font'],
        orElse: () => SubtitleFont.system,
      ),
      backgroundType: SubtitleBackgroundType.values.firstWhere(
        (e) => e.name == map['backgroundType'],
        orElse: () => SubtitleBackgroundType.none,
      ),
      backgroundRoundness: (map['backgroundRoundness'] as num?)?.toDouble() ?? 8.0,
      backgroundPaddingHorizontal: (map['backgroundPaddingHorizontal'] as num?)?.toDouble() ?? 16.0,
      backgroundPaddingVertical: (map['backgroundPaddingVertical'] as num?)?.toDouble() ?? 8.0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubtitleSettings &&
          runtimeType == other.runtimeType &&
          fontSize == other.fontSize &&
          colorHex == other.colorHex &&
          backgroundColorHex == other.backgroundColorHex &&
          backgroundOpacity == other.backgroundOpacity &&
          outlineColorHex == other.outlineColorHex &&
          outlineWidth == other.outlineWidth &&
          glassBlur == other.glassBlur &&
          glassTintHex == other.glassTintHex &&
          googleFontName == other.googleFontName &&
          customFontFamily == other.customFontFamily &&
          bottomPadding == other.bottomPadding &&
          usePackageSubtitleViewer == other.usePackageSubtitleViewer &&
          shadowIntensity == other.shadowIntensity &&
          font == other.font &&
          backgroundType == other.backgroundType &&
          backgroundRoundness == other.backgroundRoundness &&
          backgroundPaddingHorizontal == other.backgroundPaddingHorizontal &&
          backgroundPaddingVertical == other.backgroundPaddingVertical;

  @override
  int get hashCode => Object.hashAll([
        fontSize,
        colorHex,
        backgroundColorHex,
        backgroundOpacity,
        outlineColorHex,
        outlineWidth,
        glassBlur,
        glassTintHex,
        googleFontName,
        customFontFamily,
        bottomPadding,
        usePackageSubtitleViewer,
        shadowIntensity,
        font,
        backgroundType,
        backgroundRoundness,
        backgroundPaddingHorizontal,
        backgroundPaddingVertical,
      ]);
}
