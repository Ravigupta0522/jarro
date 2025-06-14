import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/menu/create_menu_request.dart';
import 'package:vfoods/core/models/response_model/auth/auth_banner_response.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:vfoods/core/models/response_model/menu/create_menu_response.dart';

class AppMenuController extends GetxController {
  final apiService = DioClient().apiService;
  RxBool loading = true.obs;
  RxList<MenuItem> menuList = RxList.empty();
  RxList<AuthBannerResponse> bannerList = RxList.empty();
  RxList<Category> categories = RxList.empty();
  Rx<MenuItem?> selectedMenu = Rx<MenuItem?>(null);
  Rx<Category?> selectedCategory = Rx<Category?>(null);
  TextEditingController menuNameCtrl = TextEditingController();
  TextEditingController priceCtrl = TextEditingController();
  TextEditingController descriptionCtrl = TextEditingController();
  @override
  void onInit() {
    super.onInit();
    getBannerList();
  }

  @override
  void onReady() {
    super.onReady();
    getMenuList();
  }

  void getBannerList() async {
    try {
      loading(true);
      var res = await apiService.getBannerList();
      bannerList(res.banners);
      print(bannerList.toString());
      loading(false);
    } catch (e) {
      loading(false);
      ErrorHandler.handleError(e);
    }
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
      var request = CreateMenuRequest(
        categoryId: selectedCategory.value!.id!,
        name: menuNameCtrl.text.trim(),
        description: descriptionCtrl.text.trim(),
        price: double.tryParse(priceCtrl.text) ?? 0.0,
        imageUrl: "https://example.com/margherita.jpg",
      );
      Helpers.showLoading();

      var res = await apiService.createMenu(request);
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
  }

  void editMenuItem() async {
    try {
      Helpers.hideKeyboard();

      var request = CreateMenuRequest(
        name: menuNameCtrl.text.trim(),
        description: descriptionCtrl.text.trim(),
        price: double.tryParse(priceCtrl.text) ?? 0.0,
        categoryId: '65f2a0d6eabc654321098722',
        imageUrl: 'https://example.com/margherita.jpg',
      );
      Helpers.showLoading();
    } catch (e) {
      ErrorHandler.handleError(e);
    }
  }
}
