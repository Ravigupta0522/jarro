import 'package:flutter/material.dart';
import 'package:vfoods/core/common/theme/colors.dart';

const regular = FontWeight.w400;
const semiBold = FontWeight.w600;
const bold = FontWeight.w700;
const extraBold = FontWeight.w800;

const disabled = AppColors.disabledButtonTextColor;

const fwbold = TextStyle(fontWeight: extraBold);
const fwsemibold = TextStyle(fontWeight: semiBold);

class AppTextStyle extends TextStyle {
  const AppTextStyle(
    double fontSize,
    FontWeight fontWeight,
    Color color, {
    TextDecoration super.decoration = TextDecoration.none,
    super.fontFamily,
    super.height,
  }) : super(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
        );
}

// ==================== FONT SIZE 9 ====================
const f9RegularWhite = AppTextStyle(9, FontWeight.w500, AppColors.white);
const f9RegularBlack = AppTextStyle(9, regular, AppColors.black);

const f9SemiboldGrey = AppTextStyle(9, semiBold, AppColors.grey);

// ==================== FONT SIZE 10 ====================
const f10RegularBlack = AppTextStyle(10, regular, AppColors.black);
const f10RegularWhite = AppTextStyle(10, regular, AppColors.white);
const f10boldWhite = AppTextStyle(10, bold, AppColors.white);
const f10BoldBlack = AppTextStyle(10, bold, AppColors.black);
const f10RegularGrey = AppTextStyle(10, regular, AppColors.grey);
const f10SemiboldGrey = AppTextStyle(10, semiBold, AppColors.grey);

// ==================== FONT SIZE 11 ====================
const f11SemiboldWhite = AppTextStyle(11, semiBold, AppColors.white);
const f11BoldWhite = AppTextStyle(11, bold, AppColors.white);
const f11BoldBlack = AppTextStyle(11, bold, AppColors.black);
const f11MediumPrimary = AppTextStyle(11, FontWeight.w500, AppColors.primary);
const f11SemiboldGrey = AppTextStyle(11, semiBold, AppColors.grey);
const f11SemiboldPrimary = AppTextStyle(11, semiBold, AppColors.primary);

// ==================== FONT SIZE 12 ====================
const f12RegularBlack = AppTextStyle(12, regular, AppColors.black);
const f12RegularWhite = AppTextStyle(12, regular, AppColors.white);
const f12RegularGrey = AppTextStyle(12, regular, AppColors.grey);

const f12SemiboldBlack = AppTextStyle(12, semiBold, AppColors.black);

const f12SemiboldBlack54 = AppTextStyle(12, semiBold, AppColors.black54);
const f12SemiboldGrey = AppTextStyle(12, semiBold, AppColors.grey);
const f12SemiboldWhite = AppTextStyle(12, semiBold, AppColors.white);
const f12SemiboldGreen = AppTextStyle(12, semiBold, AppColors.green);
const f12SemiboldPrimary = AppTextStyle(12, semiBold, AppColors.primary);

const f12BoldBlack = AppTextStyle(12, bold, AppColors.black);
const f12BoldGreen = AppTextStyle(12, bold, AppColors.green);
const f12BoldWhite = AppTextStyle(12, bold, AppColors.white);
const f12BoldGrey = AppTextStyle(12, bold, AppColors.grey);
const f12BoldPrimary = AppTextStyle(12, bold, AppColors.primary);
const f12BoldGrey600 = AppTextStyle(12, bold, AppColors.grey600);
const f12BoldOrange = AppTextStyle(12, bold, AppColors.orange);

// ==================== FONT SIZE 13 ====================
const f13RegularBlack = AppTextStyle(13, regular, AppColors.black);
const f13RegularGrey = AppTextStyle(13, regular, AppColors.grey);
const f13RegularWhite = AppTextStyle(13, regular, AppColors.white);
const f13BoldWhite = AppTextStyle(13, bold, AppColors.white);
const f13BoldBlack = AppTextStyle(13, bold, AppColors.black);
const f13BoldGreen = AppTextStyle(13, bold, AppColors.green);
const f13SemiBoldPrimary = AppTextStyle(13, semiBold, AppColors.primary);
const f13SemiboldWhite = AppTextStyle(13, semiBold, AppColors.white);

// ==================== FONT SIZE 14 ====================
const f14RegularBlack = AppTextStyle(14, regular, AppColors.black);
const f14RegularBlack54 = AppTextStyle(14, regular, AppColors.black54);
const f14RegularGrey = AppTextStyle(14, regular, AppColors.grey);
const f14RegularPrimary = AppTextStyle(14, regular, AppColors.primary);
const f14RegularLightGrey = AppTextStyle(14, regular, AppColors.lightGrey);
const f14RegularWhite = AppTextStyle(14, regular, AppColors.white);
const f14RegularGreen = AppTextStyle(14, regular, AppColors.green);
const f14RegularRed = AppTextStyle(14, regular, AppColors.red);
const f14RegularGreyBlue = AppTextStyle(14, regular, AppColors.greyBlue);

const f14SemiboldBlack = AppTextStyle(14, semiBold, AppColors.black);
const f14SemiboldDisabled = AppTextStyle(14, semiBold, disabled);
const f14SemiboldWhite = AppTextStyle(14, semiBold, AppColors.white);
const f14SemiBoldWhite = AppTextStyle(14, semiBold, AppColors.white);
const f14SemiBoldGreen = AppTextStyle(14, semiBold, AppColors.green);
const f14SemiBoldRed = AppTextStyle(14, semiBold, AppColors.red);
const f14SemiboldGrey = AppTextStyle(14, semiBold, AppColors.grey); // <-- Added

