// ignore: unnecessary_import
import 'package:flutter/material.dart';
import '../../../../../core/helpers/exports.dart';

class SubscriptionCardScreen extends StatelessWidget {
  const SubscriptionCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;

    return Column(
      children: [
        _buildHeader(),
        verticalSpace30,
        _buildPricingCards(context, isWide),
        verticalSpace30,
        _buildFooterNotes(),
      ],
    );
  }

  /// HEADER
  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          AppStrings.chooseyoursubscription,
          style: f26BoldBlack.copyWith(color: AppColors.primary),
          textAlign: TextAlign.center,
        ),
        verticalSpace12,
        const Text(
          AppStrings.subscriptionSubHeader,
          style: f14RegularGrey,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// PRICING CARDS (manual)
  Widget _buildPricingCards(BuildContext context, bool isWide) {
    final plans = [
      const PricingCard(
        title: "Yearly Unlimited Plan",
        originalPrice: "₹4,999/year",
        discountedPrice: "₹2,999/yr",
        badge: "Best Value",
        isHighlighted: false,
        features: [
          "Unlimited tables",
          "Unlimited menu items & categories",
          "QR ordering system",
          "Billing management system (manual billing)",
        ],
        excludedFeatures: [
          "No SMS API",
          "No WhatsApp API",
        ],
        buttonText: "Get Started — Yearly",
      ),
      const PricingCard(
        title: "Pay-as-you-go Plan",
        originalPrice: "₹999 top-up",
        discountedPrice: "₹1/order",
        badge: "Most Flexible",
        features: [
          "All Yearly features",
          "Billing management system (manual billing)",
          "SMS & WhatsApp API",
          "CRM & loyalty integration",
        ],
        buttonText: "Get Started — Pay-as-you-go",
      ),
    ];

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: plans
            .map((p) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: p,
                  ),
                ))
            .toList(),
      );
    } else {
      return Column(
        children: plans
            .map((p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: p,
                  ),
                ))
            .toList(),
      );
    }
  }

  /// FOOTER NOTES
  Widget _buildFooterNotes() {
    return const Wrap(
      spacing: 30,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        FooterNote(icon: Icons.check_circle, text: AppStrings.noHiddenCharges),
        FooterNote(icon: Icons.support_agent, text: AppStrings.support247),
        FooterNote(icon: Icons.cancel, text: AppStrings.easyCancellation),
      ],
    );
  }
}

/// FooterNote Widget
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

/// PricingCard Widget (manual, unchanged)
class PricingCard extends StatelessWidget {
  final String title;
  final String originalPrice;
  final String discountedPrice;
  final String badge;
  final List<String> features;
  final List<String>? excludedFeatures;
  final String buttonText;
  final bool isHighlighted;
  final VoidCallback? onTap;

  const PricingCard({
    super.key,
    required this.title,
    required this.originalPrice,
    required this.discountedPrice,
    required this.badge,
    required this.features,
    this.excludedFeatures,
    required this.buttonText,
    this.isHighlighted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isHighlighted
            ? LinearGradient(
                colors: [
                  AppColors.accentBlue.withOpacity(0.1),
                  AppColors.cardBg,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHighlighted ? AppColors.accentBlue : Colors.grey.shade200,
          width: isHighlighted ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBadge(),
          verticalSpace12,
          Text(title,
              style: f20BoldBlack.copyWith(color: AppColors.accentPurple)),
          verticalSpace10,
          Text(originalPrice,
              style: f14RegularGrey.copyWith(
                  decoration: TextDecoration.lineThrough)),
          Text(discountedPrice,
              style: f20BoldBlack.copyWith(color: AppColors.accentOrange)),
          verticalSpace16,
          ..._buildFeatures(),
          if (excludedFeatures != null && excludedFeatures!.isNotEmpty)
            ..._buildExcludedFeatures(),
          verticalSpace20,
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              text: buttonText,
              onPressed: onTap ?? () {},
            ),
          ),
        ],
      ),
    );
  }

  /// Badge Widget
  Widget _buildBadge() {
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.accentBlue, AppColors.accentPurple],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          badge,
          style: f12SemiboldBlack.copyWith(color: AppColors.white),
        ),
      ),
    );
  }

  /// Features List
  List<Widget> _buildFeatures() {
    return features
        .map(
          (f) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              children: [
                const Icon(Icons.check_circle,
                    color: AppColors.primary, size: 18),
                horizontalSpace10,
                Expanded(child: Text(f, style: f14RegularBlack)),
              ],
            ),
          ),
        )
        .toList();
  }

  /// Excluded Features
  List<Widget> _buildExcludedFeatures() {
    return excludedFeatures!
        .map(
          (f) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              children: [
                const Icon(Icons.cancel, color: AppColors.dangerRed, size: 18),
                horizontalSpace10,
                Expanded(
                  child: Text(f,
                      style:
                          f14RegularBlack.copyWith(color: AppColors.dangerRed)),
                ),
              ],
            ),
          ),
        )
        .toList();
  }
}
