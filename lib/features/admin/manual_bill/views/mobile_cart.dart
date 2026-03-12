import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/manual_bill/controller/manual_bill_controller.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/mobile_bill_summary_widget.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/mobile_bottom_actions_widget.dart';
import 'package:vfoods/features/admin/manual_bill/views/widgets/mobile_cart_list_widget.dart';

class MobileCartScreen extends GetView<ManualBillController> {
  const MobileCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.white,
      body: Obx(() {
        if (controller.cart.isEmpty) {
          return Center(
            child: EmptyStateWidget(
              imagePath: Assets.icons.emptyState.path,
              title: AppStrings.noItemFound.tr,
            ),
          );
        }

        return const CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: MobileCartListWidget(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Divider(height: 1),
                  MobileBillSummaryWidget(),
                  MobileBottomActionsWidget(),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
