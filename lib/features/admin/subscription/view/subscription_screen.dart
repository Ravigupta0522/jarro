import 'package:vfoods/features/admin/subscription/controller/subscription_controller.dart';
import '../../../../core/helpers/exports.dart';
import '../../../../core/models/response_model/subscription/get_subscription_response.dart';

class SubscriptionCardScreen extends GetView<SubscriptionController> {
  const SubscriptionCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(builder: (context, constraints) {
        return Column(
          children: [
            if (Helpers.isDesktop)
              const AdminHeaderWidget(showBackButton: false),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      headerText(),
                      verticalSpace8,
                      Obx(() => priceCards(context, isWide, authController)),
                      Obx(() => recommendations()),
                      verticalSpace30,
                      _buildFooterNotes(),
                    ],
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }

  Widget headerText() {
    final authController = Get.find<AuthController>();
    final currentPlan = authController.subscriptionUser.value?.type;

    return Column(
      children: [
        // Single-line RichText
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: currentPlan != null
                    ? AppStrings.subscribedHeader.tr
                    : AppStrings.chooseYourSubscription.tr,
                style: f26BoldBlack.copyWith(
                  color: AppColors.primary,
                  fontSize: 28,
                ),
              ),
              const WidgetSpan(
                child: SizedBox(width: 6), // optional spacing
              ),
              TextSpan(
                text: currentPlan != null
                    ? "$currentPlan ${AppStrings.plan.tr}"
                    : AppStrings.forYourRestaurant.tr,
                style: f20BoldBlack.copyWith(
                  color: AppColors.accentOrange,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        Text(
          currentPlan != null
              ? AppStrings.manageSubscription.tr
              : AppStrings.subscriptionSubHeader.tr,
          style: f14RegularGrey,
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 12),

        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Divider(
                thickness: 1,
                color: AppColors.lightGrey,
                endIndent: 8,
              ),
            ),
            Icon(Icons.star, color: AppColors.accentOrange, size: 20),
            Expanded(
              child: Divider(
                thickness: 1,
                color: AppColors.lightGrey,
                indent: 8,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget priceCards(
      BuildContext context, bool isWide, AuthController authController) {
    final userSubscriptionType = authController.subscriptionUser.value?.type;

    final plans = controller.subscriptionPlans.map((plan) {
      final isActive = plan.type == userSubscriptionType;

      return SubscriptionCard(
        plan: plan,
        planDetails: controller.subscriptionPlanDetails.value,
        expiryDate: authController.subscriptionUser.value?.endDate,
        isActive: isActive,
      );
    }).toList();

    // Active plan first
    plans.sort((a, b) {
      if ((a.isActive && !b.isActive)) return -1;
      if ((!a.isActive && b.isActive)) return 1;
      return 0;
    });

    if (isWide) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: plans
            .map((planCard) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: planCard,
                  ),
                ))
            .toList(),
      );
    } else {
      return Column(
        children: plans
            .map((planCard) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Align(
                    alignment: Alignment.center,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: FractionallySizedBox(
                        widthFactor: 0.95,
                        child: planCard,
                      ),
                    ),
                  ),
                ))
            .toList(),
      );
    }
  }

  Widget recommendations() {
    final rec = controller.recommendations.value;
    if (rec == null) return const SizedBox();

    final recommendations = [
      if (rec.fullFeatures != null)
        {
          "title": "✅ ${AppStrings.fullFeatures.tr}: ",
          "content": rec.fullFeatures!
        },
      if (rec.budgetFriendly != null)
        {
          "title": "💰 ${AppStrings.budgetFriendly.tr}: ",
          "content": rec.budgetFriendly!
        },
      if (rec.costBreakeven != null)
        {
          "title": "📊 ${AppStrings.costBreakeven.tr}: ",
          "content": rec.costBreakeven!
        },
      if (rec.suggestion != null)
        {
          "title": "💡 ${AppStrings.suggestion.tr}: ",
          "content": rec.suggestion!
        },
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.recommendations.tr, style: f16BoldPrimary),
          verticalSpace8,
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightGrey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: recommendations
                  .map(
                    (recItem) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: recItem[AppStrings.title.tr],
                              style: f14BoldBlack,
                            ),
                            TextSpan(
                              text: recItem[AppStrings.content.tr],
                              style: f14RegularBlack,
                            ),
                          ],
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterNotes() {
    return Wrap(
      spacing: 30,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        FooterNote(
            icon: Icons.check_circle, text: AppStrings.noHiddenCharges.tr),
        FooterNote(icon: Icons.support_agent, text: AppStrings.support247.tr),
        FooterNote(icon: Icons.cancel, text: AppStrings.easyCancellation.tr),
      ],
    );
  }
}

