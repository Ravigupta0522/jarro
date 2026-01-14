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
      child: HoverWidget(
        onTap: onPressed,
        builder: (isHovered) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            transform: isHovered
                ? (Matrix4.identity()..translate(0.0, -4.0, 0.0))
                : Matrix4.identity(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              color: isHovered
                  ? AppColors.primary.withOpacity(0.9)
                  : AppColors.primary,
              boxShadow: isHovered
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 6),
                      )
                    ]
                  : [],
            ),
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
          );
        },
      ),
    );
  }
}
