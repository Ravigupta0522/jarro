import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro_user/jarro_home/controller/user_order_controller.dart';

class HomeRestaurantInfoBox extends StatelessWidget {
  final UserOrderController controller;
  const HomeRestaurantInfoBox({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final restaurant = controller.qrInfoResponse.value?.table?.restaurant;
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.18),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.08),
              blurRadius: 18,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _RestaurantName(name: restaurant?.name ?? ''),
            verticalSpace3,
            _RestaurantAddress(address: restaurant?.address ?? ''),
          ],
        ),
      );
    });
  }
}

class _RestaurantName extends StatelessWidget {
  final String name;
  const _RestaurantName({required this.name});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.restaurant, color: AppColors.primary, size: 20),
        horizontalSpace4,
        Flexible(
          child: Text(
            name.capitalizeFirstLetter(),
            style: f20BoldBlack.copyWith(
              color: AppColors.primary,
              letterSpacing: 0.5,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}

class _RestaurantAddress extends StatelessWidget {
  final String address;
  const _RestaurantAddress({required this.address});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.location_on, color: AppColors.red, size: 18),
        horizontalSpace4,
        Flexible(
          child: AutoSizeText(
            address.capitalizeFirstLetter(),
            style: f14RegularGrey,
            textAlign: TextAlign.center,
            maxLines: 2,
            minFontSize: 8,
            maxFontSize: 12,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
