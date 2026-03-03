import 'package:vfoods/core/common/widgets/top_appbar_widgets/user_appbar.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/widget/cart_bottom_button.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/home_category_list.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/home_menu_list.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/home_restaurant_info.dart';
import 'package:vfoods/features/jarro_user/jarro_home/widgets/home_search_field.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_app_bar_with_drawer.dart';
import 'package:vfoods/features/jarro_user/user_widgets/user_drawer.dart';

class JarroHomeScreen extends GetView<UserOrderController> {
  const JarroHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return RefreshIndicator(
      onRefresh: () async => await controller.getMenuList(),
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: AppColors.white,
        appBar: UserAppBarWithDrawer(
          showBackButton: false,
          scaffoldKey: scaffoldKey,
        ),
        drawer: const UserDrawer(),
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width < 600
                        ? double.infinity
                        : 1200,
                  ),
                  child: Column(
                    children: [
                      if (Helpers.isDesktop) const UserHeaderWidget(),
                      HomeRestaurantInfoBox(controller: controller),
                      verticalSpace5,
                      const HomeSearchField(),
                      if (Helpers.isDesktop)
                        verticalSpace12
                      else
                        verticalSpace8,
                      verticalSpace10,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HomeCategoryList(controller: controller),
                          verticalSpace15,
                          HomeMenuList(controller: controller),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: const CartBottomButton(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
