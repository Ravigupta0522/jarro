import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/full_menu_response.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro_user/full_menu/controller/full_menu_controller.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_app_bar_with_drawer.dart';
import 'package:vfoods/features/jarro_user/full_menu/view/widgets/full_menu_table_widgets.dart';

class FullMenuScreen extends StatelessWidget {
  const FullMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FullMenuController());
    int globalItemIndex = 1;

    final List<Color> categoryColors = [
      const Color(0xFFFFE0B2), // Orange-ish
      const Color(0xFFF8BBD0), // Pink-ish
      const Color(0xFFFFF9C4), // Yellow-ish
      const Color(0xFFDCEDC8), // Green-ish
    ];

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const UserAppBarWithDrawer(
        showBackButton: true,
        title: AppStrings.fullMenu,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.menuCategories.isEmpty) {
          return const Center(child: Text(AppStrings.noMenuItemFound));
        }

        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(
                  left: 16, right: 16, top: 16, bottom: 100),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.grey.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    // Header
                    const FullMenuTableHeader(),

                    // Categories and Items
                    ...controller.menuCategories.asMap().entries.map((entry) {
                      int catIndex = entry.key;
                      MenuCategory category = entry.value;

                      if (category.items == null || category.items!.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      Color headerColor =
                          categoryColors[catIndex % categoryColors.length];
                      String categoryStartIndex = "$globalItemIndex";

                      return Column(
                        children: [
                          // Category Header
                          FullMenuCategoryHeader(
                              categoryName: category.categoryName ?? "",
                              startIndex: categoryStartIndex,
                              backgroundColor: headerColor),

                          // Items List
                          ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: category.items!.length,
                            itemBuilder: (context, index) {
                              final item = category.items![index];
                              final itemIndex = globalItemIndex++;

                              return FullMenuItemRow(
                                  item: item, index: itemIndex);
                            },
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: CartBottomButton(),
              ),
            ),
          ],
        );
      }),
    );
  }
}
