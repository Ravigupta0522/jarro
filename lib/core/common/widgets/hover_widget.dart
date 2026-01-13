import 'package:flutter/material.dart';

class HoverWidget extends StatefulWidget {
  final Widget Function(bool isHovered) builder;
  final VoidCallback? onTap;
  final HitTestBehavior behavior;

  const HoverWidget({
    super.key,
    required this.builder,
    this.onTap,
    this.behavior = HitTestBehavior.opaque,
  });

  @override
  State<HoverWidget> createState() => _HoverWidgetState();
}

class _HoverWidgetState extends State<HoverWidget> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      hitTestBehavior: widget.behavior,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: widget.behavior,
        child: widget.builder(isHovered),
      ),
    );
  }
}
