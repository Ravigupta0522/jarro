// 📌 **Reusable Menu Item Card**
import 'package:vfoods/features/menu/views/widgets/menu_widgets.dart';
import '../../../../core/helpers/exports.dart';

class MenuItemCard extends StatelessWidget {
  const MenuItemCard(this.menuItem, {super.key});
  final MenuItem menuItem;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250, // Fixed width
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 1)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Placeholder Image
          Container(
            height: 120,
            decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(10)),
                image: const DecorationImage(
                    image: NetworkImage(AppStrings.url), fit: BoxFit.cover)),
          ),

          // Details
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name & Price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(menuItem.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text("\$${menuItem.price}",
                        style:
                            const TextStyle(fontSize: 16, color: Colors.blue)),
                  ],
                ),
                Text(menuItem.category,
                    style: TextStyle(color: Colors.grey[600])),

                // Description
                Text(menuItem.description,
                    maxLines: 2, overflow: TextOverflow.ellipsis),

                // Status & Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Status Tag
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: menuItem.status == "Available"
                            ? Colors.green[100]
                            : Colors.orange[100],
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(menuItem.status,
                          style: const TextStyle(color: Colors.black87)),
                    ),

                    // Edit & Delete Icons
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18),
                          onPressed: () {},
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 18),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
