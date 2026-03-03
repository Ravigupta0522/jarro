import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';
import 'package:vfoods/features/jarro_user/add_cart/views/prepration_widgets/prep_card.dart';

class PrepChargesSummary extends StatelessWidget {
  final List<OrderHistory> orders;

  const PrepChargesSummary({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    double totalSubTotal = 0;
    double totalGrandTotal = 0;
    Map<String, double> aggregatedCharges = {};
    bool hasActiveOrders = false;

    for (var order in orders) {
      if (order.status != OrderStatus.cancelled) {
        hasActiveOrders = true;
        final charges = order.charges;
        if (charges != null) {
          totalSubTotal += (charges.subTotal ?? 0);
          totalGrandTotal += (charges.grandTotal ?? 0);
          if (charges.appliedCharges != null) {
            for (var charge in charges.appliedCharges!) {
              final name = charge.name ?? AppStrings.charge;
              final amount = charge.amount ?? 0;
              aggregatedCharges[name] = (aggregatedCharges[name] ?? 0) + amount;
            }
          }
        }
      }
    }

    if (!hasActiveOrders) return const SizedBox.shrink();

    return prepCard(
      child: Column(
        children: [
          PrepPriceRow(
            title: AppStrings.subTotal,
            value:
                '${AppStrings.rupeeSymbol}${totalSubTotal.toStringAsFixed(2)}',
          ),
          ...aggregatedCharges.entries
              .where((e) => e.value > 0)
              .map((e) => PrepPriceRow(
                    title: e.key,
                    value:
                        '${AppStrings.rupeeSymbol}${e.value.toStringAsFixed(2)}',
                  )),
          const Divider(),
          PrepPriceRow(
            title: AppStrings.keyGrandTotal,
            value:
                '${AppStrings.rupeeSymbol}${totalGrandTotal.toStringAsFixed(2)}',
            bold: true,
          ),
        ],
      ),
    );
  }
}
