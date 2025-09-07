// ✅ Pagination Controls
import '../../../../../core/helpers/exports.dart';

class PaginationControls extends StatelessWidget {
  const PaginationControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        DropdownButton(
          value: "10 / page",
          items: ["10 / page", "20 / page", "50 / page"]
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (value) {},
        ),
        Row(
          children: [
            TextButton(onPressed: () {}, child: const Text("Previous")),
            ElevatedButton(onPressed: () {}, child: const Text("1")),
            TextButton(onPressed: () {}, child: const Text("2")),
            TextButton(onPressed: () {}, child: const Text("3")),
            TextButton(onPressed: () {}, child: const Text("Next")),
          ],
        ),
      ],
    );
  }
}
