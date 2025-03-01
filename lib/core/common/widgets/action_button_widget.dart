import '../../helpers/exports.dart';

class ActionButtonWidget extends StatelessWidget {
  const ActionButtonWidget({
    super.key,
    required this.onPressed,
    required this.buttonText,
  });
  final void Function() onPressed;
  final String buttonText;

  @override
  Widget build(BuildContext context) {
    return UnconstrainedBox(
      child: InkWell(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              color: AppColors.primary),
          child: Row(
            children: [
              const Icon(
                Icons.add,
                color: AppColors.white,
              ),
              Text(
                buttonText,
                style: f14BoldWhite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
