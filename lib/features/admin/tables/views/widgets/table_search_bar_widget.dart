import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/views/widgets/add_table.dart';

class TableSearchBarWidget extends StatelessWidget {
  const TableSearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: AppTextField(
            hintText: AppStrings.categoryTextfield,
            hintStyle: f14RegularLightGrey,
            suffixIcon: Icons.search,
            suffixIconColor: Colors.grey,
          ),
        ),
        horizontalSpace10,
        ActionButtonWidget(
          onPressed: () {
            // controller.resetController();
            Get.to(() => const AddTableScreen());
          },
          buttonText: AppStrings.addTables,
        ),
      ],
    );
  }
}
