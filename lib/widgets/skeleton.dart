import 'package:flutter/material.dart';

class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 12,
    this.duration = const Duration(milliseconds: 1200),
    this.highlightAlpha = 0.35,
    this.highlightWidth = 0.12, // proporción del ancho (0..1)
  });

  final double width;
  final double height;
  final double borderRadius;
  final Duration duration;
  final double highlightAlpha;
  final double highlightWidth;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = const Color(0xFFEDEFF3);
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: base),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final progress = _controller.value; // 0..1
                final offsetX = (progress * (widget.width + 200)) - 200;
                return Transform.translate(
                  offset: Offset(offsetX, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: widget.highlightAlpha),
                          Colors.transparent,
                        ],
                        stops: [
                          0.5 - (widget.highlightWidth / 2),
                          0.5,
                          0.5 + (widget.highlightWidth / 2),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class SkeletonCircle extends StatefulWidget {
  const SkeletonCircle({
    super.key,
    required this.diameter,
    this.duration = const Duration(milliseconds: 1200),
    this.highlightAlpha = 0.35,
    this.highlightWidth = 0.12,
  });
  final double diameter;
  final Duration duration;
  final double highlightAlpha;
  final double highlightWidth;

  @override
  State<SkeletonCircle> createState() => _SkeletonCircleState();
}

class _SkeletonCircleState extends State<SkeletonCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = const Color(0xFFEDEFF3);
    return SizedBox(
      width: widget.diameter,
      height: widget.diameter,
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: base),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final progress = _controller.value;
                final offsetX = (progress * (widget.diameter + 100)) - 100;
                return Transform.translate(
                  offset: Offset(offsetX, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: widget.highlightAlpha),
                          Colors.transparent,
                        ],
                        stops: [
                          0.5 - (widget.highlightWidth / 2),
                          0.5,
                          0.5 + (widget.highlightWidth / 2),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}