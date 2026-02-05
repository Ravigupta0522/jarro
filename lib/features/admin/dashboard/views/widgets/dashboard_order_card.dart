import 'package:flutter/material.dart';
import 'package:vfoods/core/helpers/exports.dart';

class DashboardOrderCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String count;
  final LinearGradient gradient;
  final double width;
  final VoidCallback onTap;
  final IconData? icon;

  const DashboardOrderCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.gradient,
    required this.width,
    required this.onTap,
    this.icon,
  });

  @override
  State<DashboardOrderCard> createState() => _DashboardOrderCardState();
}

class _DashboardOrderCardState extends State<DashboardOrderCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedScale(
        scale: _isHovering ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widget.width,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: widget.gradient,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(_isHovering ? 0.2 : 0.1),
                  blurRadius: _isHovering ? 12 : 8,
                  offset: Offset(0, _isHovering ? 6 : 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(widget.title, style: f13BoldWhite),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        widget.icon ?? Icons.arrow_upward,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ],
                ),
                Helpers.isDesktop ? verticalSpace12 : verticalSpace8,
                Text(widget.count, style: f30BoldWhite),
                verticalSpace4,
                Text(widget.subtitle,
                    style: f12BoldWhite.copyWith(
                        color: AppColors.white.withOpacity(0.9))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
