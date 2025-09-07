import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/inventory/inventory_response.dart';
import 'package:vfoods/features/admin/categories/views/categories.dart';

class InventoryController extends GetxController {
  final apiService = DioClient().apiService;
  DashboardController dashboardController = Get.find();
  Rx<GetInventoryResponse?> inventoryData = Rx<GetInventoryResponse?>(null);
  RxBool loading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInventory();
  }

  void fetchInventory() async {
    try {
      loading(true);
      final response = await apiService.getInventory();
      inventoryData(response);
    } catch (e) {
      ErrorHandler.handleError(e);
    } finally {
      loading(false);
    }
  }

  void onMenuTapped() {
    dashboardController.selectedScreen(HomeScreenType.categories);
    Get.offAll(() => const CategoriesScreen(),
        binding: BindingsBuilder.put(() => CategoriesController()));
  }

  void onCategoryTapped() {
    dashboardController.selectedScreen(HomeScreenType.categories);
    Get.offAll(() => const CategoriesScreen(),
        binding: BindingsBuilder.put(() => CategoriesController()));
  }

  void onTableTapped() {
    dashboardController.selectedScreen(HomeScreenType.categories);
    Get.offAll(() => const CategoriesScreen(),
        binding: BindingsBuilder.put(() => CategoriesController()));
  }
}
