import '../../../core/helpers/exports.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.network(
            'https://cdn.dribbble.com/users/2553116/screenshots/13792093/media/8b6205cc86585e2222843684ac739fb4.gif'),
      ),
    );
  }
}
