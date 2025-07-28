import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/Recommended/views/burger/hamburger_widgets.dart';
import 'package:vfoods/features/jarro/Recommended/views/pizza/pizza_widget.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/SearchCuisine_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/card_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/notification_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/promo_card_widgets.dart';
import 'package:vfoods/features/jarro/jarro_home/widgets/recommended_item.dart';
import 'package:vfoods/features/jarro/Recommended/views/burger/recommended_see_all_widgets.dart';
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
            appBarRow(),
            verticalSpace16,
            searchBar(),
            verticalSpace20,
            seeOffersText(),
            verticalSpace10,
            const DiscountBannerSlider(),
            const SizedBox(height: 20),
            CategoriesMenu(),
            verticalSpace20,
            discountHeaderText(),
            verticalSpace10,
            promoFoodItem(),
            verticalSpace20,
            sectionTitle("Recommended For You", true),
            verticalSpace10,
            Builder(builder: (context) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                        width: 60,
                        height: 40,
                        child: PrimaryButton(
                          onPressed: () {},
                          text: AppStrings.all,
                        )),
                    horizontalSpace10,
                    SizedBox(
                        width: 100,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {
                              Get.to(Get.to(HamburgerScreen()));
                            },
                            text: AppStrings.hamburger)),
                    horizontalSpace10,
                    SizedBox(
                        width: 70,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {
                              Get.to(PizzaScreen());
                            },
                            text: AppStrings.pizza)),
                    horizontalSpace10,
                    SizedBox(
                        width: 100,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {}, text: AppStrings.hamburger)),
                    horizontalSpace10,
                    SizedBox(
                        width: 70,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {}, text: AppStrings.pizza)),
                    horizontalSpace10,
                    SizedBox(
                        width: 100,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {}, text: AppStrings.hamburger)),
                    horizontalSpace10,
                    SizedBox(
                        width: 70,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {}, text: AppStrings.pizza)),
                    horizontalSpace10,
                    SizedBox(
                        width: 100,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {}, text: AppStrings.hamburger)),
                    horizontalSpace10,
                    SizedBox(
                        width: 70,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {}, text: AppStrings.pizza)),
                    horizontalSpace10,
                    SizedBox(
                        width: 100,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {}, text: AppStrings.hamburger)),
                    horizontalSpace10,
                    SizedBox(
                        width: 70,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {}, text: AppStrings.pizza)),
                    horizontalSpace10,
                    SizedBox(
                        width: 100,
                        height: 40,
                        child: PrimaryButton(
                            onPressed: () {}, text: AppStrings.hamburger)),
                  ],
                ),
              );
            }),
            verticalSpace10,
            RecommendedFoodCard(
              image: Assets.icons.pizza.path,
              title: 'Vegetarian Noodles',
              rating: '4.9',
              reviews: '(2.3k)',
              price: '\$2.00',
              isFavorite: true,
            ),
            RecommendedFoodCard(
              image: Assets.icons.pizza.path,
              title: 'Vegetarian Noodles',
              rating: '4.9',
              reviews: '(2.3k)',
              price: '\$2.00',
              isFavorite: true,
            ),
            RecommendedFoodCard(
              image: Assets.icons.pizza.path,
              title: 'Vegetarian Noodles',
              rating: '4.9',
              reviews: '(2.3k)',
              price: '\$2.00',
              isFavorite: true,
            ),
            RecommendedFoodCard(
              image: Assets.icons.pizza.path,
              title: 'Vegetarian Noodles',
              rating: '4.9',
              reviews: '(2.3k)',
              price: '\$2.00',
              isFavorite: true,
            ),
          ],
        ),
      ),
    );
  }

  Wrap CategoriesMenu() {
    return Wrap(
      spacing: 15,
      runSpacing: 20,
      children: [
        categoryIcon("Hambur.."),
        categoryIcon("Pizza"),
        categoryIcon("More"),
        categoryIcon("Pizza"),
        categoryIcon("More"),
        categoryIcon("Pizza"),
        categoryIcon("More"),
        categoryIcon("More"),
        categoryIcon("Pizza"),
        categoryIcon("More"),
        categoryIcon("Pizza"),
        categoryIcon("More"),
      ],
    );
  }

  SingleChildScrollView promoFoodItem() {
    return const SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          PromoFoodCard(
            image: 'assets/icons/burger.jpg',
            tag: 'PROMO',
            title: 'Mixed Salad Bonb...',
            rating: '4.8',
            reviews: '(1.2k)',
            price: '\$6.00',
            isFavorite: true,
          ),
          PromoFoodCard(
            image: 'assets/icons/burger.jpg',
            tag: 'PROMO',
            title: 'Mixed Salad Bonb...',
            rating: '4.8',
            reviews: '(1.2k)',
            price: '\$6.00',
            isFavorite: true,
          ),
          PromoFoodCard(
            image: 'assets/icons/burger.jpg',
            tag: 'PROMO',
            title: 'Mixed Salad Bonb...',
            rating: '4.8',
            reviews: '(1.2k)',
            price: '\$6.00',
            isFavorite: true,
          ),
        ],
      ),
    );
  }

  Row discountHeaderText() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Discount Guaranteed!",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text("See All", style: TextStyle(color: AppColors.primary))
      ],
    );
  }

  Row seeOffersText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Special Offers",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        TextButton(
          onPressed: () {
            Get.to(SpecialOffersScreen());
          },
          child: const Text(
            "See All",
            style: TextStyle(color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget searchBar() {
    return InkWell(
      onTap: () {
        Get.to(() => const SearchCuisineScreen()); // GetX navigation
      },
      child: const IgnorePointer(
        ignoring: true, // Disable typing in the field
        child: AppTextField(
          hintText: 'What are you craving?',
          prefixIcon: Icons.search,
        ),
      ),
    );
  }

  // AppTextField searchBar() {
  //   return const AppTextField(
  //     hintText: 'What are you craving?',
  //     prefixIcon: Icons.search,
  //   );
  // }

  Row appBarRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const CircleAvatar(
            backgroundImage: AssetImage('assets/icons/user.jpg')),
        horizontalSpace10,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Welcome", style: f20RegularGrey),
          ],
        ),
        const Spacer(),
        Row(children: [
          IconButton(
              onPressed: () {
                Get.to(() => const NotificationScreen());
              },
              color: AppColors.primary,
              icon: const Icon(
                Icons.notifications_none,
              )),
          horizontalSpace10,
          IconButton(
            onPressed: () {
              Get.to(() => const MyCartScreen());
            },
            icon: const Icon(
              Icons.shopping_cart_outlined,
              color: AppColors.primary,
            ),
          )
        ])
      ],
    );
  }

  Widget categoryIcon(
    String label,
  ) {
    return InkWell(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.grey[200],
              backgroundImage: AssetImage(Assets.icons.burger.path),
            ),
            horizontalSpace5,
            Text(label, style: const TextStyle(fontSize: 12))
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title, bool showAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        if (showAll)
          TextButton(
            onPressed: () {
              Get.to(RecommendedSeeAllScreen());
            },
            child: Text(
              "See All",
              style: TextStyle(color: Colors.green),
            ),
          )
      ],
    );
  }

  Widget promoCard(String name, String distance, double rating, String price,
      String oldPrice) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(top: 12),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(width: 60, height: 60, color: Colors.green[100]),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("⭐ $rating"),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(price,
                style: const TextStyle(
                    color: Colors.green, fontWeight: FontWeight.bold)),
            Text(oldPrice,
                style: const TextStyle(
                    decoration: TextDecoration.lineThrough, fontSize: 12))
          ],
        ),
      ),
    );
  }
}
