import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vfoods/core/helpers/exports.dart';
import '../../../dashboard/controller/dashboard_controller.dart';
import '../admin_dashboard.dart';

class DrawerLogo extends GetWidget<DashboardController> {
  const DrawerLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        controller.selectedScreen(HomeScreenType.dashboard);
        Get.offAll(() => const AdminDashboardScreen());
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Center(
          child: Text(
            AppStrings.appName,
            style: GoogleFonts.righteous(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
              letterSpacing: 2,
              shadows: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.6),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
