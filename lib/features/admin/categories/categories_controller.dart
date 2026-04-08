import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:dio/dio.dart' as dio;

class CategoriesController extends GetxController {
  final apiService = DioClient().apiService;

  RxList<Category> categories = RxList<Category>();
  Rx<Category?> selectedCategory = Rx<Category?>(null);

  RxBool loading = true.obs;

  TextEditingController categoryNameController = TextEditingController();
  Rx<PlatformFile?> selectedFile = Rx<PlatformFile?>(null);
  RxList<PlatformFile> selectedImages = <PlatformFile>[].obs;
  RxList<String> existingImageUrls = <String>[].obs;
  RxString existingImageUrl = ''.obs;

  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;
  RxString searchQuery = ''.obs;

  @override
  void onReady() {
    super.onReady();
    getCategoryList();
  }

  /// ----------------- API Calls -----------------

  Future<void> getCategoryList({String? query, bool showLoader = true}) async {
    final syncController = Get.find<SyncController>();
    try {
      if (showLoader) {
        loading(true);
      }

      // Load from local database first
      if (query == null || query.isEmpty) {
        final localData = await LocalDatabaseService.instance.getCategories();
        if (localData != null) {
          final res = CategoriesResponse.fromJson(localData);
          _handleCategoryResponse(res);
          syncController.setStatus(SyncStatus.partiallySynced);
          // Hide main loading spinner immediately as we have data to show
          loading(false);
          if (showLoader) {
            Helpers.dismissLoadingWidget();
          }
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        var res = await apiService.getCategoryList(
          page: currentPage(),
          limit: limit(),
          query: query ?? searchQuery.value,
        );

        _handleCategoryResponse(res);
        if (query == null || query.isEmpty) {
          await LocalDatabaseService.instance.saveCategories(res.toJson());
        }
        syncController.setStatus(SyncStatus.synced);
        log("Categories fetched: ${res.categories?.length}");
      }
    } catch (e, stackTrace) {
      if (categories.isEmpty) {
        ErrorHandler.handleError(e, stackTrace: stackTrace);
      }
      syncController.setStatus(SyncStatus.offline);
    } finally {
      loading(false);
    }
  }

  void _handleCategoryResponse(CategoriesResponse res) {
    categories(res.categories);
    totalItem(res.totalCategories);
    totalPage(res.totalPages);
    currentPage(res.page);
    limit(res.limit);
  }

  void onSearch(String value) {
    searchQuery(value);
    currentPage(1);
    if (searchQuery().length > 2 || searchQuery().isEmpty) {
      getCategoryList();
    }
  }

  /// ----------------- Create / Update -----------------

  Future<dio.MultipartFile> toMultipartFile(PlatformFile file) async {
    if (kIsWeb) {
      return dio.MultipartFile.fromBytes(
        file.bytes!,
        filename: file.name,
        contentType: MediaType('image', 'jpeg'),
      );
    } else {
      return await dio.MultipartFile.fromFile(
        file.path!,
        filename: file.name,
        contentType: MediaType('image', 'jpeg'),
      );
    }
  }

  void createCategory() async {
    if (categoryNameController.text.trim().isEmpty || selectedImages.isEmpty) {
      return;
    }

    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();

      dio.MultipartFile imagePart = await toMultipartFile(selectedImages.first);

      var res = await apiService.createCategory(
        categoryNameController.text.trim(),
        [imagePart],
      );

      Helpers.dismissLoadingWidget();
      if (res.category != null) {
        categories.add(Category.fromJson(res.category!.toJson()));
        categories.refresh();
        resetController();
        getCategoryList();
        Get.back();
        Helpers.showSnackBar(AppStrings.categoryCreatedSuccess.tr);
      }
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void updateCategory() async {
    if (selectedCategory.value == null) return;

    try {
      Helpers.hideKeyboard();

      if (categoryNameController.text.trim() == selectedCategory.value!.name &&
          selectedImages.isEmpty) {
        Get.back();
        return;
      }
      Helpers.showLoading();
      List<dio.MultipartFile> files = [];
      if (selectedImages.isNotEmpty) {
        files = [await toMultipartFile(selectedImages.first)];
      }
      var res = await apiService.updateCategory(
        selectedCategory.value!.id!,
        categoryNameController.text.trim(),
        files,
      );
      Helpers.dismissLoadingWidget();

      if (res.category != null) {
        int index =
            categories.indexWhere((c) => c.id == selectedCategory.value!.id);
        if (index != -1) {
          categories[index] = Category.fromJson(res.category!.toJson());
          categories.refresh();
        }

        resetController();
        getCategoryList();
        Get.back();
        log("Category created: ${res.category!.name}");
      }
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  /// ----------------- Delete -----------------
  void deleteCategory(Category category) async {
    try {
      Helpers.showLoading();
      await apiService.deleteCategory(category.id!);

      categories.removeWhere((c) => c.id == category.id);
      categories.assignAll(List<Category>.from(categories));
      if (totalItem.value > 0) totalItem.value--;
      categories.refresh();

      Helpers.dismissLoadingWidget();
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  /// ----------------- Bulk Upload -----------------
  void createCategoryBulkUpload() async {
    if (selectedFile.value == null) return;

    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();

      dio.MultipartFile file = await toMultipartFile(selectedFile.value!);

      var res = await apiService.createCategoryBulkUpload([file]);

      Helpers.dismissLoadingWidget();
      Get.back();
      resetController();
      Helpers.showSnackBar(res.message ?? "");
      getCategoryList();
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  /// ----------------- File Picker -----------------
  void pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        selectedFile(result.files.first);
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void onEditCategoryTap(Category category) {
    selectedCategory.value = category;
    categoryNameController.text = category.name ?? '';

    if (category.imageUrl != null && category.imageUrl!.isNotEmpty) {
      existingImageUrl.value = category.imageUrl ?? '';
      existingImageUrls.value = [category.imageUrl!];
    } else {
      existingImageUrl.value = '';
      existingImageUrls.clear();
    }

    selectedFile.value = null; // ensure no new file yet
    selectedImages.clear(); // clear selected images
  }

  void resetController() {
    categoryNameController.clear();
    selectedCategory.value = null;
    selectedFile.value = null;
    selectedImages.clear();
    existingImageUrls.clear();
    existingImageUrl.value = '';
  }
}
