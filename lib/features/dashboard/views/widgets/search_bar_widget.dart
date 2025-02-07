import '../../../../core/helpers/exports.dart';

class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Text(
          AppStrings.title,
          style: f16BoldBoldGrey,
        ),
        SizedBox(
          width: 50,
        ),
        Expanded(
            child: AppTextField(
          suffixIcon: Icons.search,
          hintText: AppStrings.textfieldtext,
        )),
        SizedBox(
          width: 20,
        ),
        CircleAvatar(
          // radius: 25,
          child: Icon(Icons.settings),
        ),
        SizedBox(
          width: 10,
        ),
        CircleAvatar(
          child: Icon(Icons.notification_add),
        ),
        SizedBox(
          width: 10,
        ),
        CircleAvatar(
          child: Icon(Icons.notification_add),
        )
      ],
    );
  }
}
