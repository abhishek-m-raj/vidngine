import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class HqListTile extends StatelessWidget {
  final Widget? leading;
  final dynamic title;
  final dynamic subtitle;
  final Widget? trailing;
  final bool isSelected;
  final VidStyle style;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;

  const HqListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.isSelected = false,
    required this.style,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = style.settingTileColor;
    final backgroundColor = isSelected ? activeColor.withValues(alpha: 0.18) : Colors.transparent;
    final borderColor = isSelected ? activeColor.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.05);

    Widget buildTitle() {
      if (title is Widget) return title as Widget;
      return Text(
        title.toString(),
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected ? activeColor : Colors.white,
        ),
      );
    }

    Widget? buildSubtitle() {
      if (subtitle == null) return null;
      if (subtitle is Widget) return subtitle as Widget;
      return Text(
        subtitle.toString(),
        style: TextStyle(
          fontSize: 12,
          color: isSelected ? activeColor.withValues(alpha: 0.8) : Colors.white70,
        ),
      );
    }

    Widget buildTrailing() {
      if (trailing != null) return trailing!;
      if (isSelected) {
        return Icon(
          Icons.check_circle_rounded,
          color: activeColor,
          size: 20,
        );
      }
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: borderColor, width: 1.0),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10.0),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            splashColor: activeColor.withValues(alpha: 0.15),
            highlightColor: activeColor.withValues(alpha: 0.08),
            child: Padding(
              padding: padding,
              child: Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildTitle(),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          buildSubtitle()!,
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  buildTrailing(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
