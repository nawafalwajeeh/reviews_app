import 'package:flutter/material.dart';

class FadeInSlide extends StatelessWidget {
  const FadeInSlide({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 800),
    this.delay = Duration.zero,
    this.direction = FadeInSlideDirection.bottomToTop,
    this.offset = 30.0,
  });

  final Widget child;
  final Duration duration;
  final Duration delay;
  final FadeInSlideDirection direction;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(offset: _getOffset(value), child: child),
        );
      },
      child: child,
    );
  }

  Offset _getOffset(double value) {
    final currentOffset = offset * (1.0 - value);
    switch (direction) {
      case FadeInSlideDirection.bottomToTop:
        return Offset(0, currentOffset);
      case FadeInSlideDirection.topToBottom:
        return Offset(0, -currentOffset);
      case FadeInSlideDirection.leftToRight:
        return Offset(-currentOffset, 0);
      case FadeInSlideDirection.rightToLeft:
        return Offset(currentOffset, 0);
    }
  }
}

enum FadeInSlideDirection { bottomToTop, topToBottom, leftToRight, rightToLeft }
