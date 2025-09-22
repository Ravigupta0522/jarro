import 'dart:convert';
import 'dart:developer';

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:dio/dio.dart' as dio;
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AppMenuController extends GetxController {
  final apiService = DioClient().apiService;

  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;
  RxBool loading = true.obs;
  RxBool isAvailable = false.obs;
  RxString searchQuery = ''.obs;
  RxString selectedFilePath = ''.obs;
  RxList<MenuItem> menuList = RxList<MenuItem>();
  RxList<Category> categories = RxList<Category>();
  RxList<MenuVariants> variants = RxList<MenuVariants>([MenuVariants()]);
  RxList<PlatformFile> selectedFiles = <PlatformFile>[].obs;
  RxList<PlatformFile> selectedImages = <PlatformFile>[].obs;
  RxString existingImageUrl = ''.obs;
  Rx<MenuItem?> selectedMenu = Rx<MenuItem?>(null);
  Rx<Category?> selectedCategory = Rx<Category?>(null);
  TextEditingController menuNameCtrl = TextEditingController();
  TextEditingController preparationTimeCtrl = TextEditingController(text: "30");
  TextEditingController descriptionCtrl = TextEditingController();
  RxBool isEditMode = false.obs;
  RxString screenTitle = AppStrings.addMenu.obs;
  Rx<Category?> filterCategory = Rx<Category?>(null);
  Rx<String> filterAvailability = AppStrings.available.obs;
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
      menuList.assignAll(res.menuItems ?? []);
      filteredMenuList.assignAll(res.menuItems ?? []);
      totalItem(res.totalItems);
      currentPage(res.page);
      limit(res.limit);
      totalPage(res.totalPages);
      applyFilters();
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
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
      applyFilters();
      menuList.refresh();

      resetController();
      Get.back();
      Helpers.showSnackBar(AppStrings.menuItmeCreatedSuccess);
    } catch (e) {
      Helpers.dismissLoadingWidget();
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
        selectedCategory.value!.id!, // CategoryId object used here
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

      applyFilters();
      menuList.refresh();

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
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e);
    }
  }

  void getCategoryList() async {
    try {
      var res = await apiService.getCategoryList();
      categories.assignAll(res.categories ?? []);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
  }

  Future<void> toggleAvailability(MenuItem menu) async {
    final newStatus = !(menu.isAvailable ?? false);

    menu.isAvailable = newStatus;
    menuList.refresh();
    applyFilters();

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
      applyFilters();
      ErrorHandler.handleError(e);
    }
  }

  void onEditMenuTap() {
    isEditMode(true);
    screenTitle(AppStrings.updateMenu);

    final menu = selectedMenu.value;
    if (menu == null) return;

    menuNameCtrl.text = menu.name ?? '';
    descriptionCtrl.text = menu.description ?? '';
    isAvailable.value = menu.isAvailable ?? false;
    preparationTimeCtrl.text = (menu.preparationTime ?? 0).toString();

    selectedImages.clear();
    if (menu.imageUrls != null && menu.imageUrls!.isNotEmpty) {
      selectedImages.assignAll(
        menu.imageUrls!.map((imgUrl) {
          return PlatformFile(
            name: imgUrl.split('/').last,
            path: 'https://dev-api.jarro.in/$imgUrl',
            size: 0,
          );
        }),
      );
    }

    final cat = categories.firstWhereOrNull((c) => c.id == menu.categoryId?.id);

    selectedCategory.value = cat != null
        ? Category(id: cat.id, name: cat.name)
        : Category(id: menu.categoryId?.id, name: 'Unknown');

    selectedCategory.refresh();

    if ((menu.variants ?? []).isNotEmpty) {
      variants.assignAll(
        menu.variants!.map((v) => MenuVariants(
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
      applyFilters();
      menuList.refresh();
    } catch (e) {
      Helpers.dismissLoadingWidget();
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

  void onSearch(String value) {
    searchQuery(value);
    currentPage(1);
    if (searchQuery().length > 2 || searchQuery().isEmpty) {
      applyFilters();
    }
  }

  void applyFilters() async {
    try {
      loading(true);
      Helpers.showLoading();

      final categoryId = filterCategory.value?.id;
      final availability = filterAvailability.value == AppStrings.available
          ? true
          : filterAvailability.value == AppStrings.unavailable
              ? false
              : null;

      var res = await apiService.getMenuList(
        page: currentPage(),
        limit: limit(),
        categoryId: categoryId,
        isAvailable: availability,
        query: searchQuery(),
      );

      menuList.assignAll(res.menuItems ?? []);
      filteredMenuList.assignAll(res.menuItems ?? []);
      totalItem(res.totalItems);
      totalPage(res.totalPages);
      currentPage(res.page);
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
      Helpers.dismissLoadingWidget();
    }
  }

  void resetController() {
    menuNameCtrl.clear();
    descriptionCtrl.clear();
    preparationTimeCtrl.text = "30";
    selectedImages.clear();
    isAvailable.value = false;
    selectedCategory.value = null;
    variants.assignAll([MenuVariants()]);
    variants.refresh();
    selectedMenu.value = null;
    isEditMode(false);
    screenTitle(AppStrings.addMenu);
  }
}
