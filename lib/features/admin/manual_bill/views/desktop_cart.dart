import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/desktop_bill_summary_widget.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/desktop_bottom_actions_widget.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/desktop_cart_list_widget.dart';

class DesktopCartWidget extends GetView<ManualBillController> {
  const DesktopCartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Make cart panel width responsive
    final screenWidth = Get.width;
    final cartWidth =
        screenWidth > 1400 ? 380.0 : (screenWidth > 1200 ? 340.0 : 320.0);

    return Container(
      width: cartWidth,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          left: BorderSide(color: AppColors.grey200, width: 1),
        ),
      ),
      child: Obx(() {
        if (controller.cart.isEmpty) {
          return EmptyStateWidget(
            imagePath: Assets.icons.emptyState.path,
            title: AppStrings.yourCartEmpty.tr,
            subtitle: AppStrings.yourCartEmptyMessage.tr,
            imageWidth: 200,
            imageHeight: 200,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                AppStrings.yourCart.tr,
                style: f16BoldBlack,
              ),
            ),
            const Expanded(child: DesktopCartListWidget()),
            const DesktopBillSummaryWidget(),
            const DesktopBottomActionsWidget(),
          ],
        );
      }),
    );
  }
}
