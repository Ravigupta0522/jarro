import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/table/create_table_request.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:dio/dio.dart' as dio;

class TablesController extends GetxController {
  final apiService = DioClient().apiService;
  RxList<TableModel> tableList = RxList.empty();
  RxList<PlatformFile> selectedFiles = <PlatformFile>[].obs;
  Rx<TableModel?> selectedTable = Rx<TableModel?>(null);
  RxBool loading = true.obs;
  TextEditingController tableNameCtrl = TextEditingController();
  TextEditingController locationCtrl = TextEditingController();
  TextEditingController searchTableCtrl = TextEditingController();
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

  void createTable() async {
    Helpers.hideKeyboard();
    try {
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
          tableList.refresh();
        }

        var filteredIndex = filteredTableList
            .indexWhere((element) => element.id == selectedTable.value!.id);
        if (filteredIndex != -1) {
          filteredTableList[filteredIndex] = res.table!;
          filteredTableList.refresh();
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
