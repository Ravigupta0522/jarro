import 'package:vfoods/core/common/widgets/import_file_widget.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';

class AddTableContent extends GetView<TablesController> {
  const AddTableContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(children: [
        if (Helpers.isDesktop) const AdminHeaderWidget(),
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
                  _importButton()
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
                  _tableName(),
                  verticalSpace10,
                  _capacity(),
                  verticalSpace10,
                  _location(),
                  _status(),
                  verticalSpace10,
                  _onSaveButton()
                ],
              )
            ],
          ),
        )
      ]),
    );
  }

  PrimaryButton _onSaveButton() {
    return PrimaryButton(
        onPressed: () {
          onSave();
        },
        text: AppStrings.save);
  }

  Obx _status() {
    return Obx(() => AppDropdown<String>(
          titleText: AppStrings.tableStatus,
          hintText: AppStrings.tableStatus,
          items: controller.statusList,
          enableSearch: false,
          selectedItem: controller.selectedStatus.value,
          itemAsString: (e) => e,
          onChanged: (val) {
            controller.selectedStatus(val);
          },
        ));
  }

  AppTextField _location() {
    return AppTextField(
      titleText: AppStrings.location,
      isRequired: false,
      autoFocus: true,
      textInputAction: TextInputAction.next,
      hintText: AppStrings.tableName,
      textEditingController: controller.locationCtrl,
    );
  }

  Obx _capacity() {
    return Obx(() => NumericCapacityPicker(
          initialValue: controller.capacity.value,
          onChanged: (int value) {
            controller.capacity(value);
          },
          isRequired: true,
          label: AppStrings.capacity,
        ));
  }

  AppTextField _tableName() {
    return AppTextField(
      titleText: AppStrings.tableName,
      autoFocus: true,
      textInputAction: TextInputAction.next,
      hintText: AppStrings.tableName,
      textEditingController: controller.tableNameCtrl,
    );
  }

  SizedBox _importButton() {
    return SizedBox(
        width: 100,
        height: 30,
        child: PrimaryButton(
            onPressed: () {
              if (Helpers.isRequiredPlatformForExcelUpload) {
                Get.dialog(
                  Dialog(
                    child: ImportFileWidget(
                      height: 300,
                      width: 300,
                      onConfirm: (p0) {
                        if (p0 != null) {
                          controller.selectedFiles.add(p0);
                          controller.createTableBulkUpload();
                        }
                      },
                      allowedExtensions: const [
                        "xlsx",
                        "xls",
                      ],
                      isActionButtonRequired: true,
                      isFileDetailVisible: false,
                      title: AppStrings.importTablesExcel,
                    ),
                  ),
                );
              }
            },
            text: AppStrings.import));
  }

  void onSave() {
    if (validateTableForm()) {
      isEdit ? controller.editTable() : controller.createTable();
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
