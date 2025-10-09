import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/features/admin/splash/splash.dart';

import 'features/jarro_user/notifications/controller/fmc_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GetStorage.init();

  // FCM test logic
  final fcmController = FcmController();
  await fcmController.initialize();
  final token = await fcmController.getToken();
  if (kDebugMode) {
    print('FCM Token: ${token ?? 'null'}');
  }
  if (token != null) {
    await fcmController.sendTokenToApi(token);
    if (kDebugMode) {
      print('FCM token sent to API');
    }
  } else {
    if (kDebugMode) {
      print('Failed to get FCM token');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      home: const SplashScreen(),
      initialBinding: BindingsBuilder(() {
        Get.put(AuthController(), permanent: true);
        Get.put(DashboardController(), permanent: true);
      }),
      debugShowCheckedModeBanner: false,
      defaultTransition: Transition.noTransition,
    );
  }
}
