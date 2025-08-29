import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/common_food_card.dart';

class SearchMenuScreen extends GetView<UserOrderController> {
  const SearchMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        backgroundColor: AppColors.green,
        title: const Text(AppStrings.searchMenu, style: f20BoldWhite),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔹 Search Field
              AppTextField(
                textEditingController: controller.searchController,
                hintText: AppStrings.searchMenu,
                hintStyle: f14RegularLightGrey,
                suffixIcon: Icons.search,
                suffixIconColor: AppColors.grey,
                onTextChanged: controller.onSearch,
              ),
              verticalSpace10,

              /// 🔹 Filter + Categories Row (STATIC)
              SizedBox(
                height: 35,
                child: Row(
                  children: [
                    FilterChipButton(
                      label: AppStrings.filter,
                      icon: Icons.tune,
                      onTap: () => showFilterBottomSheet(context),
                    ),
                    horizontalSpace10,
                    Expanded(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.foodCategoryList.length,
                        separatorBuilder: (_, __) => horizontalSpace10,
                        itemBuilder: (context, index) {
                          final category = controller.foodCategoryList[index];
                          return FilterChipButton(
                            label: category.name ?? '',
                            icon: null,
                            onTap: () {
                              controller.searchController.text =
                                  category.name ?? '';
                              controller.onSearch(category.name ?? '');
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              verticalSpace10,

              /// 🔹 Menu List (Only this updates)
              Expanded(
                child: Obx(() {
                  if (controller.loading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.menuList.isEmpty) {
                    return const Center(child: Text(AppStrings.noMenuFound));
                  }
                  return ListView.builder(
                    itemCount: controller.menuList.length,
                    itemBuilder: (context, index) {
                      final item = controller.menuList[index];
                      return RowFoodCard(menuItem: item);
                    },
                  );
                }),
              ),
            ],
          )),
    );
  }
}

/// ---------------- REUSABLE FILTER CHIP BUTTON ----------------
class FilterChipButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const FilterChipButton({
    super.key,
    required this.label,
    this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.green, width: 1.5),
          color: AppColors.white,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: AppColors.green),
              horizontalSpace5,
            ],
            Text(
              label,
              style: f14RegularGreen,
            ),
          ],
        ),
      ),
    );
  }
}

void showFilterBottomSheet(BuildContext context) {
  bool rate35 = false;
  bool rate40 = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    barrierColor: AppColors.black.withOpacity(.4),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final mq = MediaQuery.of(ctx);
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            top: false,
            child: SizedBox(
              height: mq.size.height * 0.60,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 44,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.black.withOpacity(.1),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Filters & Sorting',
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Side rail
                        Container(
                          width: 84,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F5F9),
                            border: Border(
                                right: BorderSide(
                                    color: AppColors.black.withOpacity(.05))),
                          ),
                          child: ListView(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            children: [
                              _railItem(true, Icons.sort, 'Sort By'),
                              _railItem(false, Icons.star, 'Rating'),
                              _railItem(false, Icons.local_offer, 'Offers'),
                            ],
                          ),
                        ),
                        // Main content
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _sectionTitle('Restaurant Rating'),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          _buildPill(
                                              ctx, Icons.star, '3.5+', rate35,
                                              () {
                                            setSheetState(
                                                () => rate35 = !rate35);
                                          }),
                                          horizontalSpace12,
                                          _buildPill(
                                              ctx, Icons.star, '4.0+', rate40,
                                              () {
                                            setSheetState(
                                                () => rate40 = !rate40);
                                          }),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Bottom action bar
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.black.withOpacity(.06),
                            offset: const Offset(0, -2),
                            blurRadius: 12)
                      ],
                    ),
                    child: Row(
                      children: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text(
                              'Close',
                              style: f16BoldBlack,
                            )),
                        horizontalSpace12,
                        Expanded(
                          child: PrimaryButton(
                              onPressed: () {}, text: 'Show results'),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _buildPill(BuildContext ctx, IconData icon, String label, bool selected,
        VoidCallback onTap) =>
    Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE8F5E9) : const Color(0xFFF6F8FC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: selected
                    ? AppColors.green
                    : AppColors.black.withOpacity(.06)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18,
                  color: selected ? AppColors.green : AppColors.black90),
              const SizedBox(width: 8),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.black.withOpacity(.9))),
              ),
            ],
          ),
        ),
      ),
    );

Widget _railItem(bool active, IconData icon, String label) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(
      color: active ? AppColors.white : AppColors.transparent,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon,
            size: 20, color: active ? AppColors.green : AppColors.black54),
        verticalSpace10,
        Text(label, textAlign: TextAlign.center, style: f12RegularBlack),
      ],
    ),
  );
}

Widget _sectionCard({required Widget child}) => Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.white, borderRadius: BorderRadius.circular(16)),
      child: child,
    );

Widget _sectionTitle(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(t, style: f16BoldBlack),
    );
