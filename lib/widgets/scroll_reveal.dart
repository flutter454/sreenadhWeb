import 'dart:async';
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

class ScrollReveal extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;
  final double slideOffset;
  final Duration delay;

  const ScrollReveal({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 320),
    this.curve = Curves.easeOutCubic,
    this.slideOffset = 0.05,
    this.delay = Duration.zero,
  });

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal> {
  bool _isVisible = false;
  Timer? _delayTimer;
  final Key _visibilityKey = UniqueKey();

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: (info) {
        final bool shouldBeVisible = info.visibleFraction > 0.15;
        if (shouldBeVisible) {
          if (!_isVisible && _delayTimer == null) {
            if (widget.delay == Duration.zero) {
              if (mounted) setState(() => _isVisible = true);
            } else {
              _delayTimer = Timer(widget.delay, () {
                if (mounted) setState(() => _isVisible = true);
              });
            }
          }
        } else if (info.visibleFraction == 0.0) {
          _delayTimer?.cancel();
          _delayTimer = null;
          if (_isVisible) {
            if (mounted) setState(() => _isVisible = false);
          }
        }
      },
      child: AnimatedOpacity(
        opacity: _isVisible ? 1.0 : 0.0,
        duration: widget.duration,
        curve: widget.curve,
        child: AnimatedSlide(
          offset: _isVisible ? Offset.zero : Offset(0, widget.slideOffset),
          duration: widget.duration,
          curve: widget.curve,
          child: widget.child,
        ),
      ),
    );
  }
}
