import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';
import 'settings_page.dart';

class SettingsProviderPage extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;
  final VoidCallback onBack;

  const SettingsProviderPage({super.key, required this.uiController, required this.style, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final providerCtrl = uiController.providerController;
    return SettingsBtnPage(
      onTap: () => onBack(),
      style: style,
      itemCount: providerCtrl.providerInfo.length + (providerCtrl.hasDownload ? 1 : 0),
      builder: (index) {
        int listIndex = index;
        if (providerCtrl.hasDownload) {
          if (index == 0) {
            final bool isSelected = providerCtrl.isLocal;
            return HqListTile(
              leading: const Icon(Icons.download_done_rounded, color: Colors.white, size: 20),
              title: "Downloaded",
              subtitle: "Offline playback",
              isSelected: isSelected,
              style: style,
              onTap: () {
                if (providerCtrl.onDownloadSelected != null) {
                  providerCtrl.onDownloadSelected!();
                }
              },
            );
          }
          listIndex = index - 1;
        }

        final VidProviderInfo item = providerCtrl.providerInfo[listIndex];
        final bool isSelected = (item.provider == providerCtrl.provider);
        return HqListTile(
          leading: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              image: item.iconUrl != null ? DecorationImage(image: NetworkImage(item.iconUrl!)) : null,
            ),
          ),
          title: Row(
            children: [
              if (item.ranking != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: style.loaderColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text("#${item.ranking}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ),
                const SizedBox(width: 4),
              ],
              Text(item.name, style: TextStyle(color: isSelected ? style.settingTileColor : Colors.white, fontSize: 14)),
            ],
          ),
          subtitle: item.features.isNotEmpty ? item.features.join(", ") : null,
          isSelected: isSelected,
          style: style,
          onTap: () {
            providerCtrl.changeProvider(item.provider);
          },
        );
      },
    );
  }
}
