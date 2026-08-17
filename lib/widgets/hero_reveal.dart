// lib/widgets/hero_reveal.dart
// Premium directional reveal animation for the Hero section.
// Supports slide from any direction, scale, and viewport-triggered replay.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Direction from which the element slides in.
enum RevealDirection { left, right, up, down, none }

class HeroReveal extends StatefulWidget {
  final Widget child;
  final RevealDirection direction;
  final Duration duration;
  final Duration delay;
  final Curve curve;
  final double slideDistance;
  final bool enableScale;
  final double scaleBegin;

  const HeroReveal({
    super.key,
    required this.child,
    this.direction = RevealDirection.up,
    this.duration = const Duration(milliseconds: 350),
    this.delay = Duration.zero,
    this.curve = Curves.easeOutCubic,
    this.slideDistance = 60.0,
    this.enableScale = false,
    this.scaleBegin = 0.85,
  });

  @override
  State<HeroReveal> createState() => _HeroRevealState();
}

class _HeroRevealState extends State<HeroReveal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;
  late Animation<double> _scale;
  Timer? _delayTimer;
  final Key _visibilityKey = UniqueKey();
  bool _hasTriggered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    final curved = CurvedAnimation(parent: _controller, curve: widget.curve);

    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curved);

    _slide = Tween<Offset>(
      begin: _offsetForDirection(widget.direction, widget.slideDistance),
      end: Offset.zero,
    ).animate(curved);

    _scale = Tween<double>(
      begin: widget.enableScale ? widget.scaleBegin : 1.0,
      end: 1.0,
    ).animate(curved);
  }

  Offset _offsetForDirection(RevealDirection dir, double dist) {
    switch (dir) {
      case RevealDirection.left:
        return Offset(-dist, 0);
      case RevealDirection.right:
        return Offset(dist, 0);
      case RevealDirection.up:
        return Offset(0, dist);
      case RevealDirection.down:
        return Offset(0, -dist);
      case RevealDirection.none:
        return Offset.zero;
    }
  }

  void _trigger() {
    if (_hasTriggered) return;
    _hasTriggered = true;

    if (widget.delay == Duration.zero) {
      _controller.forward(from: 0);
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward(from: 0);
      });
    }
  }

  void _reset() {
    _delayTimer?.cancel();
    _delayTimer = null;
    _hasTriggered = false;
    if (mounted) _controller.reset();
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.15) {
          _trigger();
        } else if (info.visibleFraction == 0.0) {
          _reset();
        }
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.translate(
            offset: _slide.value,
            child: Transform.scale(
              scale: _scale.value,
              child: Opacity(
                opacity: _opacity.value.clamp(0.0, 1.0),
                child: child,
              ),
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
