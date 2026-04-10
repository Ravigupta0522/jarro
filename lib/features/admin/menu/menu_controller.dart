import 'dart:convert';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/menu/menu_response.dart';
import 'package:dio/dio.dart' as dio;
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';

class AppMenuController extends GetxController {
  final apiService = DioClient().apiService;

  RxInt totalItem = 0.obs,
      totalPage = 0.obs,
      currentPage = 1.obs,
      limit = 20.obs;
  RxInt totalMenuItemCount = 0.obs;
  RxBool loading = false.obs;
  RxBool isAvailable = false.obs;
  RxString searchQuery = ''.obs;
  RxList<MenuItem> menuList = RxList<MenuItem>();
  RxList<Category> categories = RxList<Category>();
  RxList<MenuVariants> variants = RxList<MenuVariants>([MenuVariants()]);
  RxList<PlatformFile> selectedFiles = <PlatformFile>[].obs;
  RxList<PlatformFile> selectedImages = <PlatformFile>[].obs;
  RxList<String> existingImageUrls = <String>[].obs;
  Rx<MenuItem?> selectedMenu = Rx<MenuItem?>(null);
  Rx<Category?> selectedCategory = Rx<Category?>(null);
  TextEditingController menuNameCtrl = TextEditingController();
  TextEditingController preparationTimeCtrl = TextEditingController(text: "30");
  TextEditingController descriptionCtrl = TextEditingController();
  TextEditingController searchController = TextEditingController();
  ScrollController categoryChipScrollController = ScrollController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  bool menuScreenInitialized = false;
  RxBool isEditMode = false.obs;
  RxString screenTitle = AppStrings.addMenu.tr.obs;

  // Filter States
  RxString selectedFilterType = AppStrings.category.obs;
  RxBool isFilterOpen = false.obs; 
  RxList<Category> selectedCategories = <Category>[].obs;
  RxList<String> selectedAvailability = <String>[].obs;
  RxList<String> selectedPriceRanges = <String>[].obs;
  RxList<String> selectedRatings = <String>[].obs;
  RxList<String> selectedPrepTimes = <String>[].obs;

  bool get hasActiveFilters =>
      selectedCategories.isNotEmpty ||
      selectedAvailability.isNotEmpty ||
      selectedPriceRanges.isNotEmpty ||
      selectedRatings.isNotEmpty ||
      selectedPrepTimes.isNotEmpty;

  Rx<Category?> filterCategory = Rx<Category?>(null);
  RxString filterAvailability = ''.obs;

  RxList<MenuItem> filteredMenuList = RxList<MenuItem>();

  final List<String> filterTypes = [
    AppStrings.category,
    AppStrings.availability,
    AppStrings.price,
    AppStrings.rating,
    AppStrings.preparationTime
  ];

  final List<String> priceOptions = [
    AppStrings.below100,
    AppStrings.between100And300,
    AppStrings.between300And500,
    AppStrings.above500
  ];

  final List<String> ratingOptions = [
    AppStrings.rating4_5Above,
    AppStrings.rating4_0Above,
    AppStrings.rating3_0Above,
    AppStrings.rating2_0Above,
  ];

  final List<String> prepTimeOptions = [
    AppStrings.under15Mins,
    AppStrings.between15And30Mins,
    AppStrings.between30And45Mins,
    AppStrings.above45Mins
  ];

  @override
  void onInit() {
    super.onInit();
    getCategoryList();
    getMenuList();
  }

  // ------------------- Helpers -------------------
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

