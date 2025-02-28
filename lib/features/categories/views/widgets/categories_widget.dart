import 'package:vfoods/core/helpers/exports.dart';
import '../../categories_controller.dart';
import 'menu_card.dart';

class CategoriesWidget extends GetView<CategoriesController> {
  const CategoriesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: ListView(
      children: [
        if (Helpers.isDesktop) const TopHeaderWidget(),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                hintText: AppStrings.categoryTextfield,
                hintStyle: f14RegularLightGrey,
                suffixIcon: Icons.search,
                suffixIconColor: Colors.grey,
              ),
              SizedBox(
                height: 20,
              ),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceEvenly,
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
                ),
              )
            ],
          ),
        ),
      ],
    ));
  }
}
