import 'package:vfoods/features/jarro/user_order_controller.dart';
import '../../../../core/helpers/exports.dart';

class MyCartScreen extends GetView<UserOrderController> {
  const MyCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      isUserApp: true,
      appBar: AppBar(
        title: const Text("My Cart"),
        leading: const BackButton(),
        actions: const [
          Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert))
        ],
      ),
      body: ListView(
        children: const [
          CartItemCard(
            image: 'assets/icons/pizza.jpg',
            title: 'Mixed Salad Bon...',
            price: '180.00',
          ),
          CartItemCard(
            image: 'assets/icons/pizza.jpg',
            title: 'Mixed Salad Bon...',
            price: '180.00',
          ),
          CartItemCard(
            image: 'assets/icons/pizza.jpg',
            title: 'Mixed Salad Bon...',
            price: '180.00',
          ),
          CartItemCard(
            image: 'assets/icons/pizza.jpg',
            title: 'Mixed Salad Bon...',
            price: '180.00',
          ),
          CartItemCard(
            image: 'assets/icons/pizza.jpg',
            title: 'Mixed Salad Bon...',
            price: '180.00',
          ),
        ],
      ),
    );
  }
}

class CartItemCard extends StatefulWidget {
  final String image;
  final String title;
  final String price;
  final VoidCallback? onDelete;

  const CartItemCard({
    super.key,
    required this.image,
    required this.title,
    required this.price,
    this.onDelete,
  });

  @override
  State<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard> {
  int quantity = 1;

  void increment() {
    setState(() => quantity++);
  }

  void decrement() {
    if (quantity > 1) {
      setState(() => quantity--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(widget.title),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) => widget.onDelete?.call(),
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: AppColors.white),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                widget.image,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            horizontalSpace15,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: f16SemiBoldGrey,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  verticalSpace5,
                  Text(
                    "$quantity items",
                    style: f14RegularGrey,
                  ),
                ],
              ),
            ),
            PrettyStepper(
              quantity: quantity,
              onIncrement: increment,
              onDecrement: decrement,
            ),
            horizontalSpace15,
            Text(
              '₹${widget.price.toString()}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrettyStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const PrettyStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 222, 241, 246),
        border: Border.all(color: const Color(0xFFFFC0CB)), // Light pink
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrement,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Text(
                '–',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$quantity',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: onIncrement,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Text(
                '+',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