  // ------------------- Menu CRUD -------------------
  void getMenuList({bool showLoader = true}) async {
    final syncController = Get.find<SyncController>();
    final int requestedPage = currentPage.value; // Capture intended page
    
    // Prevent concurrent identical requests
    if (loading.value && showLoader) return;

    try {
      loading(true);

      // Handle Category Filter (send comma-separated IDs if multiple selected, or single ID)
      String? categoryId;
      if (selectedCategories.isNotEmpty) {
        categoryId = selectedCategories.map((e) => e.id).join(',');
      } else if (filterCategory.value != null) {
        categoryId = filterCategory.value!.id;
      }

      // Handle Availability Filter
      bool? availability;
      if (selectedAvailability.contains(AppStrings.available.tr) &&
          !selectedAvailability.contains(AppStrings.unavailable.tr)) {
        availability = true;
      } else if (selectedAvailability.contains(AppStrings.unavailable.tr) &&
          !selectedAvailability.contains(AppStrings.available.tr)) {
        availability = false;
      } else if (filterAvailability.value.isNotEmpty) {
        availability = filterAvailability.value == AppStrings.available.tr;
      }

      // Load from local database first
      if (searchQuery().isEmpty) {
        final localData = await LocalDatabaseService.instance.getMenu(categoryId: categoryId);
        if (localData != null) {
          final res = MenuResponse.fromJson(localData);
          // Only show local data if it matches the requested page, to prevent jumping
          if (res.page == requestedPage) {
            _handleMenuResponse(res, categoryId, availability, isLocal: true);
            syncController.setStatus(SyncStatus.partiallySynced);
            // Hide main loading spinner immediately as we have data to show
            loading(false);
            if (showLoader) {
              Helpers.dismissLoadingWidget();
            }
          }
        }
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        var res = await apiService.getMenuList(
          page: requestedPage,
          limit: limit(),
          categoryId: categoryId,
          isAvailable: availability,
          query: searchQuery(),
        );

        _handleMenuResponse(res, categoryId, availability, isLocal: false);
        if (searchQuery().isEmpty) {
          await LocalDatabaseService.instance.saveMenu(res.toJson(), categoryId: categoryId);
        }
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      if (menuList.isEmpty) {
        ErrorHandler.handleError(e, stackTrace: stackTrace);
      }
      syncController.setStatus(SyncStatus.offline);
    } finally {
      loading(false);
    }
  }

  void _handleMenuResponse(MenuResponse res, String? categoryId, bool? availability, {bool isLocal = false}) {
    var items = res.menuItems ?? [];

    // Client-side filtering for Price
    if (selectedPriceRanges.isNotEmpty) {
      items = items.where((item) {
        double price = 0.0;
        if (item.variants != null && item.variants!.isNotEmpty) {
          price = item.variants!.first.price ?? 0.0;
        }
        return selectedPriceRanges.any((range) {
          if (range == AppStrings.below100) return price < 100;
          if (range == AppStrings.between100And300) {
            return price >= 100 && price <= 300;
          }
          if (range == AppStrings.between300And500) {
            return price >= 300 && price <= 500;
          }
          if (range == AppStrings.above500) return price > 500;
          return false;
        });
      }).toList();
    }

    // Client-side filtering for Prep Time
    if (selectedPrepTimes.isNotEmpty) {
      items = items.where((item) {
        int time = item.preparationTime ?? 0;
        return selectedPrepTimes.any((range) {
          if (range == AppStrings.under15Mins) return time < 15;
          if (range == AppStrings.between15And30Mins) {
            return time >= 15 && time <= 30;
          }
          if (range == AppStrings.between30And45Mins) {
            return time >= 30 && time <= 45;
          }
          if (range == AppStrings.above45Mins) return time > 45;
          return false;
        });
      }).toList();
    }

    menuList.assignAll(items);
    filteredMenuList.assignAll(items);
    totalItem(res.totalItems ?? 0);
    totalPage(res.totalPages ?? 0);

    // Only update currentPage if it's a network response to avoid jumping
    if (!isLocal) {
      currentPage(res.page ?? 1);
    }

    // Update totalMenuItemCount for "All" chip when no filters are applied
    if (categoryId == null &&
        availability == null &&
        searchQuery().isEmpty &&
        selectedPriceRanges.isEmpty &&
        selectedPrepTimes.isEmpty) {
      totalMenuItemCount(res.totalItems ?? 0);
    }
  }

  void createMenu() async {
    Helpers.hideKeyboard();
    Helpers.showLoading();

    try {
      List<dio.MultipartFile> files = await Future.wait(
        selectedImages.map((img) => toMultipartFile(img)).toList(),
      );

      var res = await apiService.createMenu(
        menuNameCtrl.text.trim(),
        selectedCategory.value!.id!,
        int.tryParse(preparationTimeCtrl.text) ?? 0,
        descriptionCtrl.text.trim(),
        jsonEncode(variants.map((e) => e.toJson()).toList()),
        files,
        isAvailable.value,
      );

      menuList.add(res.menuItem);

      getMenuList(showLoader: false);
      getCategoryList();

      resetController();

      Helpers.dismissLoadingWidget();
      Get.back();

      Helpers.showSnackBar(AppStrings.menuItmeCreatedSuccess.tr);
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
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
      } else if (existingImageUrls.isNotEmpty) {
        files = await Future.wait(
          existingImageUrls.map((url) async {
            final response = await dio.Dio().get<List<int>>(
              url,
              options: dio.Options(responseType: dio.ResponseType.bytes),
            );
            return dio.MultipartFile.fromBytes(
              response.data!,
              filename: url.split('/').last,
              contentType: MediaType('image', 'jpeg'),
            );
          }),
        );
      }

      var res = await apiService.updateMenu(
        selectedMenu.value!.id!,
        menuNameCtrl.text.trim(),
        selectedCategory.value!.id!,
        int.tryParse(preparationTimeCtrl.text) ?? 0,
        descriptionCtrl.text.trim(),
        jsonEncode(variants.map((e) => e.toJson()).toList()),
        files,
        isAvailable.value,
      );

      var index = menuList.indexWhere((m) => m.id == selectedMenu.value!.id);
      if (index != -1) {
        menuList[index] = res.menuItem;
        menuList.refresh();
      }

      getMenuList(showLoader: false);
      getCategoryList();

      Helpers.dismissLoadingWidget();
      Get.back();
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      Helpers.dismissLoadingWidget();
    }
  }

