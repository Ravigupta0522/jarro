import 'package:vfoods/core/helpers/exports.dart';

class CategoryIconWidget extends StatelessWidget {
  const CategoryIconWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.grey[200],
          backgroundImage: const NetworkImage("https://example.com/image.jpg"),
        ),
        verticalSpace5,
        const Text("label", style: f12RegularBlack),
      ],
    );
  }
}
