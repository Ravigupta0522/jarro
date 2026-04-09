import 'dart:developer';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/full_menu_response.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/services/local_db_service.dart';

class FullMenuController extends GetxController {
  final ApiService _apiService = DioClient().apiService;

  var isLoading = true.obs;
  var menuCategories = <MenuCategory>[].obs;

  @override
  void onInit() {
    super.onInit();
    String? restaurantId;

    if (Get.isRegistered<UserOrderController>()) {
      final userCtrl = Get.find<UserOrderController>();
      restaurantId = userCtrl.qrInfoResponse.value?.table?.restaurant?.id;
    }

    if (restaurantId == null) {
      log("❌ Error: Restaurant ID not found in UserOrderController");
      isLoading(false);
      return;
    }
    fetchFullMenu(restaurantId);
  }

  void fetchFullMenu(String restaurantId) async {
    final syncController = Get.find<SyncController>();
    try {
      isLoading(true);

      // 1. Load from local database first
      final localData = await LocalDatabaseService.instance.getFullMenu(restaurantId);
      if (localData != null) {
        final res = GetFullMenuResponse.fromJson(localData);
        if (res.data != null) {
          menuCategories.value = res.data!;
          syncController.setStatus(SyncStatus.partiallySynced);
          isLoading(false);
        }
      }

      // 2. Fetch from API
      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        final response = await _apiService.getFullMenu(
          restaurantId: restaurantId,
          limit: 100,
        );
        if (response.success == true && response.data != null) {
          menuCategories.value = response.data!;
          
          // 3. Save to local database
          await LocalDatabaseService.instance.saveFullMenu(response.toJson(), restaurantId);
          syncController.setStatus(SyncStatus.synced);
        }
      }
    } catch (e) {
      log("Error fetching full menu: $e");
      syncController.setStatus(SyncStatus.offline);
    } finally {
      isLoading(false);
    }
  }
}