class FooterNote extends StatelessWidget {
  final IconData icon;
  final String text;

  const FooterNote({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        horizontalSpace5,
        Text(text, style: f14RegularGrey),
      ],
    );
  }
}

/// ------------------ SubscriptionCard ------------------

class SubscriptionCard extends StatefulWidget {
  final SubscriptionPlans plan;
  final PlanDetails? planDetails;
  final bool isActive;
  final DateTime? expiryDate;

  const SubscriptionCard({
    super.key,
    required this.plan,
    this.planDetails,
    this.expiryDate,
    this.isActive = false,
  });

  @override
  State<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<SubscriptionCard> {
  bool showAllFeatures = false;

  @override
  Widget build(BuildContext context) {
    final features = widget.plan.type == "PAYG"
        ? widget.planDetails?.payg ?? []
        : [
            ...?widget.planDetails?.yearly,
            ...?widget.planDetails?.yearlyLimitations?.map((e) => "❌ $e")
          ];

    // Determine plan color based on type/status
    Color planColor;
    if (widget.isActive) {
      planColor = AppColors.successGreen;
    } else if (widget.plan.popular == true) {
      planColor = AppColors.accentOrange;
    } else if (widget.plan.type == AppStrings.yearly.tr) {
      planColor = AppColors.accentBlue;
    } else {
      planColor = AppColors.accentBlue;
    }

    return HoverWidget(
      builder: (isHovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: isHovered && !widget.isActive
              ? (Matrix4.identity()..translate(0.0, -5.0, 0.0))
              : Matrix4.identity(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: widget.isActive
                ? Border.all(color: AppColors.successGreen, width: 1.5)
                : (isHovered ? Border.all(color: planColor, width: 1.5) : null),
            boxShadow: [
              BoxShadow(
                color: isHovered && !widget.isActive
                    ? planColor.withOpacity(0.1)
                    : Colors.black12,
                blurRadius: isHovered && !widget.isActive ? 12 : 4,
                spreadRadius: isHovered && !widget.isActive ? 2 : 1,
                offset: isHovered && !widget.isActive
                    ? const Offset(0, 8)
                    : const Offset(0, 0),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              verticalSpace10,
              Text(widget.plan.name ?? "",
                  style: f20BoldBlack.copyWith(color: AppColors.accentPurple)),
              verticalSpace5,
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: widget.plan.currency == AppStrings.currency.tr
                          ? "${AppStrings.rupee.tr} "
                          : "${widget.plan.currency}",
                      style: f12RegularGrey.copyWith(
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    TextSpan(
                      text: "${widget.plan.basePrice}  ",
                      style: f12RegularGrey.copyWith(
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    TextSpan(
                        text: AppStrings.slash.tr,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grey,
                        )),
                    TextSpan(
                      text: widget.plan.duration ?? "",
                      style: f12RegularGrey.copyWith(
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
              ),
              verticalSpace5,
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: widget.plan.currency == AppStrings.currency.tr
                          ? "${AppStrings.rupee.tr} "
                          : "${widget.plan.currency} ",
                      style: f24BoldGrey,
                    ),
                    TextSpan(
                      text: "${widget.plan.price} ",
                      style:
                          f30BoldBlack.copyWith(color: AppColors.accentOrange),
                    ),
                    TextSpan(
                        text: AppStrings.slash.tr,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.grey,
                        )),
                    TextSpan(
                      text: widget.plan.duration ?? "",
                      style: f14RegularGrey,
                    ),
                  ],
                ),
              ),
              verticalSpace10,
              Text(
                  "${widget.plan.discountPercentage}${AppStrings.percentOff.tr}"),
              verticalSpace5,
              Text(widget.plan.billing ?? "", style: f14RegularGrey),
              if (widget.plan.savings != null &&
                  widget.plan.savings!.isNotEmpty) ...[
                verticalSpace5,
                Text(widget.plan.savings!, style: f14RegularGrey),
              ],
              const Divider(color: AppColors.grey400),
              ...featureList(features),
              if (!widget.isActive) ...[
                verticalSpace20,
                SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                      text: AppStrings.contactUs.tr,
                      onPressed: () {
                        _showContactDialog(context);
                      }),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    String label;
    Color bgColor;

    if (widget.isActive) {
      label = AppStrings.activePlan.tr;
      bgColor = AppColors.successGreen;
    } else if (widget.plan.popular == true) {
      label = AppStrings.popularPlan.tr;
      bgColor = AppColors.accentOrange;
    } else if (widget.plan.type == AppStrings.yearly.tr) {
      label = AppStrings.bestValuePlan.tr;
      bgColor = AppColors.accentBlue;
    } else {
      label = AppStrings.flexiblePlan.tr;
      bgColor = AppColors.accentBlue;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        /// PLAN TAG
        Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: f12SemiboldBlack.copyWith(color: AppColors.white),
          ),
        ),

        /// EXPIRY CHIP
        if (widget.isActive && widget.expiryDate != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.dangerRed.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.dangerRed.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: AppColors.dangerRed,
                ),
                const SizedBox(width: 4),
                Text(
                  "${AppStrings.expiryDate.tr}: ${Helpers.format(
                    widget.expiryDate!,
                    pattern: 'd MMM yyyy',
                  )}",
                  style: f12SemiboldBlack.copyWith(
                    color: AppColors.dangerRed,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> featureList(List<String> features) {
    final visible = showAllFeatures ? features : features.take(10).toList();

    return [
      ...visible.map((f) => _buildFeatureRow(f)),
      if (features.length > 10)
        GestureDetector(
          onTap: () => setState(() => showAllFeatures = !showAllFeatures),
          child: Container(
            height: 30,
            width: double.infinity,
            padding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: (25 - (f14BoldPrimary.fontSize ?? 14)) / 2),
            decoration: BoxDecoration(
              color: AppColors.lightGrey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              showAllFeatures ? AppStrings.showLess.tr : AppStrings.seeMore.tr,
              style: f14BoldPrimary,
            ),
          ),
        ),
    ];
  }

  Widget _buildFeatureRow(String feature) {
    final isLimitation = feature.startsWith("❌");

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            isLimitation ? Icons.cancel : Icons.check_circle,
            color: isLimitation ? Colors.red : AppColors.primary,
            size: 18,
          ),
          horizontalSpace10,
          Expanded(
            child: Text(
              isLimitation ? feature.replaceFirst("❌ ", "") : feature,
              style: isLimitation
                  ? f14RegularBlack.copyWith(
                      color: Colors.red,
                      fontStyle: FontStyle.italic,
                    )
                  : f14RegularBlack,
            ),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    Get.dialog(
      ConfirmationDialog(
        title: AppStrings.contactUs.tr,
        message:
            '${AppStrings.companyName.tr}\n${AppStrings.companyContact.tr}\n\nPlease contact our support team to upgrade your subscription plan.',
        confirmText: AppStrings.done.tr,
        onConfirm: () {},
        icon: Icons.info_outline,
        iconColor: AppColors.primary,
        confirmColor: AppColors.primary,
        showCancelButton: false,
      ),
    );
  }
}
