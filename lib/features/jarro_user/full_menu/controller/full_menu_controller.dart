import 'dart:developer';

import 'package:get/get.dart';
import 'package:vfoods/core/models/response_model/user_order/full_menu_response.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/services/network/api_service.dart';
import 'package:vfoods/services/network/dio_client.dart';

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
    try {
      isLoading(true);

      final response = await _apiService.getFullMenu(
        restaurantId: restaurantId,
        limit: 100,
      );
      if (response.success == true && response.data != null) {
        menuCategories.value = response.data!;
      }
    } catch (e) {
      log("Error fetching full menu: $e");
    } finally {
      isLoading(false);
    }
  }
}
