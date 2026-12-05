import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class FitBtn extends StatelessWidget {
  final VidUiController uiController;
  final VidStyle style;

  const FitBtn({super.key, required this.style, required this.uiController});

  IconData _getIcon(BoxFit fit) {
    switch (fit) {
      case BoxFit.contain:
        return Icons.fit_screen;
      case BoxFit.cover:
        return Icons.crop_free;
      case BoxFit.fill:
        return Icons.aspect_ratio;
      default:
        return Icons.fit_screen;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<BoxFit>(
      stream: uiController.fitController.stream,
      initialData: uiController.fit,
      builder: (context, snapshot) {
        final BoxFit currentFit = snapshot.data ?? BoxFit.contain;
        return Tooltip(
          message: 'Fit: ${currentFit.toString().split('.').last}',
          child: VidBtn(onTap: () => uiController.cycleFit(), icon: Icon(_getIcon(currentFit)), style: style),
        );
      },
    );
  }
}
