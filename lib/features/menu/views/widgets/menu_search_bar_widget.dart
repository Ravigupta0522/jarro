import 'package:vfoods/core/common/widgets/sizebox.dart';
import 'package:vfoods/core/helpers/exports.dart';

class ManuSearchBarWidget extends StatelessWidget {
  const ManuSearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
            child: AppTextField(
          suffixIcon: Icons.search,
          hintText: AppStrings.textfieldtext,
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
        DropdownButton<String>(
          value: "Capacity: All",
          items: const [
            DropdownMenuItem(
                value: "Capacity: All",
                child: Text(
                  "Sort by: Price",
                  style: f14RegularGrey,
                )),
            DropdownMenuItem(
                value: "4 People",
                child: Text(
                  "4 People",
                  style: f14RegularGrey,
                )),
            DropdownMenuItem(
                value: "6 People",
                child: Text(
                  "6 People",
                  style: f14RegularGrey,
                )),
          ],
          onChanged: (value) {},
        ),
      ],
    );
  }
}
