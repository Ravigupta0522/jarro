import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:vfoods/core/models/response_model/menu/create_menu_response.dart';

class JarroHomeController extends GetxController {
  final apiService = DioClient().apiService;
  RxInt capacity = 1.obs;
  RxBool loading = true.obs;
  RxList<MenuItem> menuList = RxList.empty();
  RxList<Category> categories = RxList.empty();
  @override
  void onReady() {
    super.onReady();
    getMenuList();
  }

  void getMenuList() async {
    try {
      loading(true);
      var res = await apiService.getMenuList();
      menuList(res.menuItems);

      loading(false);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }
}
