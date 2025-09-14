import 'dart:convert';
import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/users/user_menu_request.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:dio/dio.dart' as dio;
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
import 'package:http_parser/http_parser.dart';

class AppMenuController extends GetxController {
  final apiService = DioClient().apiService;
  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;
  RxBool loading = true.obs;
  RxBool isAvailable = false.obs;
  RxString selectedFilePath = ''.obs;
  RxList<MenuItem> menuList = RxList.empty();
  RxList<Category> categories = RxList.empty();
  RxList<MenuVariants> variants = RxList<MenuVariants>([MenuVariants()]);
  RxList<PlatformFile> selectedFiles = <PlatformFile>[].obs;
  RxList<PlatformFile> selectedImages = <PlatformFile>[].obs;
  Rx<MenuItem?> selectedMenu = Rx<MenuItem?>(null);
  Rx<Category?> selectedCategory = Rx<Category?>(null);
  TextEditingController menuNameCtrl = TextEditingController();
  TextEditingController preparationTimeCtrl = TextEditingController(text: "30");
  TextEditingController descriptionCtrl = TextEditingController();
  RxBool isEditMode = false.obs;
  RxString screenTitle = AppStrings.addMenu.obs;
  Rx<Category?> filterCategory = Rx<Category?>(null);
  Rx<String> filterAvailability = 'All'.obs; // All, Available, Unavailable
  RxList<MenuItem> filteredMenuList = RxList<MenuItem>();

  @override
  void onReady() {
    super.onReady();
    getMenuList();
    getCategoryList();
  }

  void getMenuList() async {
    try {
      loading(true);
      var res = await apiService.getMenuList(
        page: currentPage(),
        limit: limit(),
      );

      menuList(res.menuItems ?? []);
      filteredMenuList.assignAll(res.menuItems ?? []);
      totalItem(res.totalItems);
      currentPage(res.page);
      limit(res.limit);
      totalPage(res.totalPages);
      applyFilters();
      loading(false);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }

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

  void createMenu() async {
    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();

      List<dio.MultipartFile> files = await Future.wait(
        selectedImages.map((img) => toMultipartFile(img)).toList(),
      );

      var res = await apiService.createMenu(
        files,
        selectedCategory.value!.id!,
        menuNameCtrl.text.trim(),
        descriptionCtrl.text.trim(),
        int.tryParse(preparationTimeCtrl.text) ?? 0,
        isAvailable.value,
        jsonEncode(variants.map((e) => e.toJson()).toList()),
      );

      Helpers.dismissLoadingWidget();
      menuList.add(res.menuItem);
      resetController();
      Get.back();
      Helpers.showSnackBar(AppStrings.menuItmeCreatedSuccess);
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }

  void updateMenu() async {
    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();

      List<dio.MultipartFile> files = [];
      if (selectedImages.isNotEmpty) {
        files = await Future.wait(
          selectedImages.map((img) => toMultipartFile(img)).toList(),
        );
      }

      var res = await apiService.updateMenu(
        selectedMenu.value!.id!,
        files,
        selectedCategory.value!.id!,
        descriptionCtrl.text.trim(),
        menuNameCtrl.text.trim(),
        int.tryParse(preparationTimeCtrl.text) ?? 0,
        isAvailable.value,
        jsonEncode(variants.map((e) => e.toJson()).toList()),
      );

      Helpers.dismissLoadingWidget();

      var index = menuList.indexWhere((m) => m.id == selectedMenu.value!.id);
      if (index != -1) {
        menuList[index] = res.menuItem;
        menuList.refresh();
      }

      resetController();
      Get.back();
      Helpers.showSnackBar(AppStrings.menuItemUpdatedSuccess);
      log("Menu item updated: ${res.menuItem.name}");
    } catch (e) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  void createMenuBulkUpload() async {
    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();

      List<dio.MultipartFile> file = await Future.wait(
        selectedFiles.map((f) => toMultipartFile(f)).toList(),
      );

      var res = await apiService.createMenuBulkUpload(file);

      Helpers.dismissLoadingWidget();
      Get.back();
      selectedFiles.clear();
      Helpers.showSnackBar(res.message ?? "");
      getMenuList();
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

    selectedImages.clear();
    preparationTimeCtrl.clear();
    isAvailable.value = false;
  }

  Future<void> toggleAvailability(MenuItem menu) async {
    final newStatus = !(menu.isAvailable ?? false);

    menu.isAvailable = newStatus;
    menuList.refresh();

    try {
      await apiService.updateMenuAvailability(
        menu.id!,
        {"isAvailable": newStatus},
      );

      Helpers.showSnackBar(
        newStatus ? "Marked as Available" : "Marked as Not Available",
      );
    } catch (e) {
      menu.isAvailable = !newStatus;
      menuList.refresh();
      ErrorHandler.handleError(e);
    }
  }

  void onEditMenuTap() {
    isEditMode(true);
    screenTitle(AppStrings.updateMenu);

    menuNameCtrl.text = selectedMenu()!.name ?? '';
    descriptionCtrl.text = selectedMenu()!.description ?? '';
    isAvailable.value = selectedMenu()!.isAvailable ?? false;
    preparationTimeCtrl.text =
        (selectedMenu()!.preparationTime ?? 0).toString();

    selectedCategory.value = categories.firstWhereOrNull(
      (e) => e.id == selectedMenu()!.categoryId,
    );

    // ✅ Only map fields that exist on MenuVariants
    if ((selectedMenu.value?.variants ?? []).isNotEmpty) {
      variants.assignAll(
        selectedMenu.value!.variants!.map((v) => MenuVariants(
              label: v.label,
              quantityDesc: v.quantityDesc,
              price: v.price,
            )),
      );
    } else {
      variants.assignAll([MenuVariants()]);
    }
    variants.refresh();

    Get.to(const AddMenuScreen());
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

  Future<void> searchMenu(String query, dynamic qrInfoResponse) async {
    try {
      loading(true);
      var res = await apiService.userGetMenu(
        UserMenuRequest(
          restaurantId: qrInfoResponse.value!.table!.restaurant!.id!,
          query: query,
        ),
      );
      menuList.assignAll(res.menuItems ?? []);
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }

  void applyFilters() {
    List<MenuItem> tempList = List.from(menuList);

    if (filterCategory.value != null) {
      tempList = tempList
          .where((menu) => menu.categoryId == filterCategory.value!.id)
          .toList();
    }

    // Filter by availability if not "All"
    if (filterAvailability.value == AppStrings.available) {
      tempList = tempList.where((menu) => menu.isAvailable == true).toList();
    } else if (filterAvailability.value == AppStrings.unavailable) {
      tempList = tempList.where((menu) => menu.isAvailable == false).toList();
    }

    // Update the filtered list
    filteredMenuList.assignAll(tempList);
  }
}
