import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class VidBtn extends StatefulWidget {
  final Widget icon;
  final VidStyle style;
  final VoidCallback? onTap;
  final double? size;
  final FocusNode? focusNode;

  const VidBtn({super.key, required this.icon, required this.style, this.onTap, this.size, this.focusNode});

  @override
  State<VidBtn> createState() => VidBtnState();
}

class VidBtnState extends State<VidBtn> {
  late FocusNode _focusNode;
  late bool _focused;
  late bool _hovering;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focused = _focusNode.hasFocus;
    _hovering = false;
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {
        _focused = _focusNode.hasFocus;
      });
    }
  }

  @override
  void didUpdateWidget(VidBtn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChange);
      _focusNode = widget.focusNode ?? FocusNode();
      _focused = _focusNode.hasFocus;
      _focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double btnSz = widget.size ?? buttonSize();
    final double opacity = (_hovering || _focused) ? 0.2 : 0.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.center,
      transformAlignment: Alignment.center,
      height: btnSz * 1.1 + 8.0,
      width: btnSz * 1.1 + 8.0,
      decoration: BoxDecoration(
        color: widget.style.videoUiBtnsFocusColor.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(12),
      ),
      transform: Matrix4.identity()
        ..scaleByDouble((_hovering || _focused) ? 1.05 : 1.0, (_hovering || _focused) ? 1.05 : 1.0, 1.0, 1.0),
      child: IconButton(
        focusNode: _focusNode,
        onHover: (hover) => setState(() => _hovering = hover),
        onPressed: widget.onTap,
        icon: IconTheme(
          data: IconThemeData(color: widget.style.videoUiBtnsColor, size: btnSz),
          child: widget.icon,
        ),
        color: widget.style.videoUiBtnsColor,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        iconSize: btnSz,
        splashRadius: btnSz > 5 ? btnSz - 5 : 20,
        padding: const EdgeInsets.all(8.0),
        constraints: const BoxConstraints(),
      ),
    );
  }
}
