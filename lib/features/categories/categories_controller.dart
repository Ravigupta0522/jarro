import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/category/create_category_request.dart';
import '../../core/models/response_model/category/category_response.dart';
import 'package:dio/dio.dart' as dio;

class CategoriesController extends GetxController {
  final apiService = DioClient().apiService;
  RxList<Category> categories = RxList.empty();
  RxList<PlatformFile> selectedFiles = <PlatformFile>[].obs;
  Rx<Category?> selectedCategory = Rx<Category?>(null);
  RxBool loading = true.obs;
  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;
  TextEditingController categoryNameController = TextEditingController();
  TextEditingController searchController = TextEditingController();
  RxString searchQuery = ''.obs;

  @override
  void onReady() {
    super.onReady();
    getCategoryList(); // initial fetch
  }

  Future<List<Category>> getCategoryList({String? query}) async {
    try {
      loading(true);
      var res = await apiService.getCategoryList(
        page: currentPage(),
        limit: limit(),
        query: query ?? searchQuery.value,
      );
      categories(res.categories);
      totalItem(res.totalCategories);
      currentPage(res.page);
      limit(res.limit);
      totalPage(res.totalPages);
      loading(false);
      return categories;
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
      return [];
    }
  }

  void onSearchChanged(String value) {
    searchQuery(value);
    currentPage(1); // Reset to first page
    getCategoryList();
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

        // loading(false);
        categories.removeAt(index);
        categories.insert(index, Category.fromJson(res.category!.toJson()));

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

  void createCategoryBulkUpload() async {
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
      var res = await apiService.createCategoryBulkUpload(
        file,
      );
      Helpers.dismissLoadingWidget();
      Get.back();
      selectedFiles.clear();
      Helpers.showSnackBar(res.message ?? "");
      getCategoryList();
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }
}
