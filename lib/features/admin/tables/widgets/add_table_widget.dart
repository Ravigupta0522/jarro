import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/tables/controller/tables_controller.dart';
import 'package:vfoods/features/admin/tables/widgets/table_visual_widget.dart';

class AddTableContent extends GetView<TablesController> {
  const AddTableContent({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                children: [
                  if (Helpers.isDesktop) const AdminHeaderWidget(),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppStrings.addTables,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            // const Spacer(),
                            // _importButton()
                          ],
                        ),
                        verticalSpace20,
                        // Split view: Form on left, Preview on right
                        Helpers.isDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Form Section
                                  Expanded(
                                    flex: 2,
                                    child: _buildFormFields(),
                                  ),
                                  const SizedBox(width: 40),
                                  // Preview Section
                                  Expanded(
                                    flex: 1,
                                    child: _buildPreview(),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  _buildFormFields(),
                                  verticalSpace20,
                                  _buildPreview(),
                                ],
                              ),
                      ],
                    ),
                  )
                ]);
          },
        ),
      ),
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

  // SizedBox _importButton() {
  //   return SizedBox(
  //       width: 100,
  //       height: 30,
  //       child: PrimaryButton(
  //           onPressed: () {
  //             if (Helpers.isRequiredPlatformForExcelUpload) {
  //               Get.dialog(
  //                 Dialog(
  //                   child: ImportFileWidget(
  //                     height: 300,
  //                     width: 300,
  //                     onConfirm: (p0) {
  //                       if (p0 != null) {
  //                         controller.selectedFiles.add(p0);
  //                         controller.createTableBulkUpload();
  //                       }
  //                     },
  //                     allowedExtensions: const [
  //                       "xlsx",
  //                       "xls",
  //                     ],
  //                     isActionButtonRequired: true,
  //                     isFileDetailVisible: false,
  //                     title: AppStrings.importTablesExcel,
  //                   ),
  //                 ),
  //               );
  //             }
  //           },
  //           text: AppStrings.import));
  // }

  Widget _buildFormFields() {
    return Wrap(
      alignment: WrapAlignment.start,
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
        _pricePerHour(),
        verticalSpace10,
        _amenities(),
        verticalSpace10,
        _onSaveButton()
      ],
    );
  }

  Widget _buildPreview() {
    return Obx(() => TableVisualWidget(
          capacity: controller.capacity.value,
          tableNumber: controller.tableNamePreview.value.isEmpty
              ? AppStrings.tablePreview
              : controller.tableNamePreview.value,
          status: controller.selectedStatus.value ?? AppStrings.available,
        ));
  }

  void onSave() {
    if (validateTableForm()) {
      isEdit ? controller.editTable() : controller.createTable();
    }
  }

  bool get isEdit => controller.selectedTable.value != null;

  AppTextField _pricePerHour() {
    return AppTextField(
      titleText: AppStrings.pricePerHourOptional,
      isRequired: false,
      textInputAction: TextInputAction.next,
      hintText: AppStrings.enterPricePerHour,
      keyboardType: TextInputType.number,
      textEditingController: controller.pricePerHourCtrl,
    );
  }

  Widget _amenities() {
    return SizedBox(
      width: Helpers.isDesktop ? 300 : double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.amenitiesOptional, style: f14BoldBlack),
          const SizedBox(height: 8),
          Obx(() => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.availableAmenities.map((amenity) {
                  final isSelected =
                      controller.selectedAmenities.contains(amenity);
                  return FilterChip(
                    label: Text(amenity),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        controller.selectedAmenities.add(amenity);
                      } else {
                        controller.selectedAmenities.remove(amenity);
                      }
                    },
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    checkmarkColor: AppColors.primary,
                  );
                }).toList(),
              )),
        ],
      ),
    );
  }

  bool validateTableForm() {
    if (controller.tableNameCtrl.text.trim().isEmpty) {
      Helpers.showSnackBar(AppStrings.pleaseEnterTableNumber);
      return false;
    }
    if (controller.selectedStatus.value == null ||
        controller.selectedStatus.value!.isEmpty) {
      Helpers.showSnackBar(AppStrings.pleaseSelectTableStatus);
      return false;
    }
    if (controller.capacity.value < 1) {
      Helpers.showSnackBar(AppStrings.pleaseEnterValidCapacity);
      return false;
    }
    // if (controller.selectedAmenities.isEmpty) {
    //   Helpers.showSnackBar("Please select at least one amenity");
    //   return false;
    // }

    return true;
  }
}
