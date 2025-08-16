import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/jarro/add_cart/views/cheakout_widgets.dart';

class SaladUI extends StatefulWidget {
  @override
  _SaladUIState createState() => _SaladUIState();
}

class _SaladUIState extends State<SaladUI> {
  int quantity = 1;

  void increaseQuantity() => setState(() => quantity++);
  void decreaseQuantity() {
    if (quantity > 1) setState(() => quantity--);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          //mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                Image.asset(
                  Assets.icons.burger.path, // Replace with your image
                  width: double.infinity,
                  height: 350,
                  fit: BoxFit.cover,
                ),
                const Positioned(
                  top: 16,
                  left: 16,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: BackButton(),
                  ),
                ),
                const Positioned(
                  top: 16,
                  right: 60,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.favorite_border),
                  ),
                ),
                const Positioned(
                  top: 16,
                  right: 16,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.share),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                //crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mixed Vegetable Salad',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'This vegetable salad is a healthy and delicious summer salad made with fresh raw veggies, avocado, nuts, seeds, herbs and feta in a light ...',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: decreaseQuantity,
                        icon: Icon(Icons.remove_circle_outline),
                      ),
                      Text('$quantity', style: TextStyle(fontSize: 18)),
                      IconButton(
                        onPressed: increaseQuantity,
                        icon: Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Note to Restaurant (optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: EdgeInsets.all(8),
                    ),
                    maxLines: 2,
                  ),
                  SizedBox(height: 16),
                  PrimaryButton(
                    onPressed: () {
                      Get.to(CheckoutUI());
                    },
                    text:
                        'Add to Basket - \$${(12.0 * quantity).toStringAsFixed(2)}',
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
