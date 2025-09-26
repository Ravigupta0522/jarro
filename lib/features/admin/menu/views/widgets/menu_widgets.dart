// import 'package:vfoods/core/helpers/exports.dart';
// import 'package:vfoods/features/admin/menu/menu_controller.dart';
// import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
// import 'package:vfoods/features/admin/menu/views/widgets/menu_itemcard_widget.dart';

// class MenuWidget extends GetView<AppMenuController> {
//   const MenuWidget({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         if (Helpers.isDesktop) const AdminHeaderWidget(),
//         Expanded(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 18),
//             child: AnimatedShimmer(
//               child: AnimatedShimmer(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     topActionWidget(),
//                     verticalSpace10,
//                     filterRow(),
//                     verticalSpace10,
//                     Expanded(
//                       child: buildMenuList(),
//                     ),
//                     buildPagination(),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget buildMenuList() {
//     return Obx(() {
//       if (controller.filteredMenuList.isEmpty) {
//         return const Center(
//           key: ValueKey('empty'),
//           child: Padding(
//             padding: EdgeInsets.symmetric(vertical: 40),
//             child: Text(
//               AppStrings.noMenuItemFound,
//               style: f16BoldGrey,
//             ),
//           ),
//         );
//       }

//       // Responsive layout using Wrap
//       return LayoutBuilder(
//         key: const ValueKey('menuList'),
//         builder: (context, constraints) {
//           final screenWidth = Get.width;
//           const horizontalPadding = 36.0;
//           const spacing = 8.0;

//           int cardCount = (screenWidth / 280).floor();
//           cardCount = cardCount > 0 ? cardCount : 1;

//           final cardWidth =
//               ((screenWidth - horizontalPadding - (spacing * (cardCount - 1))) /
//                       cardCount)
//                   .toDouble();

//           return SingleChildScrollView(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               child: Wrap(
//                 alignment: WrapAlignment.start,
//                 spacing: spacing,
//                 runSpacing: 8,
//                 children: controller.filteredMenuList.map((menuItem) {
//                   return SizedBox(
//                     width: cardWidth,
//                     child: MenuItemCard(menuItem),
//                   );
//                 }).toList(),
//               ),
//             ),
//           );
//         },
//       );
//     });
//   }

//   Widget filterRow() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Obx(() {
//           return Row(
//             children: [
//               GestureDetector(
//                 onTap: () {
//                   controller.filterCategory.value = null;
//                   controller.applyFilters();
//                 },
//                 child: filterChip(
//                   AppStrings.all,
//                   controller.filterCategory.value == null,
//                   count: controller.menuList.length,
//                 ),
//               ),
//               horizontalSpace10,
//               Expanded(
//                 child: SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: Row(
//                     children: controller.categories.map((cat) {
//                       final isSelected =
//                           controller.filterCategory.value?.id == cat.id;

//                       final count = controller.menuList
//                           .where((m) => m.categoryId?.id == cat.id)
//                           .length;

//                       return Padding(
//                         padding: const EdgeInsets.only(right: 8.0),
//                         child: GestureDetector(
//                           onTap: () {
//                             controller.filterCategory.value =
//                                 isSelected ? null : cat;
//                             controller.applyFilters();
//                           },
//                           child: filterChip(cat.name ?? '', isSelected,
//                               count: count),
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               ),
//             ],
//           );
//         }),

//         verticalSpace10,

//         // Availability Filter
//         Obx(() {
//           final options = [AppStrings.available, AppStrings.unavailable];

//           return SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: Row(
//               children: options.map((option) {
//                 final isSelected =
//                     controller.filterAvailability.value == option &&
//                         controller.filterAvailability.value.isNotEmpty;

//                 final count = option == AppStrings.available
//                     ? controller.menuList
//                         .where((m) => m.isAvailable == true)
//                         .length
//                     : controller.menuList
//                         .where((m) => m.isAvailable == false)
//                         .length;

//                 return Padding(
//                   padding: const EdgeInsets.only(right: 8.0),
//                   child: GestureDetector(
//                     onTap: () {
//                       if (isSelected) {
//                         controller.filterAvailability.value = '';
//                       } else {
//                         controller.filterAvailability.value = option;
//                       }

//                       controller.applyFilters();
//                     },
//                     child: filterChip(option, isSelected, count: count),
//                   ),
//                 );
//               }).toList(),
//             ),
//           );
//         })
//       ],
//     );
//   }

