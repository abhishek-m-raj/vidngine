import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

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
