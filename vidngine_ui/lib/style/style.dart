import 'package:flutter_device_kit/flutter_device_kit.dart';
import 'package:flutter/material.dart';
import 'enums.dart';

class VidStyle {
  final Color loaderColor;
  final Color videoUiBtnsColor;
  final Color videoUiBtnsFocusColor;
  final Color settingTileColor;
  final Color seekBarColor;
  final Color? _seekBarPositionColor;
  final Color seekBarPositionFocusColor;
  final Color seekBarBufferColor;
  final Color seekBarThumbColor;
  final Color volumeIndicatorColor;
  final Color volumeIndicatorBgColor;
  final VidPlayerMode playerMode;

  Color get seekBarPositionColor =>
      _seekBarPositionColor ?? (Device.isTv ? const Color(0xFFD0BCFF) : const Color(0xFFE8DEF8));

  const VidStyle({
    this.loaderColor = const Color(0xFF6750A4),
    this.settingTileColor = const Color(0xFFE8DEF8),
    this.seekBarColor = const Color(0x3DFFFFFF),
    Color? seekBarPositionColor,
    this.seekBarPositionFocusColor = const Color(0xFFE8DEF8),
    this.seekBarBufferColor = const Color(0x37F0D3FC),
    this.videoUiBtnsFocusColor = const Color(0xFFE8DEF8),
    this.videoUiBtnsColor = const Color(0xFF6750A4),
    this.volumeIndicatorColor = const Color(0xFFE8DEF8),
    this.volumeIndicatorBgColor = const Color.fromARGB(50, 196, 147, 218),
    this.seekBarThumbColor = const Color.fromARGB(204, 255, 255, 255),
    this.playerMode = VidPlayerMode.desktop,
  }) : _seekBarPositionColor = seekBarPositionColor;
}
