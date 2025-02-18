import 'package:vfoods/core/helpers/exports.dart';
import '../../categories_controller.dart';
import 'menu_card.dart';

class CategoriesWidget extends GetView<CategoriesController> {
  const CategoriesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Padding(
      padding: const EdgeInsets.all(10.0),
      child: ListView(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    AppStrings.categoryheader,
                    style: f16BoldBoldGrey,
                  ),
                  SizedBox(
                    height: 30,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.all(5)),
                      onPressed: () {},
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text(AppStrings.addcategories,
                          style: f14RegularWhite),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              const AppTextField(
                hintText: AppStrings.categoryTextfield,
                hintStyle: f14RegularLightGrey,
                suffixIcon: Icons.search,
                suffixIconColor: Colors.grey,
              ),
              const SizedBox(
                height: 20,
              ),
              const Wrap(
                spacing: 5,
                runSpacing: 10,
                children: [
                  CategoryCard(
                      icon: Icons.bolt, title: "Main Course", itemCount: 32),
                  CategoryCard(
                      icon: Icons.local_drink,
                      title: "Beverages",
                      itemCount: 18),
                  CategoryCard(
                      icon: Icons.bolt, title: "Main Course", itemCount: 32),
                  CategoryCard(
                      icon: Icons.local_drink,
                      title: "Beverages",
                      itemCount: 18),
                ],
              )
            ],
          ),
        ],
      ),
    ));
  }
}
