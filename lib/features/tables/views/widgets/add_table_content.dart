import 'package:vfoods/core/common/widgets/import_file_widget.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/tables/tables_controller.dart';

class AddTableContent extends GetView<TablesController> {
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
                        onPressed: () {
                          Get.dialog(Dialog(
                            child: ImportFileWidget(
                              height: 300,
                              width: 300,
                              onConfirm: (p0) {
                                //         if (p0 != null) {
                                //   controller.selectedFiles.add(p0);
                                //   controller.createTableBulkUpload();
                                // }
                              },
                              allowedExtensions: const [
                                "xlsx",
                                "xls",
                              ],
                              isActionButtonRequired: true,
                              isFileDetailVisible: false,
                              title: AppStrings.importTablesExcel,
                            ),
                          ));
                        },
                        text: AppStrings.import))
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
                AppTextField(
                  titleText: AppStrings.tableName,
                  autoFocus: true,
                  textInputAction: TextInputAction.next,
                  hintText: AppStrings.tableName,
                  textEditingController: controller.tableNameCtrl,
                ),
                verticalSpace10,
                Obx(() => NumericCapacityPicker(
                      initialValue: controller.capacity.value,
                      onChanged: (int value) {
                        controller.capacity(value);
                      },
                      label: AppStrings.tableCapacity,
                    )),
                verticalSpace10,
                AppTextField(
                  titleText: AppStrings.tableLocation,
                  isRequired: false,
                  autoFocus: true,
                  textInputAction: TextInputAction.next,
                  hintText: AppStrings.tableName,
                  textEditingController: controller.locationCtrl,
                ),
                Obx(() => AppDropdown<String>(
                      titleText: AppStrings.tableStatus,
                      hintText: AppStrings.tableStatus,
                      items: controller.statusList,
                      enableSearch: false,
                      selectedItem: controller.selectedStatus.value,
                      itemAsString: (e) => e,
                      onChanged: (val) {
                        controller.selectedStatus(val);
                      },
                    )),
                verticalSpace10,
                PrimaryButton(
                    onPressed: () {
                      onSave();
                    },
                    text: AppStrings.save)
              ],
            )
          ],
        ),
      )
    ]);
  }

  void onSave() {
    if (validateTableForm()) {
      isEdit ? controller.editTable() : controller.createTable();
      // controller.createTable();
    }
  }

  bool get isEdit => controller.selectedTable.value != null;

  bool validateTableForm() {
    if (controller.tableNameCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar("Please enter table number");
      return false;
    }
    if (controller.selectedStatus.value == null ||
        controller.selectedStatus.value!.isEmpty) {
      Helpers.showSnackBar("Please select table status");
      return false;
    }

    return true;
  }
}
