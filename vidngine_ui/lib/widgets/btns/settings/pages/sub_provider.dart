import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'settings_page.dart';

class SettingsSubProviderPage extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final VoidCallback onBack;

  const SettingsSubProviderPage({super.key, required this.uiController, required this.style, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final providerCtrl = uiController.providerController;
    return SettingsBtnPage(
      onTap: () => onBack(),
      style: style,
      itemCount: providerCtrl.subProviders.length,
      builder: (index) {
        final String item = providerCtrl.subProviders[index];
        final bool isSelected = (item == providerCtrl.subProvider);
        return HqListTile(
          title: item,
          isSelected: isSelected,
          style: style,
          onTap: () {
            providerCtrl.changeSubProvider(item);
          },
        );
      },
    );
  }
}
