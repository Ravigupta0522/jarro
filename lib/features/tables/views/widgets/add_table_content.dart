import 'package:vfoods/core/common/widgets/dropdown.dart';
import 'package:vfoods/core/common/widgets/numeric_capacity_picker.dart';
import 'package:vfoods/core/helpers/exports.dart';

class AddTableContent extends GetView<CategoriesController> {
  const AddTableContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      if (Helpers.isDesktop) const TopHeaderWidget(),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  AppStrings.addTables,
                  style: f22SemiboldPrimary,
                ),
                const Spacer(),
                SizedBox(
                    width: 100,
                    height: 30,
                    child: PrimaryButton(
                        onPressed: () {}, text: AppStrings.import))
              ],
            ),
            verticalSpace20,
            Wrap(
              alignment: Helpers.isDesktop
                  ? WrapAlignment.start
                  : WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 20,
              runSpacing: 20,
              children: [
                const AppTextField(
                  titleText: AppStrings.tableName,
                ),
                verticalSpace10,
                NumericCapacityPicker(
                  onChanged: (int value) {},
                  label: AppStrings.tableCapacity,
                ),
                // const AppTextField(
                //   titleText: AppStrings.tableCapacity,
                // ),
                verticalSpace10,
                const AppTextField(
                  titleText: AppStrings.tableLocation,
                  isRequired: false,
                ),
                verticalSpace10,
                const AppTextField(titleText: AppStrings.tableStatus),
                verticalSpace10,
                AppDropdown<String>(
                  titleText: 'Select Category',
                  hintText: 'Choose one',
                  items: ['Food', 'Drinks', 'Dessert'],
                  selectedItem: 'Food',
                  itemAsString: (e) => e,
                  onChanged: (val) {
                    // setState(() => selectedCategory = val);
                  },
                ),

                PrimaryButton(
                    onPressed: () {
                      Get.back();
                    },
                    text: AppStrings.save)
              ],
            )
          ],
        ),
      )
    ]);
  }
}
