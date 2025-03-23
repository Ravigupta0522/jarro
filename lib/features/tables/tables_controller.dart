import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/table/create_table_request.dart';
import 'package:vfoods/core/models/request_model/table/table_request.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/services/network/error_handler.dart';

class TablesController extends GetxController {
    final apiService = DioClient().apiService;
     RxList<TableModel> tableList = RxList.empty();
     RxBool loading = true.obs;
     @override
  void onReady() {
   
    super.onReady();
  }


    void getTableList() async {
    try {
      loading(true);
      var res = await apiService.getTableList();
      tableList(res.tables);
      loading(false);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }
}

  // void createCategory() async {
  //   Helpers.hideKeyboard();
  //   try {
  //     var request =
  //         CreateTableRequest(name: TextEditingController.text.trim());
  //     Helpers.showLoading();

  //     var res = await apiService.createTable(request);
  //     Helpers.dismissLoadingWidget();
  //     if (res.category != null) {
  //       categories.add(res.category!);
  //       resetController();
  //       Get.back();
  //       Helpers.showSnackBar(AppStrings.categoryCreatedSuccess);
  //     }
  //   } catch (e) {
  //     ErrorHandler.handleError(e);
  //   }


//  void editTable() async {
//     try {
//       Helpers.hideKeyboard();
//       if (tableNameController.text == selectedTable.value!.name!) {
//         Get.back();
//         return;
//       }
//       var request =
//           CreateTableRequest(name: TablesController.text.trim());
//       Helpers.showLoading();

//       var res =
//           await apiService.updateTable(selectedTable.value!.id!, request);
//       Helpers.dismissLoadingWidget();
//       if (res.category != null) {
//         var index = Table
//             .indexWhere((element) => element.id == selectedTable.value!.id);
//         table[index] = res.category!;
//         table.value = List.from(categories);
//         resetController();
//         Get.back();
//         Helpers.showSnackBar(AppStrings.categoryUpdatedSuccess);
//       }
//     } catch (e) {
//       ErrorHandler.handleError(e);
//     }
//   }