  void deleteMenu(MenuItem menu) async {
    try {
      Helpers.showLoading();
      var res = await apiService.deleteMenu(menu.id!);
      menuList.remove(menu);
      getMenuList(showLoader: false);
      getCategoryList();
      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar(res.message ?? AppStrings.success.tr);
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      Helpers.dismissLoadingWidget();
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
      selectedFiles.clear();
      getMenuList(showLoader: false);

      if (Get.isOverlaysOpen) Get.back();
      Helpers.showSnackBar(res.message ?? "");
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    } finally {
      Helpers.dismissLoadingWidget();
    }
  }

  // ------------------- Menu Edit -------------------
  void onEditMenuTap() {
    isEditMode(true);
    screenTitle(AppStrings.updateMenu.tr);

    final menu = selectedMenu.value;
    if (menu == null) return;

    menuNameCtrl.text = menu.name ?? '';
    descriptionCtrl.text = menu.description ?? '';
    isAvailable.value = menu.isAvailable ?? false;
    preparationTimeCtrl.text = (menu.preparationTime ?? 0).toString();

    selectedImages.clear();
    existingImageUrls.clear();

    if (menu.imageUrls != null && menu.imageUrls!.isNotEmpty) {
      existingImageUrls.assignAll(menu.imageUrls!.map((img) => img));
    }

    final cat =
        categories.firstWhereOrNull((c) => c.id == menu.categoryId?.id) ??
            categories.firstWhereOrNull((c) => c.name == menu.categoryId?.name);

    selectedCategory.value = cat ??
        Category(
          id: menu.categoryId?.id,
          name: menu.categoryId?.name ?? 'Unknown',
        );

    variants.clear();
    if ((menu.variants ?? []).isNotEmpty) {
      variants.assignAll(menu.variants!.map((v) => MenuVariants(
            label: v.label,
            quantityDesc: v.quantityDesc,
            price: v.price,
          )));
    } else {
      variants.assignAll([MenuVariants()]);
    }
    variants.refresh();

    Get.to(() => const AddMenuScreen());
  }

  void applyFilters({bool showLoader = false}) async {
    currentPage(1); 
    getMenuList(showLoader: showLoader);
  }

