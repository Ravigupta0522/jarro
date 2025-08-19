import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/Recommended/views/burger/hamburger_widgets.dart';
import 'package:vfoods/features/jarro/Recommended/views/pizza/pizza_widget.dart';
import 'package:vfoods/features/jarro/Recommended/views/burger/recommended_see_all_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/SearchCuisine_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/card_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/common_food_card.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/notification_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/promo_card_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/special_offers_widgets.dart';
import 'package:vfoods/features/jarro/user_order_controller.dart';
import 'widgets/discount_banner.dart';

class JarroHomeScreen extends GetView<UserOrderController> {
  const JarroHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      isUserApp: true,
      isShowAppBar: false,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _appBarRow(),
            verticalSpace16,
            _searchBar(),
            verticalSpace20,
            _specialOffersHeader(),
            verticalSpace10,
            const DiscountBannerSlider(),
            verticalSpace20,
            _categoriesMenu(),
            verticalSpace20,
            _sectionTitle("Recommended For You", true),
            verticalSpace10,
            _recommendedButtons(),
            verticalSpace10,
            _recommendedList()
          ],
        ),
      ),
    );
  }

  /// ---------------- HEADER ----------------
  Row _appBarRow() {
    return Row(
      children: [
        const CircleAvatar(
          backgroundImage: AssetImage('assets/icons/user.jpg'),
        ),
        horizontalSpace10,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Welcome", style: f20RegularGrey),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            IconButton(
              onPressed: () => Get.to(() => const NotificationScreen()),
              color: AppColors.primary,
              icon: const Icon(Icons.notifications_none),
            ),
            horizontalSpace10,
            IconButton(
              onPressed: () => Get.to(() => const MyCartScreen()),
              icon: const Icon(Icons.shopping_cart_outlined,
                  color: AppColors.primary),
            ),
          ],
        )
      ],
    );
  }

  /// ---------------- SEARCH ----------------
  Widget _searchBar() {
    return InkWell(
      onTap: () => Get.to(() => const SearchCuisineScreen()),
      child: const IgnorePointer(
        ignoring: true,
        child: AppTextField(
          hintText: 'What are you craving?',
          prefixIcon: Icons.search,
        ),
      ),
    );
  }

  /// ---------------- SPECIAL OFFERS ----------------
  Row _specialOffersHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Special Offers",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        TextButton(
          onPressed: () => Get.to(() => const SpecialOffersScreen()),
          child: const Text(
            "See All",
            style: TextStyle(color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  /// ---------------- CATEGORIES ----------------
  Wrap _categoriesMenu() {
    return Wrap(
      spacing: 15,
      runSpacing: 20,
      children: [
        _categoryIcon("Hambur.."),
        _categoryIcon("Pizza"),
        _categoryIcon("More"),
        _categoryIcon("Drinks"),
        _categoryIcon("Dessert"),
      ],
    );
  }

  Widget _categoryIcon(String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.grey[200],
          backgroundImage: AssetImage(Assets.icons.burger.path),
        ),
        verticalSpace5,
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  /// ---------------- SECTION TITLE ----------------
  Widget _sectionTitle(String title, bool showAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        if (showAll)
          TextButton(
            onPressed: () => Get.to(() => RecommendedSeeAllScreen()),
            child: const Text(
              "See All",
              style: TextStyle(color: Colors.green),
            ),
          )
      ],
    );
  }

  /// ---------------- RECOMMENDED BUTTONS ----------------
  Widget _recommendedButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _recommendButton(AppStrings.all, () {}),
          horizontalSpace10,
          _recommendButton(AppStrings.hamburger,
              () => Get.to(() => const HamburgerScreen())),
          horizontalSpace10,
          _recommendButton(
              AppStrings.pizza, () => Get.to(() => const PizzaScreen())),
        ],
      ),
    );
  }

  Widget _recommendButton(String text, VoidCallback onTap) {
    return SizedBox(
      width: 100,
      height: 40,
      child: PrimaryButton(
        onPressed: onTap,
        text: text,
      ),
    );
  }

  /// ---------------- RECOMMENDED LIST ----------------
  Widget _recommendedList() {
    return Obx(() {
      if (controller.loading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.menuList.isEmpty) {
        return const Center(child: Text("No items found"));
      }

      return ListView.builder(
        itemCount: controller.menuList.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final item = controller.menuList[index];

          return RowFoodCard(
            image: Assets.icons.pizza.path,
            title: item.name ?? '',
            price: "₹${item.price}",
            description: item.description ?? '',
            rating: "4.5",
            reviews: '100',
            isFavorite: false,
          );
        },
      );
    });
  }
}
