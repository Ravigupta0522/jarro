import 'package:vfoods/core/helpers/exports.dart';

import '../../core/models/response_model/category/category_response.dart';

class CategoriesController extends GetxController {
  final apiService = DioClient().apiService;
  RxList<Category> categories = RxList.empty();
  RxBool loading = true.obs;
  @override
  void onReady() {
    super.onReady();
    getCategoryList();
  }

  void getCategoryList() async {
    loading(true);
    var res = await apiService.getCategoryList();
    categories(res.categories);
    loading(false);
  }
}
