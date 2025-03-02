import 'package:vfoods/core/helpers/exports.dart';

class OrderSearchBarWidget extends StatelessWidget {
  const OrderSearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
            child: SizedBox(
          height: 40,
          child: AppTextField(
            suffixIcon: Icons.search,
            hintText: AppStrings.textfieldtext,
          ),
        )),
        horizontalSpace10,
        DropdownButton<String>(
          value: "All Status",
          items: const [
            DropdownMenuItem(
                value: "All Status",
                child: Text(
                  "All Status",
                  style: f14RegularGrey,
                )),
            DropdownMenuItem(
                value: "Available",
                child: Text(
                  "Available",
                  style: f14RegularGrey,
                )),
            DropdownMenuItem(
                value: "Occupied",
                child: Text(
                  "Occupied",
                  style: f14RegularGrey,
                )),
          ],
          onChanged: (value) {},
        ),
        horizontalSpace10,
        DropdownButton(
          value: "All Status",
          items: ["All Status", "Pending", "Preparing", "Completed"]
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (value) {},
        ),
        const SizedBox(width: 12),
        DropdownButton(
          value: "Today",
          items: ["Today", "This Week", "This Month"]
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (value) {},
        ),
      ],
    );
  }
}