//   Widget filterChip(String label, bool isSelected, {int? count}) {
//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//           decoration: BoxDecoration(
//             color: isSelected ? AppColors.green : AppColors.grey200,
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Text(
//             label,
//             style: TextStyle(
//               color: isSelected ? AppColors.white : AppColors.black87,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//         if (isSelected && count != null)
//           Positioned(
//             top: -6,
//             right: -6,
//             child: Container(
//               padding: const EdgeInsets.all(5),
//               decoration: BoxDecoration(
//                 color: AppColors.black87,
//                 shape: BoxShape.circle,
//                 border: Border.all(color: AppColors.white, width: 1.5),
//               ),
//               child: Text(
//                 count.toString(),
//                 style: const TextStyle(
//                   color: AppColors.white,
//                   fontSize: 10,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//       ],
//     );
//   }

//   Row topActionWidget() {
//     return Row(
//       children: [
//         searchBar(),
//         horizontalSpace10,
//         ActionButtonWidget(
//           onPressed: () {
//             Get.to(() => const AddMenuScreen());
//           },
//           buttonText: AppStrings.addMenu,
//         ),
//       ],
//     );
//   }

//   Expanded searchBar() {
//     return Expanded(
//       child: AppTextField(
//         hintText: AppStrings.searchMenu,
//         hintStyle: f14RegularLightGrey,
//         suffixIcon: Icons.search,
//         suffixIconColor: AppColors.grey,
//         onTextChanged: controller.onSearch,
//       ),
//     );
//   }

//   Widget buildPagination() {
//     return Obx(() {
//       return AnimatedShimmer(
//         child: CommonPaginationWidget(
//           totalPage: controller.totalPage(),
//           currentPage: controller.currentPage(),
//           totalItem: controller.totalItem(),
//           limit: controller.limit(),
//           onPageChanged: (page) {
//             controller.currentPage(page);
//             controller.getMenuList();
//           },
//         ),
//       );
//     });
//   }
// }

import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/menu/menu_controller.dart';
import 'package:vfoods/features/admin/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/admin/menu/views/widgets/menu_itemcard_widget.dart';

class MenuWidget extends GetView<AppMenuController> {
  const MenuWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (Helpers.isDesktop) const AdminHeaderWidget(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: AnimatedShimmer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedShimmer(child: topActionWidget()),
                  verticalSpace10,
                  AnimatedShimmer(child: filterRow()),
                  verticalSpace10,
                  Expanded(
                    child: AnimatedShimmer(child: buildMenuList()),
                  ),
                  AnimatedShimmer(child: buildPagination()),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildMenuList() {
    return Obx(() {
      if (controller.filteredMenuList.isEmpty) {
        return const Center(
          key: ValueKey('empty'),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text(
              AppStrings.noMenuItemFound,
              style: f16BoldGrey,
            ),
          ),
        );
      }

      return LayoutBuilder(
        key: const ValueKey('menuList'),
        builder: (context, constraints) {
          final screenWidth = Get.width;
          const horizontalPadding = 36.0;
          const spacing = 8.0;

          int cardCount = (screenWidth / 280).floor();
          cardCount = cardCount > 0 ? cardCount : 1;

          final cardWidth =
              ((screenWidth - horizontalPadding - (spacing * (cardCount - 1))) /
                      cardCount)
                  .toDouble();

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Wrap(
                alignment: WrapAlignment.start,
                spacing: spacing,
                runSpacing: 8,
                children: controller.filteredMenuList.map((menuItem) {
                  return AnimatedShimmer(
                    child: SizedBox(
                      width: cardWidth,
                      child: MenuItemCard(menuItem),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        },
      );
    });
  }

  Widget filterRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          return Row(
            children: [
              GestureDetector(
                onTap: () {
                  controller.filterCategory.value = null;
                  controller.applyFilters();
                },
                child: AnimatedShimmer(
                  child: filterChip(
                    AppStrings.all,
                    controller.filterCategory.value == null,
                    count: controller.menuList.length,
                  ),
                ),
              ),
              horizontalSpace10,
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: controller.categories.map((cat) {
                      final isSelected =
                          controller.filterCategory.value?.id == cat.id;

                      final count = controller.menuList
                          .where((m) => m.categoryId?.id == cat.id)
                          .length;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: GestureDetector(
                          onTap: () {
                            controller.filterCategory.value =
                                isSelected ? null : cat;
                            controller.applyFilters();
                          },
                          child: AnimatedShimmer(
                            child: filterChip(
                              cat.name ?? '',
                              isSelected,
                              count: count,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          );
        }),
        verticalSpace10,
        // Availability Filter
        Obx(() {
          final options = [AppStrings.available, AppStrings.unavailable];

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: options.map((option) {
                final isSelected =
                    controller.filterAvailability.value == option &&
                        controller.filterAvailability.value.isNotEmpty;

                final count = option == AppStrings.available
                    ? controller.menuList
                        .where((m) => m.isAvailable == true)
                        .length
                    : controller.menuList
                        .where((m) => m.isAvailable == false)
                        .length;

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      if (isSelected) {
                        controller.filterAvailability.value = '';
                      } else {
                        controller.filterAvailability.value = option;
                      }

                      controller.applyFilters();
                    },
                    child: AnimatedShimmer(
                      child: filterChip(option, isSelected, count: count),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        })
      ],
    );
  }

  Widget filterChip(String label, bool isSelected, {int? count}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.green : AppColors.grey200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.white : AppColors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (isSelected && count != null)
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.black87,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 1.5),
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Row topActionWidget() {
    return Row(
      children: [
        Expanded(
          child: AnimatedShimmer(child: searchBar()),
        ),
        horizontalSpace10,
        AnimatedShimmer(
          child: ActionButtonWidget(
            onPressed: () {
              Get.to(() => const AddMenuScreen());
            },
            buttonText: AppStrings.addMenu,
          ),
        ),
      ],
    );
  }

  Expanded searchBar() {
    return Expanded(
      child: AppTextField(
        hintText: AppStrings.searchMenu,
        hintStyle: f14RegularLightGrey,
        suffixIcon: Icons.search,
        suffixIconColor: AppColors.grey,
        onTextChanged: controller.onSearch,
      ),
    );
  }

  Widget buildPagination() {
    return Obx(() {
      return AnimatedShimmer(
        child: CommonPaginationWidget(
          totalPage: controller.totalPage(),
          currentPage: controller.currentPage(),
          totalItem: controller.totalItem(),
          limit: controller.limit(),
          onPageChanged: (page) {
            controller.currentPage(page);
            controller.getMenuList();
          },
        ),
      );
    });
  }
}
