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

const f10RegularBlack = AppTextStyle(10, regular, AppColors.black);
const f10RegularWhite = AppTextStyle(10, regular, AppColors.white);

const f10boldWhite = AppTextStyle(10, bold, AppColors.white);

const f10RegularGrey = AppTextStyle(10, regular, AppColors.grey);

const f12SemiboldBlack = AppTextStyle(12, semiBold, AppColors.black);
const f12SemiboldGrey = AppTextStyle(12, semiBold, AppColors.grey);
const f12SemiboldWhite = AppTextStyle(12, semiBold, AppColors.white);
const f12BoldBlack = AppTextStyle(12, bold, AppColors.black);
const f12BoldWhite = AppTextStyle(12, bold, AppColors.white);
const f12RegularBlack = AppTextStyle(12, regular, AppColors.black);
const f12RegularWhite = AppTextStyle(12, regular, AppColors.white);
const f12RegularGrey = AppTextStyle(12, regular, AppColors.grey);

const f13RegularGrey = AppTextStyle(13, regular, AppColors.grey);
const f13RegularBlack = AppTextStyle(13, regular, AppColors.black);

const f14RegularBlack = AppTextStyle(14, regular, AppColors.black);

const f14SemiboldBlack = AppTextStyle(14, semiBold, AppColors.black);
const f14SemiboldDisabled = AppTextStyle(14, semiBold, disabled);
const f14SemiboldWhite = AppTextStyle(14, semiBold, AppColors.white);
const f14BoldWhite = AppTextStyle(14, bold, AppColors.white);
const f14SemiboldGrey = AppTextStyle(14, semiBold, AppColors.grey);
const f14SemiBoldWhite = AppTextStyle(14, semiBold, AppColors.white);
const f14BoldBlack = AppTextStyle(14, bold, AppColors.black);
const f14BoldPrimary = AppTextStyle(14, bold, AppColors.primary);
const f14RegularGrey = AppTextStyle(14, regular, AppColors.grey);
const f14BoldGrey = AppTextStyle(14, bold, AppColors.grey);
const f14RegularLightGrey = AppTextStyle(14, regular, AppColors.lightGrey);
const f14RegularWhite = AppTextStyle(14, regular, AppColors.white);
const f14RegularGreen = AppTextStyle(14, regular, AppColors.green);
const f14RegularRed = AppTextStyle(14, regular, AppColors.red);
const f14SemiBoldGreen = AppTextStyle(14, semiBold, AppColors.green);
const f14SemiBoldRed = AppTextStyle(14, semiBold, AppColors.red);
const f14BoldRed = AppTextStyle(14, bold, AppColors.red);
const f14RegularGreyBlue = AppTextStyle(14, regular, AppColors.greyBlue);

const f15RegularWhite = AppTextStyle(15, regular, AppColors.white);
const f15RegularBlack = AppTextStyle(15, regular, AppColors.black);

const f16RegularGrey = AppTextStyle(16, regular, AppColors.grey);
const f16RegularWhite = AppTextStyle(16, regular, AppColors.white);
const f16SemiBoldGrey = AppTextStyle(16, semiBold, AppColors.grey);
const f16BoldBoldGrey = AppTextStyle(16, bold, AppColors.grey);
const f16BoldBoldWhite = AppTextStyle(16, bold, AppColors.white);
const f16BoldBlack = AppTextStyle(16, bold, AppColors.black);
const f16BoldPrimary = AppTextStyle(16, bold, AppColors.primary);

const f16SemiBoldWhite = AppTextStyle(16, semiBold, AppColors.white);
const f16RegularBlack = AppTextStyle(16, regular, AppColors.black);

const f16RegularRed = AppTextStyle(16, regular, AppColors.red);

const f18RegularWhite = AppTextStyle(18, regular, AppColors.white);
const f18BoldBlack = AppTextStyle(18, bold, AppColors.black);
const f18BoldPrimary = AppTextStyle(18, bold, AppColors.primary);
const f18BoldWhite = AppTextStyle(18, bold, AppColors.white);
const f18BoldGreen = AppTextStyle(18, bold, AppColors.green);

const f24ExtraboldPrimary =
    AppTextStyle(24, extraBold, AppColors.primaryAmazon);

const f20RegularGrey = AppTextStyle(20, regular, AppColors.grey);
const f20BoldBlack = AppTextStyle(20, bold, AppColors.black);
const f20BoldWhite = AppTextStyle(20, bold, AppColors.white);

const f22SemiboldBlack = AppTextStyle(22, semiBold, AppColors.black);
const f22SemiboldPrimary = AppTextStyle(22, semiBold, AppColors.primary);

const f26BoldWhite = AppTextStyle(26, bold, AppColors.white);
const f26BoldBlack = AppTextStyle(26, bold, AppColors.black);

const f30BoldBlack = AppTextStyle(30, bold, AppColors.black);

const f40BoldBlack = AppTextStyle(40, bold, AppColors.black);

const f48BoldBlack = AppTextStyle(40, bold, AppColors.black);

const f14SemiBoldLinkPrimary = AppTextStyle(14, semiBold, AppColors.primary,
    decoration: TextDecoration.underline);

const f16SemiBoldLink = AppTextStyle(16, semiBold, AppColors.primary,
    decoration: TextDecoration.underline);
const f16SemiBoldLinkTeal = AppTextStyle(16, semiBold, AppColors.primary,
    decoration: TextDecoration.underline);

const f16SemiBoldLinkWhite = AppTextStyle(16, semiBold, AppColors.white,
    decoration: TextDecoration.underline);
const f14SemiBoldLinkWhite = AppTextStyle(14, semiBold, AppColors.white,
    decoration: TextDecoration.underline);

const f14SemiboldPurpleUnderline = TextStyle(
  fontSize: 14,
  color: AppColors.brandPurple,
  fontFamily: AppConstants.fontFamily,
  decoration: TextDecoration.underline,
);

class AppTextStyle extends TextStyle {
  const AppTextStyle(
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
