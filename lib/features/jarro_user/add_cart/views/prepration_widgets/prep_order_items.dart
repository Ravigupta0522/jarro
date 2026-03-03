import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_widgets/prep_card.dart';

class PrepOrderItemsGrouped extends StatelessWidget {
  final OrderHistory order;
  final String Function(String) getItemDuration;

  const PrepOrderItemsGrouped({
    super.key,
    required this.order,
    required this.getItemDuration,
  });

  @override
  Widget build(BuildContext context) {
    final items = order.items ?? [];

    double orderTotal = 0.0;
    for (var item in items) {
      orderTotal += (item.priceAtOrderTime ?? 0.0) * (item.quantity ?? 0);
    }

    return prepCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "#${order.orderNumber ?? AppStrings.na}",
                  style: f16BoldBlack.copyWith(color: AppColors.primary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status?.label ?? '',
                  style: f14BoldBlack.copyWith(color: AppColors.green),
                ),
              ),
            ],
          ),
          verticalSpace5,
          const Divider(),

          // Items
          PrepPriceSummaryDetails(
              items: items, getItemDuration: getItemDuration),

          verticalSpace5,
          const Divider(),

          // Order total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.orderTotal,
                style: f16BoldBlack.copyWith(
                    fontSize: 17, fontWeight: FontWeight.w700),
              ),
              Text(
                "${AppStrings.rupeeSymbol}${orderTotal.toStringAsFixed(1)}",
                style: f18BoldBlack.copyWith(
                  color: AppColors.green,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PrepPriceSummaryDetails extends StatelessWidget {
  final List<Item> items;
  final String Function(String) getItemDuration;

  const PrepPriceSummaryDetails({
    super.key,
    required this.items,
    required this.getItemDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.orderedItems, style: f15BoldBlack),
        verticalSpace12,
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, __) => Divider(color: Colors.grey.shade300),
          itemBuilder: (_, index) {
            final item = items[index];
            final name = item.name ?? '';
            final quantity = item.quantity ?? 0;
            final price = item.priceAtOrderTime ?? 0;
            final totalPrice = price * quantity;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 60,
                    height: 60,
                    color: AppColors.grey200,
                    child: const Icon(Icons.fastfood,
                        size: 30, color: AppColors.primary),
                  ),
                ),
                horizontalSpace15,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: f16BoldBlack.copyWith(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      verticalSpace5,
                      Text(
                        "${AppStrings.quantity}: $quantity / ${item.variantLabel?.capitalizeFirstLetter() ?? ""}",
                        style: f14RegularGrey.copyWith(
                            fontWeight: FontWeight.w500),
                      ),
                      verticalSpace5,
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              size: 14, color: AppColors.orange),
                          horizontalSpace5,
                          Text(
                            getItemDuration(name),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  "${AppStrings.rupeeSymbol}$totalPrice ${AppStrings.per}",
                  style: f16BoldBlack.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black87,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
