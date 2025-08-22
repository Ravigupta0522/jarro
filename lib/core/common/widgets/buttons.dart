// ignore_for_file: deprecated_member_use

import 'package:vfoods/core/helpers/exports.dart';

class PrimaryButton extends RoundedButton {
  const PrimaryButton({
    required super.onPressed,
    required super.text,
    super.buttonTextStyle,
    super.backgroundColor = AppColors.primary,
    super.foregroundColor = AppColors.white,
    super.rightIcon,
    super.borderRadius,
    super.width,
    super.key,
  }) : super(
          height: 48,
        );
}

class RoundedButton extends StatelessWidget {
  final double height;
  final VoidCallback? onPressed;
  final String text;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? disabledBackgroundColor;
  final BorderSide? side;
  final TextStyle? buttonTextStyle;
  final IconData? rightIcon;
  final double? borderRadius;
  final Widget? prefix;
  final double? width;

  const RoundedButton({
    required this.onPressed,
    required this.text,
    required this.width,
    required this.height,
    required this.backgroundColor,
    required this.foregroundColor,
    this.disabledBackgroundColor = AppColors.disabledButtonColor,
    this.side,
    this.buttonTextStyle,
    this.rightIcon,
    this.borderRadius,
    this.prefix,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: width ?? (Helpers.isDesktop ? 200 : double.infinity),
        child: TextButton(
          onPressed: onPressed,
          style: _style(),
          child: _textWithIcon(),
        ));
  }

  Widget _textWithIcon() {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: rightIcon != null ? 32 : 0),
            child: prefix != null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      prefix!,
                      Text(
                        text,
                        style: buttonTextStyle ??
                            TextStyle(color: foregroundColor),
                      )
                    ],
                  )
                : Text(
                    text,
                    style: buttonTextStyle ?? TextStyle(color: foregroundColor),
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
        rightIcon != null
            ? Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(rightIcon, size: 18, color: foregroundColor),
              )
            : const SizedBox.shrink(),
      ],
    );
  }

  ButtonStyle _style() {
    return RoundedButtonStyle(
      backgroundColor: backgroundColor,
      primary: foregroundColor,
      minimumHeight: height,
      disabledBackgroundColor: disabledBackgroundColor!,
      side: side,
      borderRadius: borderRadius,
    );
  }
}

class RoundedButtonStyle extends ButtonStyle {
  RoundedButtonStyle({
    required Color backgroundColor,
    required Color primary,
    required double minimumHeight,
    required Color disabledBackgroundColor,
    BorderSide? side,
    EdgeInsets? padding,
    double? borderRadius,
  }) : super(
          textStyle: _textStyle(primary),
          foregroundColor: ButtonStyleButton.allOrNull<Color>(primary),
          backgroundColor: ButtonStyleButton.allOrNull<Color>(backgroundColor),
          minimumSize: _sizeFromHeight(minimumHeight),
          shape: _shape(minimumHeight, borderRadius: borderRadius),
          side: _side(side),
          padding: _padding(padding),
        );

  static MaterialStateProperty<TextStyle>? _textStyle(Color color) {
    return ButtonStyleButton.allOrNull<TextStyle>(TextStyle(color: color));
  }

  static MaterialStateProperty<BorderSide?>? _side(BorderSide? side) {
    return ButtonStyleButton.allOrNull<BorderSide>(side);
  }

  static MaterialStateProperty<Size?>? _sizeFromHeight(double height) {
    return ButtonStyleButton.allOrNull<Size>(
      Size.fromHeight(height),
    );
  }

  static MaterialStateProperty<OutlinedBorder?>? _shape(double height,
      {double? borderRadius}) {
    return ButtonStyleButton.allOrNull<OutlinedBorder>(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(borderRadius ?? 10),
        ),
      ),
    );
  }

  static MaterialStateProperty<EdgeInsetsGeometry?>? _padding(
      EdgeInsets? padding) {
    return ButtonStyleButton.allOrNull<EdgeInsetsGeometry>(
      padding,
    );
  }
}

// Out line button

class OutlinedPrimaryButton extends RoundedButton {
  OutlinedPrimaryButton({
    required super.onPressed,
    required super.text,
    super.backgroundColor = AppColors.transparent,
    super.foregroundColor = AppColors.primary,
    Color borderColor = AppColors.primary,
    super.buttonTextStyle,
    double? borderWidth,
    super.borderRadius,
    super.prefix,
    super.width,
    super.key,
  }) : super(
          height: 48,
          disabledBackgroundColor: AppColors.white,
          side: BorderSide(
              color: _outlineColor(onPressed, borderColor),
              width: borderWidth ?? 2),
        );

  static Color _outlineColor(VoidCallback? onPressed, Color borderColor) {
    return onPressed == null ? AppColors.disabledButtonTextColor : borderColor;
  }
}

class OutlinedActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final Color textColor;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double? height; // optional height
  final double? width; // optional width

  const OutlinedActionButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.textColor = AppColors.grey,
    this.borderColor = AppColors.grey,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.borderRadius = 8,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    Widget button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: borderColor, width: 0.5),
        padding: padding,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: textColor, size: 15),
            horizontalSpace5
          ],
          Flexible(
            child: Text(
              label,
              style: f14RegularGrey,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );

    if (height != null || width != null) {
      button = SizedBox(
        height: height,
        width: width,
        child: button,
      );
    }

    return button;
  }
}
