import 'package:vfoods/core/helpers/exports.dart';

class TableSearchBarWidget extends StatelessWidget {
  const TableSearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
            child: AppTextField(
          suffixIcon: Icons.search,
          hintText: AppStrings.textfieldtext,
        )),
        const SizedBox(width: 10),
        DropdownButton<String>(
          value: "All Status",
          items: const [
            DropdownMenuItem(
                value: "All Status",
                child: Text(
                  "All Status",
                )),
            DropdownMenuItem(value: "Available", child: Text("Available")),
            DropdownMenuItem(value: "Occupied", child: Text("Occupied")),
          ],
          onChanged: (value) {},
        ),
        const SizedBox(width: 10),
        DropdownButton<String>(
          dropdownColor: AppColors.primary,
          value: "Capacity: All",
          items: const [
            DropdownMenuItem(
                value: "Capacity: All", child: Text("Capacity: All")),
            DropdownMenuItem(value: "4 People", child: Text("4 People")),
            DropdownMenuItem(value: "6 People", child: Text("6 People")),
          ],
          onChanged: (value) {},
        ),
      ],
    );
  }
}
