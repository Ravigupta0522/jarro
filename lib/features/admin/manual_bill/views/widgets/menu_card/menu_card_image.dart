import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';

class MenuCardImageWidget extends StatelessWidget {
  final MenuItem item;

  const MenuCardImageWidget({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        child: Image.network(
          item.imageUrls?.isNotEmpty == true
              ? item.imageUrls!.first
              : AppStrings.foodImageUrl.tr,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppColors.grey200,
              child:
                  const Icon(Icons.restaurant, size: 40, color: AppColors.grey),
            );
          },
        ),
      ),
    );
  }
}
