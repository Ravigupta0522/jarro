import 'package:vfoods/core/helpers/exports.dart';

import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:vfoods/core/models/response_model/menu/create_menu_response.dart';
import 'package:dio/dio.dart' as dio;

class AppMenuController extends GetxController {
  final apiService = DioClient().apiService;
  RxBool loading = true.obs;
  RxString selectedFilePath = ''.obs;
  RxList<MenuItem> menuList = RxList.empty();
  RxList<Category> categories = RxList.empty();
  RxList<PlatformFile> selectedFiles = <PlatformFile>[].obs;
  RxList<PlatformFile> selectedImages = <PlatformFile>[].obs;
  Rx<MenuItem?> selectedMenu = Rx<MenuItem?>(null);
  Rx<Category?> selectedCategory = Rx<Category?>(null);
  TextEditingController menuNameCtrl = TextEditingController();
  TextEditingController priceCtrl = TextEditingController();
  TextEditingController descriptionCtrl = TextEditingController();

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

  void createMenu() async {
    Helpers.hideKeyboard();
    try {
      // var request = CreateMenuRequest(
      //   categoryId: selectedCategory.value!.id!,
      //   name: menuNameCtrl.text.trim(),
      //   description: descriptionCtrl.text.trim(),
      //   price: double.tryParse(priceCtrl.text) ?? 0.0,
      //   imageUrl: "https://example.com/margherita.jpg",
      // );
      Helpers.showLoading();
      List<dio.MultipartFile> files = await Future.wait(
        selectedImages.map((img) async {
          return await dio.MultipartFile.fromFile(
            img.path!,
            filename: img.name,
          );
        }).toList(),
      );
      var res = await apiService.createMenu(
        files,
        selectedCategory.value!.id!,
        descriptionCtrl.text.trim(),
        menuNameCtrl.text.trim(),
        double.tryParse(priceCtrl.text) ?? 0.0,
      );
      Helpers.dismissLoadingWidget();
      if (res.menuItem != null) {
        menuList.add(res.menuItem!);
        resetController();
        Get.back();
        Helpers.showSnackBar(AppStrings.menuItmeCreatedSuccess);
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  void getCategoryList() async {
    try {
      var res = await apiService.getCategoryList();
      categories(res.categories);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }

  void resetController() {
    menuNameCtrl.clear();
    descriptionCtrl.clear();
    priceCtrl.clear();
    selectedImages.clear();
  }

  void editMenuItem() async {
    try {
      Helpers.hideKeyboard();

      Helpers.showLoading();
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  void deleteMenu(MenuItem menu) async {
    try {
      Helpers.showLoading();
      var res = await apiService.deleteMenu(menu.id!);
      Helpers.dismissLoadingWidget();

      Helpers.showSnackBar(res.message ?? AppStrings.success);
      menuList.remove(menu);
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  void pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );
      if (result != null && result.files.single.path != null) {
        selectedFilePath(result.files.single.path!);
      }
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  void createMenuBulkUpload() async {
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
      var res = await apiService.createMenuBulkUpload(
        file,
      );
      Helpers.dismissLoadingWidget();
      Get.back();
      selectedFiles.clear();
      Helpers.showSnackBar(res.message ?? "");
      getMenuList();
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }
}
