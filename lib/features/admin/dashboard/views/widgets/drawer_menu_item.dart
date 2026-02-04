import 'package:flutter/material.dart';
import 'package:vfoods/core/helpers/exports.dart';

class DrawerMenuItem extends StatelessWidget {
  final String icon;
  final String text;
  final Function() onTap;
  final bool isSelected;
  final double size;

  const DrawerMenuItem({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
    required this.isSelected,
    this.size = 27,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: HoverWidget(
        onTap: onTap,
        builder: (isHovered) {
          final shouldShowHoverEffect = !isSelected && isHovered;

          return LayoutBuilder(builder: (context, constraints) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              transform: shouldShowHoverEffect
                  ? (Matrix4.identity()..translate(4.0, 0.0, 0.0))
                  : Matrix4.identity(),
              child: Stack(
                children: [
                  // 1. Hover Sweep Effect (Background)
                  if (!isSelected)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        width: shouldShowHoverEffect ? constraints.maxWidth : 0,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.04),
                              Colors.white.withOpacity(0.12),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(30),
                            bottomRight: Radius.circular(30),
                          ),
                        ),
                      ),
                    ),

                  // 2. Selected State Background
                  if (isSelected)
                    Positioned.fill(
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(30),
                            bottomRight: Radius.circular(30),
                          ),
                        ),
                      ),
                    ),

                  // 3. Content
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutBack,
                          width: size + 12,
                          height: size + 12,
                          transform: shouldShowHoverEffect
                              ? (Matrix4.identity()..scale(1.05))
                              : Matrix4.identity(),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: shouldShowHoverEffect
                                  ? const LinearGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.brandPurple
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: shouldShowHoverEffect
                                  ? [
                                      BoxShadow(
                                        color:
                                            AppColors.primary.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      )
                                    ]
                                  : [],
                            ),
                            child: SvgPicture.asset(
                              icon,
                              fit: BoxFit.contain,
                              colorFilter: ColorFilter.mode(
                                  isSelected || shouldShowHoverEffect
                                      ? AppColors.white
                                      : AppColors.grey300,
                                  BlendMode.srcIn),
                            ),
                          ),
                        ),
                        horizontalSpace10,
                        Expanded(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: isSelected
                                ? f16SemiBoldWhite
                                : (shouldShowHoverEffect
                                    ? f16SemiBoldWhite.copyWith(
                                        color: Colors.white)
                                    : f16SemiBoldWhite.copyWith(
                                        color: AppColors.grey300)),
                            child: Text(text),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            );
          });
        },
      ),
    );
  }
}
