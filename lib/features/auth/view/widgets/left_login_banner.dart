import '../../../../core/helpers/exports.dart';

class LeftLoginBanner extends StatelessWidget {
  const LeftLoginBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView(children: [
        Container(
          height: Helpers.height,
          decoration: const BoxDecoration(
            color: AppColors.primary,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: Helpers.height - 45,
                child: Image.asset(
                  Assets.icons.logo.path,
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
