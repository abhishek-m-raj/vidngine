import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'settings_page.dart';

class SettingsSrcTypePage extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final VoidCallback onBack;

  const SettingsSrcTypePage({super.key, required this.uiController, required this.style, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final providerCtrl = uiController.providerController;
    return SettingsBtnPage(
      onTap: () => onBack(),
      style: style,
      itemCount: providerCtrl.srcTypes.length,
      builder: (index) {
        final VidSourceType item = providerCtrl.srcTypes[index];
        final bool isSelected = (item == providerCtrl.srcType);
        return HqListTile(
          title: item.name.readableCapital,
          isSelected: isSelected,
          style: style,
          onTap: () {
            providerCtrl.changeSrcType(item);
          },
        );
      },
    );
  }
}
