import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/menu/create_menu_request.dart';
import 'package:vfoods/core/models/response_model/menu/create_menu_response.dart';
import 'package:vfoods/services/network/error_handler.dart';

class AppMenuController extends GetxController {
  final apiService = DioClient().apiService;
  RxBool loading = true.obs;
  RxList<MenuItem> menuList = RxList.empty();
  TextEditingController menuNameCtrl = TextEditingController();
  TextEditingController priceCtrl = TextEditingController();
  TextEditingController descriptionCtrl = TextEditingController();
  TextEditingController imageUrlCtrl = TextEditingController();

  void createMenu() async {
    Helpers.hideKeyboard();
    try {
      var request = CreateMenuRequest(
        categoryId: '65f2a0d6eabc654321098722',
        name: menuNameCtrl.text.trim(),
        description: descriptionCtrl.text.trim(),
        price: double.tryParse(priceCtrl.text) ?? 0.0,
        imageUrl: imageUrlCtrl.text.trim(),
      );
      Helpers.showLoading();

      var res = await apiService.createMenu(request);
      Helpers.dismissLoadingWidget();
      if (res.menuItem != null) {
        Get.back();
        Helpers.showSnackBar(AppStrings.categoryCreatedSuccess);
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }
}
