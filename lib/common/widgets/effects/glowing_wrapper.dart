import 'package:flutter/material.dart';
import 'package:reviews_app/utils/constants/colors.dart';

class GlowingWrapper extends StatefulWidget {
  final Widget child;
  final bool isHighlighted;
  final Color? glowColor;

  const GlowingWrapper({
    super.key,
    required this.child,
    this.isHighlighted = false,
    this.glowColor,
  });

  @override
  State<GlowingWrapper> createState() => _GlowingWrapperState();
}

class _GlowingWrapperState extends State<GlowingWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    if (widget.isHighlighted) {
      _startGlow();
    }
  }

  @override
  void didUpdateWidget(covariant GlowingWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isHighlighted && !oldWidget.isHighlighted) {
      _startGlow();
    }
  }

  void _startGlow() {
    final baseColor = widget.glowColor ?? AppColors.primaryColor;

    _colorAnimation = ColorTween(
      begin: baseColor.withValues(alpha: 0.3),
      end: Colors.transparent,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Pulse 3 times then stop (High-End feel: not annoying, just noticeable)
    _controller.repeat(reverse: true);
    Future.delayed(const Duration(milliseconds: 4000), () {
      if (mounted) {
        _controller.stop();
        _controller.reset(); // Reset to transparent
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isHighlighted) return widget.child;

    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            color: _colorAnimation.value,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: (_colorAnimation.value ?? Colors.transparent).withValues(
                alpha: 0.5,
              ),
              width: 1.5,
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
