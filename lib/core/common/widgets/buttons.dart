import 'package:vfoods/core/common/theme/colors.dart';
import 'package:vfoods/core/common/theme/textstyle.dart';
import 'package:vfoods/core/helpers/exports.dart';

class PrimaryButton extends RoundedButton {
  const PrimaryButton({
    required VoidCallback? onPressed,
    required String text,
    TextStyle? buttonTextStyle,
    Color backgroundColor = AppColors.primary,
    Color foregroundColor = AppColors.white,
    final IconData? rightIcon,
    double? borderRadius,
    super.key,
  }) : super(
          onPressed: onPressed,
          text: text,
          height: 48,
          buttonTextStyle: buttonTextStyle,
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          rightIcon: rightIcon,
          borderRadius: borderRadius,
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

  const RoundedButton({
    required this.onPressed,
    required this.text,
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
    return Semantics(
        container: true,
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
