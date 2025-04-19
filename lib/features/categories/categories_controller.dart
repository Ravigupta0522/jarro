import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/category/create_category_request.dart';
import 'package:vfoods/services/network/error_handler.dart';

import '../../core/models/response_model/category/category_response.dart';

class CategoriesController extends GetxController {
  final apiService = DioClient().apiService;
  RxList<Category> categories = RxList.empty();
  Rx<Category?> selectedCategory = Rx<Category?>(null);
  RxBool loading = true.obs;
  TextEditingController categoryNameController = TextEditingController();
  @override
  void onReady() {
    super.onReady();
    getCategoryList();
  }

  void getCategoryList() async {
    try {
      loading(true);
      var res = await apiService.getCategoryList();
      categories(res.categories);
      loading(false);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }

  void createCategory() async {
    Helpers.hideKeyboard();
    try {
      var request =
          CreateCategoryRequest(name: categoryNameController.text.trim());
      Helpers.showLoading();

      var res = await apiService.createCategory(request);
      Helpers.dismissLoadingWidget();
      if (res.category != null) {
        categories.add(res.category!);
        resetController();
        Get.back();
        Helpers.showSnackBar(AppStrings.categoryCreatedSuccess);
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  void resetController() {
    categoryNameController.clear();
    selectedCategory.value = null;
  }

  void deleteCategory(Category category) async {
    try {
      Helpers.showLoading();
      var res = await apiService.deleteCategory(category.id!);
      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar(res.message ?? AppStrings.success);
      categories.remove(category);
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  void editCategory() async {
    try {
      Helpers.hideKeyboard();
      if (categoryNameController.text == selectedCategory.value!.name!) {
        Get.back();
        return;
      }
      var request =
          CreateCategoryRequest(name: categoryNameController.text.trim());
      Helpers.showLoading();
      // loading(true);
      var res =
          await apiService.updateCategory(selectedCategory.value!.id!, request);
      Helpers.dismissLoadingWidget();
      if (res.category != null) {
        var index = categories
            .indexWhere((element) => element.id == selectedCategory.value!.id);
        print("found at $index");
        // loading(false);
        categories.removeAt(index);
        categories.insert(index, Category.fromJson(res.category!.toJson()));

        var temp = List.from(categories);

        print("updated ${temp[index].toJson()}");

        // categories(List.from(temp));
        categories.refresh();
        resetController();
        Get.back();
        Helpers.showSnackBar(AppStrings.categoryUpdatedSuccess);
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }
}
