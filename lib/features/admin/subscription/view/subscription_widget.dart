import 'package:vfoods/features/admin/subscription/view/widgets/active_plan_card.dart';
import 'package:vfoods/features/admin/subscription/view/widgets/subscription_card.dart';

import '../../../../core/helpers/exports.dart';

class SubscriptionWidget extends GetView<AuthController> {
  const SubscriptionWidget({super.key});

  //set to true to show pricing cards

  static const bool showCardsForDev = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final subscription = controller.subscriptionUser.value;
        if (showCardsForDev) {
          return const SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: SubscriptionCardScreen(),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: subscription == null
              ? const SubscriptionCardScreen()
              : ActiveSubscriptionScreen(subscription: subscription),
        );
      }),
    );
  }
}