  void clearAllFilters() {
    selectedCategories.clear();
    selectedAvailability.clear();
    selectedPriceRanges.clear();
    selectedRatings.clear();
    selectedPrepTimes.clear();
    selectedFilterType.value = AppStrings.category;
    filterCategory.value = null;
    filterAvailability.value = '';
    applyFilters(showLoader: false);
  }

  void toggleCategory(Category category) {
    if (selectedCategories.contains(category)) {
      selectedCategories.remove(category);
    } else {
      selectedCategories.clear();
      selectedCategories.add(category);
    }
  }

  void toggleAvailability(String option) {
    if (selectedAvailability.contains(option)) {
      selectedAvailability.remove(option);
    } else {
      selectedAvailability.add(option);
    }
  }

  void togglePrice(String option) {
    if (selectedPriceRanges.contains(option)) {
      selectedPriceRanges.remove(option);
    } else {
      selectedPriceRanges.add(option);
    }
  }

  void toggleRating(String option) {
    if (selectedRatings.contains(option)) {
      selectedRatings.remove(option);
    } else {
      selectedRatings.add(option);
    }
  }

  void togglePrepTime(String option) {
    if (selectedPrepTimes.contains(option)) {
      selectedPrepTimes.remove(option);
    } else {
      selectedPrepTimes.add(option);
    }
  }

  void getCategoryList({bool showLoader = false}) async {
    final syncController = Get.find<SyncController>();
    try {
      if (showLoader) {
        Helpers.showLoading();
      }

      // Load local first
      final localData = await LocalDatabaseService.instance.getCategories();
      if (localData != null) {
        final res = CategoriesResponse.fromJson(localData);
        categories.assignAll(res.categories ?? []);
        syncController.setStatus(SyncStatus.partiallySynced);
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        var res = await apiService.getCategoryList();
        categories.assignAll(res.categories ?? []);
        await LocalDatabaseService.instance.saveCategories(res.toJson());
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      if (categories.isEmpty) {
        ErrorHandler.handleError(e, stackTrace: stackTrace);
      }
      syncController.setStatus(SyncStatus.offline);
    } finally {
      if (showLoader) {
        Helpers.dismissLoadingWidget();
      }
    }
  }

  void pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null && result.files.single.path != null) {
        selectedImages.add(result.files.single);
      }
    } catch (e, stackTrace) {
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void onSearch(String value) {
    searchQuery(value);
    currentPage(1);
    if (searchQuery().length > 2 || searchQuery().isEmpty) {
      getMenuList(showLoader: false);
    }
  }

  Future<void> updateMenuAvailability(MenuItem menu) async {
    final index = menuList.indexWhere((m) => m.id == menu.id);
    if (index == -1) return;

    final newStatus = !(menu.isAvailable ?? false);
    menuList[index].isAvailable = newStatus;
    menuList.refresh();

    try {
      await apiService
          .updateMenuAvailability(menu.id!, {"isAvailable": newStatus});
      Helpers.showSnackBar(
          newStatus ? "Marked as Available" : "Marked as Not Available");
    } catch (e, stackTrace) {
      menuList[index].isAvailable = !newStatus;
      menuList.refresh();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void resetFilters() {
    filterCategory.value = null;
    filterAvailability.value = '';
    searchQuery.value = '';
    searchController.clear();
    isFilterOpen.value = false;
    selectedCategories.clear();
    selectedAvailability.clear();
    selectedPriceRanges.clear();
    selectedRatings.clear();
    selectedPrepTimes.clear();
  }

  void scrollChipsToStart() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (categoryChipScrollController.hasClients) {
        categoryChipScrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    categoryChipScrollController.dispose();
    menuNameCtrl.dispose();
    preparationTimeCtrl.dispose();
    descriptionCtrl.dispose();
    super.onClose();
  }

  void resetController() {
    menuNameCtrl.clear();
    descriptionCtrl.clear();
    preparationTimeCtrl.text = "30";
    selectedImages.clear();
    existingImageUrls.clear();
    isAvailable.value = false;
    selectedCategory.value = null;
    variants.assignAll([MenuVariants()]);
    variants.refresh();
    selectedMenu.value = null;
    isEditMode(false);
    screenTitle(AppStrings.addMenu.tr);
  }
}
