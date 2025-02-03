import 'package:flutter/material.dart';
import 'package:vfoods/core/common/theme/colors.dart';
import 'package:vfoods/core/helpers/constants.dart';

const regular = FontWeight.w400;
const semiBold = FontWeight.w600;
const bold = FontWeight.w700;
const extraBold = FontWeight.w800;

const disabled = AppColors.disabledButtonTextColor;

const fwbold = TextStyle(fontWeight: extraBold);
const fwsemibold = TextStyle(fontWeight: semiBold);

const f10RegularBlack = DrivenTextStyle(10, regular, AppColors.black);
const f10RegularWhite = DrivenTextStyle(10, regular, AppColors.white);
const f10RegularGrey = DrivenTextStyle(10, regular, AppColors.grey);

const f12SemiboldBlack = DrivenTextStyle(12, semiBold, AppColors.black);
const f12SemiboldGrey = DrivenTextStyle(12, semiBold, AppColors.grey);
const f12SemiboldWhite = DrivenTextStyle(12, semiBold, AppColors.white);
const f12BoldBlack = DrivenTextStyle(12, bold, AppColors.black);
const f12BoldWhite = DrivenTextStyle(12, bold, AppColors.white);
const f12RegularBlack = DrivenTextStyle(12, regular, AppColors.black);
const f12RegularGrey = DrivenTextStyle(12, regular, AppColors.grey);

const f13RegularGrey = DrivenTextStyle(13, regular, AppColors.grey);
const f13RegularBlack = DrivenTextStyle(13, regular, AppColors.black);

const f14RegularBlack = DrivenTextStyle(14, regular, AppColors.black);

const f14SemiboldBlack = DrivenTextStyle(14, semiBold, AppColors.black);
const f14SemiboldDisabled = DrivenTextStyle(14, semiBold, disabled);
const f14SemiboldWhite = DrivenTextStyle(14, semiBold, AppColors.white);
const f14BoldWhite = DrivenTextStyle(14, bold, AppColors.white);
const f14SemiboldGrey = DrivenTextStyle(14, semiBold, AppColors.grey);
const f14SemiBoldWhite = DrivenTextStyle(14, semiBold, AppColors.white);
const f14BoldBlack = DrivenTextStyle(14, bold, AppColors.black);
const f14RegularGrey = DrivenTextStyle(14, regular, AppColors.grey);
const f14RegularLightGrey = DrivenTextStyle(14, regular, AppColors.lightGrey);
const f14RegularWhite = DrivenTextStyle(14, regular, AppColors.white);
const f14RegularRed = DrivenTextStyle(14, regular, AppColors.red);
const f14SemiBoldGreen = DrivenTextStyle(14, semiBold, AppColors.green);
const f14SemiBoldRed = DrivenTextStyle(14, semiBold, AppColors.red);
const f14BoldRed = DrivenTextStyle(14, bold, AppColors.red);
const f14RegularGreyBlue = DrivenTextStyle(14, regular, AppColors.greyBlue);

const f15RegularWhite = DrivenTextStyle(15, regular, AppColors.white);
const f15RegularBlack = DrivenTextStyle(15, regular, AppColors.black);

const f16RegularGrey = DrivenTextStyle(16, regular, AppColors.grey);
const f16RegularWhite = DrivenTextStyle(16, regular, AppColors.white);
const f16SemiBoldGrey = DrivenTextStyle(16, semiBold, AppColors.grey);
const f16SemiBoldWhite = DrivenTextStyle(16, semiBold, AppColors.white);
const f16RegularBlack = DrivenTextStyle(16, regular, AppColors.black);

const f24ExtraboldPrimary =
    DrivenTextStyle(24, extraBold, AppColors.primaryAmazon);

const f20RegularGrey = DrivenTextStyle(20, regular, AppColors.grey);

const f22SemiboldBlack = DrivenTextStyle(22, semiBold, AppColors.black);

const f26BoldWhite = DrivenTextStyle(26, bold, AppColors.white);

const f14SemiBoldLinkPrimary = DrivenTextStyle(14, semiBold, AppColors.primary,
    decoration: TextDecoration.underline);

const f16SemiBoldLink = DrivenTextStyle(16, semiBold, AppColors.primary,
    decoration: TextDecoration.underline);
const f16SemiBoldLinkTeal = DrivenTextStyle(16, semiBold, AppColors.primary,
    decoration: TextDecoration.underline);

const f16SemiBoldLinkWhite = DrivenTextStyle(16, semiBold, AppColors.white,
    decoration: TextDecoration.underline);
const f14SemiBoldLinkWhite = DrivenTextStyle(14, semiBold, AppColors.white,
    decoration: TextDecoration.underline);

const f14SemiboldPurpleUnderline = TextStyle(
  fontSize: 14,
  color: AppColors.brandPurple,
  fontFamily: AppConstants.fontFamily,
  decoration: TextDecoration.underline,
);

class DrivenTextStyle extends TextStyle {
  const DrivenTextStyle(
    double fontSize,
    FontWeight fontWeight,
    Color color, {
    TextDecoration decoration = TextDecoration.none,
    String fontFamily = AppConstants.fontFamily,
  }) : super(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          decoration: decoration,
          fontFamily: fontFamily,
        );
}
