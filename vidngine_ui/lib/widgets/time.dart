import 'dart:async';
import 'package:animated_visibility/animated_visibility.dart';
import 'package:flutter/material.dart';
import 'package:vidngine_ui/vidngine_ui.dart';

class TimeLabel extends StatefulWidget {
  final bool isVisible;
  final Controller controller;

  const TimeLabel({super.key, this.isVisible = true, required this.controller});

  @override
  State<TimeLabel> createState() => TimeLabelState();
}

class TimeLabelState extends State<TimeLabel> {
  late Duration position = widget.controller.player.state.position;
  late Duration duration = widget.controller.player.state.duration;

  List<StreamSubscription> subscriptions = [];

  @override
  void initState() {
    super.initState();
    subscriptions.addAll([
      widget.controller.player.stream.position.listen((event) {
        setState(() {
          position = event;
        });
      }),
      widget.controller.player.stream.duration.listen((event) {
        setState(() {
          duration = event;
        });
      }),
    ]);
  }

  @override
  void dispose() {
    super.dispose();
    for (final s in subscriptions) {
      s.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedVisibility(
      visible: widget.isVisible,
      enterDuration: 300.ms,
      exitDuration: 300.ms,
      enter: fadeIn(curve: Curves.easeOutCubic) + slideInHorizontally(curve: Curves.easeOutCubic),
      exit: fadeOut(curve: Curves.easeOutCubic),
      child: Row(
        children: [
          Text(position.label(), style: const TextStyle(color: Colors.white, fontSize: 14)),
          const Text(' / ', style: TextStyle(color: Colors.white, fontSize: 14)),
          Text(duration.label(), style: const TextStyle(color: Colors.white, fontSize: 14)),
        ],
      ),
    );
  }
}
