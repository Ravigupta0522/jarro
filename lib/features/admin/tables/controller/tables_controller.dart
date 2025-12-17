import 'package:vfoods/core/common/models/qr_model.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/table/create_table_request.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:dio/dio.dart' as dio;
import 'package:vfoods/features/admin/tables/widgets/add_table.dart';

class TablesController extends GetxController {
  final apiService = DioClient().apiService;

  RxList<TableModel> tableList = <TableModel>[].obs;
  Rx<TableModel?> selectedTable = Rx<TableModel?>(null);
  RxList<PlatformFile> selectedFiles = <PlatformFile>[].obs;

  TextEditingController tableNameCtrl = TextEditingController();
  TextEditingController locationCtrl = TextEditingController();
  TextEditingController searchTableCtrl = TextEditingController();
  TextEditingController pricePerHourCtrl = TextEditingController();
  Rx<String?> selectedStatus = Rx<String?>(AppStrings.available);
  RxBool loading = true.obs;
  RxInt capacity = 1.obs;
  RxString tableNamePreview = ''.obs;
  RxList<String> selectedAmenities = <String>[].obs;
  RxList<String> availableAmenities = [
    'AC',
    'WiFi',
    'TV',
    'Window View',
    'Private',
    'Outdoor',
  ].obs;
  RxList<String> statusList = [
    AppStrings.available,
    AppStrings.occupied,
    AppStrings.reserved,
  ].obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to table name changes for preview
    tableNameCtrl.addListener(() {
      tableNamePreview.value = tableNameCtrl.text;
    });
  }

  @override
  void onReady() {
    super.onReady();
    getTableList();
  }

  // Fetch tables
  void getTableList() async {
    try {
      loading.value = true;
      var res = await apiService.getTableList();
      tableList.assignAll(res.tables ?? []);
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading.value = false;
    }
  }

  // Create new table
  void createTable() async {
    Helpers.hideKeyboard();
    try {
      var request = CreateTableRequest(
        tableNumber: tableNameCtrl.text.trim(),
        qrCode: null,
        location: locationCtrl.text.trim(),
        status: selectedStatus.value ?? AppStrings.available,
        capacity: capacity.value,
        pricePerHour: pricePerHourCtrl.text.trim().isEmpty
            ? null
            : int.tryParse(pricePerHourCtrl.text.trim()),
        amenities: selectedAmenities.isEmpty ? null : selectedAmenities,
      );

      Helpers.showLoading();
      var res = await apiService.createTable(request);
      Helpers.dismissLoadingWidget();

      if (res.table != null) {
        tableList.add(res.table!);
        resetController();
        Get.back();
        Helpers.showSnackBar("Table created successfully!");
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  // Delete table
  void deleteTable(TableModel table) async {
    try {
      Helpers.showLoading();
      var res = await apiService.deleteTable(table.id!);
      Helpers.dismissLoadingWidget();

      tableList.removeWhere((t) => t.id == table.id);
      tableList.refresh();

      Helpers.showSnackBar(res.message ?? "Table deleted successfully!");
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  // Tap on table to edit
  void onEditTableTap(TableModel table) {
    selectedTable.value = table;

    // Fill UI form controllers
    tableNameCtrl.text = table.tableNumber ?? '';
    locationCtrl.text = table.location ?? '';
    selectedStatus.value = table.status ?? AppStrings.available;
    capacity.value = table.capacity ?? 1;
    pricePerHourCtrl.text = table.pricePerHour?.toString() ?? '';
    selectedAmenities.assignAll(table.amenities ?? []);

    // Navigate to Add/Edit screen
    Get.to(() => const AddTableScreen());
  }

  // Update table
  void editTable() async {
    if (selectedTable.value == null) return;

    try {
      Helpers.hideKeyboard();
      var request = CreateTableRequest(
        tableNumber: tableNameCtrl.text.trim(),
        qrCode: selectedTable.value!.qrCode,
        location: locationCtrl.text.trim(),
        status: selectedStatus.value ?? AppStrings.available,
        capacity: capacity.value,
        pricePerHour: pricePerHourCtrl.text.trim().isEmpty
            ? null
            : int.tryParse(pricePerHourCtrl.text.trim()),
        amenities: selectedAmenities.isEmpty ? null : selectedAmenities,
      );

      Helpers.showLoading();
      var res = await apiService.updateTable(selectedTable.value!.id!, request);
      Helpers.dismissLoadingWidget();

      if (res.table != null) {
        // Update in tableList
        int index =
            tableList.indexWhere((t) => t.id == selectedTable.value!.id);
        if (index != -1) tableList[index] = res.table!;

        tableList.refresh();

        resetController();
        Get.back();
        Helpers.showSnackBar("Table updated successfully!");
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

// Bulk upload function
  void createTableBulkUpload() async {
    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();
      List<dio.MultipartFile> files = await Future.wait(
        selectedFiles.map((file) async {
          return await dio.MultipartFile.fromFile(
            file.path!,
            filename: file.name,
          );
        }),
      );
      var res = await apiService.createTableBulkUpload(files);
      Helpers.dismissLoadingWidget();
      Get.back();
      selectedFiles.clear();
      Helpers.showSnackBar(res.message ?? "");
      getTableList(); // refresh list after bulk upload
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  // Reset form
  void resetController() {
    tableNameCtrl.clear();
    locationCtrl.clear();
    pricePerHourCtrl.clear();
    selectedStatus.value = AppStrings.available;
    capacity.value = 1;
    selectedAmenities.clear();
    selectedTable.value = null;
  }

  final qrModel = QrModel(data: 'Hello, world in QR form!').obs;

  void updateQrData(String newData) {
    qrModel.value = QrModel(data: newData);
  }
}
