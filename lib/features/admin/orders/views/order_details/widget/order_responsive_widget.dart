import 'package:vfoods/features/admin/orders/admin_order_controller.dart';
import 'package:vfoods/features/admin/orders/views/order_details/widget/card_header_widgets.dart';
import 'package:vfoods/features/admin/orders/views/order_details/widget/order_status_widget.dart';

import '../../../../../../core/helpers/exports.dart';

Widget content(AdminOrderController controller) {
  return Helpers.isDesktop
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: _leftColumn(controller)),
            horizontalSpace16,
            Expanded(flex: 2, child: _rightColumn(controller)),
          ],
        )
      : Column(
          children: [
            _leftColumn(controller),
            verticalSpace16,
            _rightColumn(controller),
          ],
        );
}

// ===================== LEFT =====================
Widget _leftColumn(AdminOrderController controller) {
  return Column(
    children: [
      _orderItemsCard(controller),
      verticalSpace12,
      specialInstructionsCard(controller),
    ],
  );
}

// ===================== INSTRUCTIONS =====================
Widget specialInstructionsCard(AdminOrderController controller) {
  final text = controller.selectedOrder.value?.specialInstructions ?? '';

  if (text.isEmpty) return const SizedBox.shrink();

  return card(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.description_outlined, color: AppColors.primary),
        horizontalSpace10,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(AppStrings.specialInstructions, style: f14BoldBlack),
              verticalSpace4,
              Text(text, style: f14RegularGrey),
            ],
          ),
        ),
      ],
    ),
  );
}

// ===================== ORDER ITEMS =====================
Widget _orderItemsCard(AdminOrderController controller) {
  final items = controller.selectedOrder.value?.items ?? [];

  return card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.orderItems, style: f15BoldPrimary),
        verticalSpace10,
        tableHeader(),
        verticalSpace6,
        ...items.map(orderItemRow),
      ],
    ),
  );
}

Widget tableHeader() {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
    decoration: BoxDecoration(
      color: AppColors.grey100,
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Row(
      children: [
        Expanded(flex: 3, child: Header('Item')),
        Expanded(flex: 2, child: Header('Variant')),
        Expanded(flex: 1, child: Header('Qty', center: true)),
        Expanded(flex: 2, child: Header('Amount', end: true)),
      ],
    ),
  );
}

Widget orderItemRow(item) {
  final qty = item.quantity ?? 0;
  final price = item.priceAtOrderTime ?? 0;

  return Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.grey300)),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            item.menuItemId?.name ?? '',
            style: f14SemiboldBlack,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            item.variantLabel ?? '-',
            style: f14RegularGrey,
          ),
        ),
        Expanded(
          flex: 1,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.grey200,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text("$qty", style: f14SemiboldBlack),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            "₹${qty * price}",
            textAlign: TextAlign.end,
            style: f14SemiboldBlack,
          ),
        ),
      ],
    ),
  );
}

Widget _orderItemRow(item) {
  final qty = item.quantity ?? 0;
  final price = item.priceAtOrderTime ?? 0;

  return Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.grey300)),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            item.menuItemId?.name ?? '',
            style: f14SemiboldBlack,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            item.variantLabel ?? '-',
            style: f14RegularGrey,
          ),
        ),
        Expanded(
          flex: 1,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.grey200,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text("$qty", style: f14SemiboldBlack),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            "₹${qty * price}",
            textAlign: TextAlign.end,
            style: f14SemiboldBlack,
          ),
        ),
      ],
    ),
  );
}

// ===================== RIGHT =====================
Widget _rightColumn(AdminOrderController controller) {
  return Column(
    children: [
      _chargesCard(controller),
      verticalSpace12,
      OrderStatusProgress(), // no lock, always visible
    ],
  );
}

Widget _chargesCard(AdminOrderController controller) {
  final charges = controller.selectedOrder.value?.charges;
  final applied = charges?.appliedCharges ?? [];

  return card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.charges, style: f15BoldPrimary),
        verticalSpace10,
        chargeRow(AppStrings.subtotal, charges?.subTotal),
        ...applied.map((c) => chargeRow(
              c.type == 'percentage'
                  ? '${c.name} (${c.value?.toInt()}%)'
                  : c.name ?? '',
              c.amount,
            )),
        if ((charges?.discount ?? 0) > 0)
          chargeRow(AppStrings.discount, charges?.discount, isNegative: true),
        const Divider(),
        chargeRow(AppStrings.grandTotal, charges?.grandTotal, bold: true),
      ],
    ),
  );
}

Widget chargeRow(String title, num? value,
    {bool bold = false, bool isNegative = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: bold ? f14SemiboldBlack : f14RegularGrey),
        Text(
          "${isNegative ? '-' : ''}₹${value ?? 0}",
          style: bold ? f14SemiboldBlack : f14RegularGrey,
        ),
      ],
    ),
  );
}
