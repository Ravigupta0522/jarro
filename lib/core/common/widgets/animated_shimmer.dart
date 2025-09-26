import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Reusable widget that:
/// - optionally shows a shimmer overlay (isLoading)
/// - animates child from bottom -> up with fade
/// - supports stagger using `index` and `staggerDelay` in milliseconds
class AnimatedShimmer extends StatefulWidget {
  final Widget child;
  final bool isLoading; // show shimmer overlay if true
  final int index; // for staggered effect in lists
  final Duration duration; // animation duration
  final int staggerDelay; // milliseconds delay per index
  final Color shimmerBaseColor;
  final Color shimmerHighlightColor;

  const AnimatedShimmer({
    super.key,
    required this.child,
    this.isLoading = false,
    this.index = 0,
    this.duration = const Duration(milliseconds: 450),
    this.staggerDelay = 60,
    this.shimmerBaseColor = const Color(0xFFE0E0E0),
    this.shimmerHighlightColor = const Color(0xFFF5F5F5),
  });

  @override
  // ignore: library_private_types_in_public_api
  _AnimatedShimmerState createState() => _AnimatedShimmerState();
}

class _AnimatedShimmerState extends State<AnimatedShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _offsetAnim;
  late final Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);

    _offsetAnim = Tween<Offset>(
      begin: const Offset(0, 0.15), // slightly below
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    _opacityAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    // Stagger start based on index so list items come one-by-one
    final int totalDelay = widget.index * widget.staggerDelay;
    Future.delayed(Duration(milliseconds: totalDelay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content = SlideTransition(
      position: _offsetAnim,
      child: FadeTransition(
        opacity: _opacityAnim,
        child: widget.child,
      ),
    );

    if (!widget.isLoading) {
      return content;
    }

    // wrap with shimmer overlay when loading
    return Shimmer.fromColors(
      baseColor: widget.shimmerBaseColor,
      highlightColor: widget.shimmerHighlightColor,
      child: content,
    );
  }
}

class ShimmerBox extends StatelessWidget {
  final double height;
  final double width;
  final double radius;

  const ShimmerBox({
    super.key,
    required this.height,
    required this.width,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
