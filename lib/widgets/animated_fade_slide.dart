import 'package:flutter/material.dart';

/// Smooth fade + gentle upward slide entrance animation for cards and sections.
class AnimatedFadeSlide extends StatelessWidget {
  final Widget child;
  final Duration duration;
  final double offsetY;

  const AnimatedFadeSlide({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 320),
    this.offsetY = 14,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * offsetY),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
