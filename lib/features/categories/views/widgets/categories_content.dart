import 'package:vfoods/core/helpers/exports.dart';
import 'menu_card.dart';

class CategoriesContent extends GetView<CategoriesController> {
  const CategoriesContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (Helpers.isDesktop) const TopHeaderWidget(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppTextField(
                hintText: AppStrings.categoryTextfield,
                hintStyle: f14RegularLightGrey,
                suffixIcon: Icons.search,
                suffixIconColor: Colors.grey,
              ),
              const SizedBox(
                height: 20,
              ),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: Helpers.isDesktop
                      ? WrapAlignment.start
                      : WrapAlignment.spaceEvenly,
                  runSpacing: 10,
                  children: const [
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
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}
