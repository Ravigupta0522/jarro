import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/services/tts_notification_service.dart';
import 'package:vfoods/features/admin/splash/splash.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    await GetStorage.init();

    try {
      if (!kIsWeb) {
        FlutterError.onError = (errorDetails) {
          FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
        };

        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      }
    } catch (e) {
      // Ignore crashlytics errors
    }

    runApp(const MyApp());
  }, (error, stack) {
    try {
      if (!kIsWeb) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      }
    } catch (e) {
      // Ignore crashlytics errors
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Jarro Admin',
      home: const SplashScreen(),
      initialBinding: BindingsBuilder(() {
        Get.put(AuthController(), permanent: true);
        Get.put(DashboardController(), permanent: true);
        Get.put(TtsNotificationService(), permanent: true).init();
      }),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: AppColors.primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        textTheme: GoogleFonts.dmSansTextTheme(),
        scaffoldBackgroundColor: AppColors.white,
      ),
      defaultTransition: Transition.noTransition,
    );
  }
}
