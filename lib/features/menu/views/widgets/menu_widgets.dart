import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/menu/menu_controller.dart';
import 'package:vfoods/features/menu/views/widgets/add_menu.dart';
import 'package:vfoods/features/menu/views/widgets/menu_itemcard_widget.dart';

class MenuWidget extends GetView<AppMenuController> {
  const MenuWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (Helpers.isDesktop) const TopHeaderWidget(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              topActionWidget(),
              verticalSpace20,
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.start,
                children: menuItems.map((item) => MenuItemCard(item)).toList(),
              ),
              // Pagination
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Items per page
                  DropdownButton(
                    value: "10 / page",
                    items: ["10 / page", "20 / page", "50 / page"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (value) {},
                  ),
                  // Pagination Buttons
                  Row(
                    children: [
                      TextButton(
                          onPressed: () {}, child: const Text("Previous")),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("1"),
                      ),
                      TextButton(onPressed: () {}, child: const Text("2")),
                      TextButton(onPressed: () {}, child: const Text("3")),
                      TextButton(onPressed: () {}, child: const Text("Next")),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Row topActionWidget() {
    return Row(
      children: [
        const Expanded(
          child: AppTextField(
            hintText: AppStrings.searchMenu,
            hintStyle: f14RegularLightGrey,
            suffixIcon: Icons.search,
            suffixIconColor: Colors.grey,
          ),
        ),
        horizontalSpace10,
        ActionButtonWidget(
          onPressed: () {
            controller.getCategoryList();
            Get.to(() => const AddMenuScreen());
          },
          buttonText: AppStrings.addMenu,
        ),
      ],
    );
  }
}

class MenuItem {
  final String name, category, description, status;
  final double price;

  MenuItem(this.name, this.category, this.description, this.price, this.status);
}

// 📌 **Sample Menu Items**
List<MenuItem> menuItems = [
  MenuItem(
      "Chicken Burger",
      "Main Course",
      "Grilled chicken patty with fresh lettuce, tomatoes, and special sauce.",
      12.99,
      "Available"),
  MenuItem(
      "Veggie Pizza",
      "Main Course",
      "Fresh vegetables, mushrooms, and mozzarella cheese on thin crust.",
      15.99,
      "Low Stock"),
  MenuItem("Pasta", "Main Course",
      "Creamy Alfredo sauce with garlic and mushrooms.", 11.49, "Available"),
  MenuItem("Chocolate Cake", "Desserts",
      "Rich chocolate cake with chocolate ganache.", 6.99, "Out of Stock"),
  MenuItem("Lemonade", "Drinks", "Freshly squeezed lemonade with mint.", 3.99,
      "Available"),
];
