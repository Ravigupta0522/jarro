import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class CartInstructionsButton extends StatelessWidget {
  final UserOrderController controller;
  const CartInstructionsButton({super.key, required this.controller});

  void _showBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(AppStrings.addInstructions, style: f18BoldBlack),
            verticalSpace10,
            AppTextField(
              textEditingController: controller.instructionCntr,
              hintText: AppStrings.writeInstructions,
              titleText: AppStrings.instructions,
              maxLines: 5,
            ),
            verticalSpace20,
            Row(
              children: [
                Expanded(
                  child: OutlinedPrimaryButton(
                    borderColor: AppColors.green,
                    text: AppStrings.clear,
                    onPressed: () {
                      controller.instructionCntr.clear();
                      controller.updateUI.toggle();
                      Get.back();
                    },
                  ),
                ),
                horizontalSpace10,
                Expanded(
                  child: PrimaryButton(
                    backgroundColor: AppColors.green,
                    text: AppStrings.save,
                    onPressed: () {
                      Get.back();
                      controller.updateUI.toggle();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      controller.updateUI.value;
      if (controller.instructionCntr.text.trim().isEmpty) {
        return Row(
          children: [
            OutlinedActionButton(
              label: AppStrings.addNote,
              icon: Icons.note_add_outlined,
              onPressed: _showBottomSheet,
            ),
          ],
        );
      }

      return GestureDetector(
        onTap: _showBottomSheet,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.noteForRestaurant,
                  style: f14BoldBlack.copyWith(color: AppColors.black60)),
              verticalSpace5,
              Text(controller.instructionCntr.text,
                  style: f14RegularGrey,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      );
    });
  }
}
