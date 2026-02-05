import 'package:flutter/material.dart';
import 'package:vfoods/core/helpers/exports.dart';

class DrawerLogoutButton extends StatelessWidget {
  const DrawerLogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: RoundedButton(
        onPressed: () {
          AuthController().logOut();
        },
        text: "   ${AppStrings.logout}",
        buttonTextStyle: f16BoldWhite,
        height: 50,
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        prefix: const Icon(Icons.logout, color: AppColors.white),
        borderRadius: 0,
        width: double.infinity,
      ),
    );
  }
}