const f14BoldBlack = AppTextStyle(14, bold, AppColors.black);
const f14BoldBlack60 = AppTextStyle(14, bold, AppColors.black60);
const f14BoldWhite = AppTextStyle(14, bold, AppColors.white);
const f14BoldPrimary = AppTextStyle(14, bold, AppColors.primary);
const f14BoldGrey = AppTextStyle(14, bold, AppColors.grey);
const f14BoldGrey400 = AppTextStyle(14, bold, AppColors.grey600);
const f14BoldRed = AppTextStyle(14, bold, AppColors.red);

// ==================== FONT SIZE 15 ====================
const f15RegularWhite = AppTextStyle(15, regular, AppColors.white);
const f15RegularBlack = AppTextStyle(15, regular, AppColors.black);
const f15BoldBlack = AppTextStyle(15, bold, AppColors.black);
const f15RegularGrey = AppTextStyle(15, regular, AppColors.grey);
const f15BoldWhite = AppTextStyle(15, bold, AppColors.white);
const f15BoldPrimary = AppTextStyle(15, bold, AppColors.primary);

// ==================== FONT SIZE 16 ====================
const f16RegularBlack = AppTextStyle(16, regular, AppColors.black);
const f16RegularWhite = AppTextStyle(16, regular, AppColors.white);
const f16RegularGrey = AppTextStyle(16, regular, AppColors.grey);
const f16RegularRed = AppTextStyle(16, regular, AppColors.red);

const f16SemiBoldWhite = AppTextStyle(16, semiBold, AppColors.white);
const f16SemiBoldGrey = AppTextStyle(16, semiBold, AppColors.grey);
const f16SemiboldBlack = AppTextStyle(16, semiBold, AppColors.black);

const f16BoldBlack = AppTextStyle(16, bold, AppColors.black);
const f16BoldGreen = AppTextStyle(16, bold, AppColors.green);
const f16BoldBlack54 = AppTextStyle(16, bold, AppColors.black54);
const f16BoldPrimary = AppTextStyle(16, bold, AppColors.primary);
const f16BoldGrey = AppTextStyle(16, bold, AppColors.grey);
const f16BoldWhite = AppTextStyle(16, bold, AppColors.white);

// ==================== FONT SIZE 17 ====================
const f17BoldWhite = AppTextStyle(17, bold, AppColors.white);

const f16SemiBoldLink = AppTextStyle(16, semiBold, AppColors.primary,
    decoration: TextDecoration.underline);

const f16SemiBoldLinkTeal = AppTextStyle(16, semiBold, AppColors.primary,
    decoration: TextDecoration.underline);

const f16SemiBoldLinkWhite = AppTextStyle(
  16,
  semiBold,
  AppColors.white,
  decoration: TextDecoration.underline,
);

// ==================== FONT SIZE 18 ====================
const f18RegularWhite = AppTextStyle(18, regular, AppColors.white);
const f18RegularBlack = AppTextStyle(18, regular, AppColors.black);
const f18BoldBlack = AppTextStyle(18, bold, AppColors.black);
const f18BoldPrimary = AppTextStyle(18, bold, AppColors.primary);
const f18BoldWhite = AppTextStyle(18, bold, AppColors.white);
const f18BoldGreen = AppTextStyle(18, bold, AppColors.green);
const f18BoldGrey = AppTextStyle(18, bold, AppColors.grey);

// ==================== FONT SIZE 20 ====================
const f20RegularGrey = AppTextStyle(20, regular, AppColors.grey);
const f20RegularWhite = AppTextStyle(20, regular, AppColors.white);
const f20BoldBlack = AppTextStyle(20, bold, AppColors.black);
const f20BoldWhite = AppTextStyle(20, bold, AppColors.white);
const f20BoldGrey = AppTextStyle(20, bold, AppColors.grey);
const f20BoldPrimary = AppTextStyle(20, bold, AppColors.primary);
const f20BoldOrange = AppTextStyle(20, bold, AppColors.orange);

// ==================== FONT SIZE 22 ====================
const f22SemiboldBlack = AppTextStyle(22, semiBold, AppColors.black);
const f22SemiboldPrimary = AppTextStyle(22, semiBold, AppColors.primary);
const f22BoldWhite = AppTextStyle(22, bold, AppColors.white);

// ==================== FONT SIZE 24 ====================
const f24ExtraboldPrimary =
    AppTextStyle(24, extraBold, AppColors.primaryAmazon);
const f24BoldGrey = AppTextStyle(24, bold, AppColors.grey);
const f24BoldBlack = AppTextStyle(24, bold, AppColors.black);
const f24BoldWhite = AppTextStyle(24, bold, AppColors.white);

// ==================== FONT SIZE 26 ====================
const f26BoldWhite = AppTextStyle(26, bold, AppColors.white);
const f26BoldBlack = AppTextStyle(26, bold, AppColors.black);

// ==================== FONT SIZE 30 ====================
const f30BoldBlack = AppTextStyle(30, bold, AppColors.black);
const f30BoldWhite = AppTextStyle(30, bold, AppColors.white);
const f32BoldWhite = AppTextStyle(32, bold, AppColors.white);
const f32BoldBlack = AppTextStyle(32, bold, AppColors.black);
const f38BoldWhite = AppTextStyle(38, bold, AppColors.white);

// ==================== FONT SIZE 36 ====================
const f36BoldBlack = AppTextStyle(36, bold, AppColors.black);
// ==================== FONT SIZE 40 ====================
const f40BoldBlack = AppTextStyle(40, bold, AppColors.black);

const f48BoldBlack = AppTextStyle(48, bold, AppColors.black);
