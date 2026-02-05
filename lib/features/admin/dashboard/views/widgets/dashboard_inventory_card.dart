import 'package:flutter/material.dart';
import 'package:vfoods/core/helpers/exports.dart';

class DashboardInventoryCard extends StatefulWidget {
  final IconData icon;
  final String count;
  final String label;
  final double width;
  final Color borderColor;
  final VoidCallback onTap;

  const DashboardInventoryCard({
    super.key,
    required this.icon,
    required this.count,
    required this.label,
    required this.width,
    required this.borderColor,
    required this.onTap,
  });

  @override
  State<DashboardInventoryCard> createState() => _DashboardInventoryCardState();
}

class _DashboardInventoryCardState extends State<DashboardInventoryCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedScale(
        scale: _isHovering ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widget.width,
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.borderColor,
                width: _isHovering ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      widget.borderColor.withOpacity(_isHovering ? 0.3 : 0.1),
                  blurRadius: _isHovering ? 12 : 6,
                  offset: Offset(0, _isHovering ? 4 : 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 28, color: AppColors.grey600),
                verticalSpace10,
                Text(widget.count, style: f30BoldBlack),
                verticalSpace4,
                Text(
                  widget.label,
                  style: f12BoldBlack.copyWith(color: AppColors.grey600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
