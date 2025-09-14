import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/table/create_table_request.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:dio/dio.dart' as dio;

class AdminTablesController extends GetxController {
  final apiService = DioClient().apiService;
  RxList<TableModel> tableList = RxList.empty();
  RxList<PlatformFile> selectedFiles = <PlatformFile>[].obs;
  Rx<TableModel?> selectedTable = Rx<TableModel?>(null);
  RxBool loading = true.obs;
  TextEditingController tableNameCtrl = TextEditingController();
  TextEditingController locationCtrl = TextEditingController();
  Rx<String?> selectedStatus = Rx<String?>(AppStrings.available);
  RxList<String> statusList = [
    AppStrings.available,
    AppStrings.inactive,
    AppStrings.occupied,
    AppStrings.reserved,
  ].obs;
  RxInt capacity = 1.obs;
  RxList<TableModel> filteredTableList = RxList.empty();
  var searchQuery = ''.obs;
  @override
  void onReady() {
    super.onReady();
    getTableList();
  }

  void getTableList() async {
    try {
      loading(true);
      var res = await apiService.getTableList();
      tableList(res.tables);
      filteredTableList.assignAll(tableList);
      loading(false);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }

  void filterTables(String query) {
    final search = query.toLowerCase().trim(); // lowercase + trim spaces

    if (search.isEmpty) {
      filteredTableList.assignAll(tableList);
    } else {
      filteredTableList.assignAll(tableList.where((table) {
        final tableNumber = table.tableNumber?.toLowerCase().trim() ?? '';
        final location = table.location?.toLowerCase().trim() ?? '';
        return tableNumber.contains(search) || location.contains(search);
      }).toList());
    }

    // Debug print to see exactly what's filtered
    print("Search Query: $search");
    print(
        "Filtered Tables: ${filteredTableList.map((e) => e.tableNumber).toList()}");
  }

  void createTable() async {
    Helpers.hideKeyboard();
    try {
      // Create a request with values from your controllers and observables
      var request = CreateTableRequest(
        tableNumber: tableNameCtrl.text.trim(),
        qrCode: null,
        location: locationCtrl.text.trim(),
        status: selectedStatus.value ?? AppStrings.available,
        capacity: capacity.value,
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

  void resetController() {
    tableNameCtrl.clear();
    locationCtrl.clear();
    selectedStatus.value = null;
    capacity.value = 1;
  }

  void deleteTable(TableModel table) async {
    try {
      Helpers.showLoading();
      var res = await apiService.deleteTable(table.id!);
      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar(res.message ?? AppStrings.success);
      tableList.remove(table);
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  void editTable() async {
    try {
      Helpers.hideKeyboard();

      var request = CreateTableRequest(
        tableNumber: tableNameCtrl.text.trim(),
        qrCode: selectedTable.value?.qrCode,
        location: locationCtrl.text.trim(),
        status: selectedStatus.value ?? AppStrings.available,
        capacity: capacity.value,
      );
      Helpers.showLoading();

      var res = await apiService.updateTable(selectedTable.value!.id!, request);
      Helpers.dismissLoadingWidget();

      if (res.table != null) {
        var index = tableList
            .indexWhere((element) => element.id == selectedTable.value!.id);

        if (index != -1) {
          tableList[index] = res.table!;
          tableList.refresh(); // <-- ye line add kar do, UI update ho jaayega
        }

        // Agar filtered list use ho rahi hai search ke liye
        var filteredIndex = filteredTableList
            .indexWhere((element) => element.id == selectedTable.value!.id);
        if (filteredIndex != -1) {
          filteredTableList[filteredIndex] = res.table!;
          filteredTableList.refresh(); // <-- filtered list ke liye bhi refresh
        }

        resetController();
        Get.back();
        Helpers.showSnackBar(AppStrings.tableUpdatedSuccess);
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  void createTableBulkUpload() async {
    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();
      List<dio.MultipartFile> file = await Future.wait(
        selectedFiles.map((file) async {
          return await dio.MultipartFile.fromFile(
            file.path!,
            filename: file.name,
          );
        }).toList(),
      );
      var res = await apiService.createTableBulkUpload(
        file,
      );
      Helpers.dismissLoadingWidget();
      Get.back();
      selectedFiles.clear();
      Helpers.showSnackBar(res.message ?? "");
      getTableList();
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }
}
