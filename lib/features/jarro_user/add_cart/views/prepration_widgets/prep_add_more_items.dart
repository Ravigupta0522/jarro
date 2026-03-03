import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/order_history_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_widgets/prep_card.dart';

class PrepAddMoreItems extends StatelessWidget {
  final OrderHistoryController controller;

  const PrepAddMoreItems({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return prepCard(
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              final userOrderController = Get.find<UserOrderController>();
              final latestOrder = controller.orderHistory.first;
              final correctParentOrderId =
                  latestOrder.parentOrderId ?? latestOrder.id;
              userOrderController.parentOrderId.value = correctParentOrderId;
              Get.close(1);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_circle,
                      color: AppColors.primary, size: 24),
                  horizontalSpace10,
                  Expanded(
                    child: Text(
                      AppStrings.addMoreItems,
                      style: f16BoldBlack.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios,
                      size: 16, color: AppColors.primary.withOpacity(0.7)),
                ],
              ),
            ),
          ),
          verticalSpace5,
          Row(
            children: [
              const Icon(Icons.info_outline, size: 18, color: Colors.grey),
              horizontalSpace8,
              const Expanded(
                child: Text(AppStrings.addMoreItemsInfo, style: f14RegularGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
