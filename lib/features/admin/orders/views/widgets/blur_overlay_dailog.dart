import 'package:blur/blur.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/subscription/controller/subscription_controller.dart';
import 'package:vfoods/features/admin/subscription/subscription.dart';

Widget blurOverlay() {
  return Positioned.fill(
    child: Stack(
      children: [
        AbsorbPointer(
          child: Blur(
            blur: 8,
            blurColor: AppColors.black,
            colorOpacity: 0.25,
            child: Container(color: AppColors.transparent),
          ),
        ),
        Center(
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🔐 Icon Badge
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.subscriptions_outlined,
                    size: 48,
                    color: Colors.orange,
                  ),
                ),

                verticalSpace16,

                // Title
                const Text(
                  "Subscription Inactive",
                  style: f20BoldBlack,
                  textAlign: TextAlign.center,
                ),

                verticalSpace8,

                // Message
                const Text(
                  "Your subscription is currently inactive.\n"
                  "Please activate your plan to continue using all features.\n"
                  "Contact our support team.",
                  style: f14RegularGrey,
                  textAlign: TextAlign.center,
                ),

                verticalSpace16,
                const Divider(height: 1),
                verticalSpace16,

                // Company Info
                Column(
                  children: [
                    Text(
                      AppStrings.companyName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    verticalSpace4,
                    Text(
                      AppStrings.companyContact,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),

                verticalSpace20,

                SizedBox(
                    width: double.infinity,
                    child: RoundedButton(
                        onPressed: () {
                          // Update selected screen in dashboard controller
                          Get.find<DashboardController>()
                              .selectedScreen(HomeScreenType.subscription);
                          Get.off(() => const SubscriptionScreen(),
                              binding: BindingsBuilder.put(
                                  () => SubscriptionController()));
                        },
                        text: "View Subscription Plans",
                        width: double.infinity,
                        height: 50,
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
