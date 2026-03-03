import 'package:vfoods/core/helpers/exports.dart';

/// Header section: logo circle + restaurant name + address + phone
class InvoicePreviewHeader extends StatelessWidget {
  final String restaurantName;
  final String restaurantAddress;
  final String restaurantPhone;

  const InvoicePreviewHeader({
    super.key,
    required this.restaurantName,
    required this.restaurantAddress,
    required this.restaurantPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Logo Circle
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: Colors.grey,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              restaurantName.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Restaurant Name
        Center(
          child: Text(
            restaurantName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),

        // Address
        Text(
          restaurantAddress.replaceAll('\n', ', '),
          style: const TextStyle(fontSize: 9),
          textAlign: TextAlign.center,
        ),
        if (restaurantPhone.isNotEmpty)
          Text(
            '${AppStrings.tel}${AppStrings.colon} $restaurantPhone',
            style: const TextStyle(fontSize: 9),
          ),
        const SizedBox(height: 8),

        // INVOICE label
        const Text(
          AppStrings.invoiceHeader,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
