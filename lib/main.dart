import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:vfoods/localization/app_translations.dart';
// ignore: unnecessary_import
import 'package:vfoods/services/storage_service.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/services/tts_notification_service.dart';
import 'package:vfoods/features/admin/splash/splash.dart';

void main() async {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    await GetStorage.init();

    // Initialize StorageService for GetX dependency injection
    Get.put(StorageService(), permanent: true);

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
    final storage = Get.find<StorageService>();
    final languageCode = storage.languageCode;

    return GetMaterialApp(
      translations: AppTranslations(),
      locale: Locale(languageCode, languageCode == 'hi' ? 'IN' : 'US'),
      fallbackLocale: const Locale('en', 'US'),
      title: AppStrings.appName.tr,
      home: const SplashScreen(),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const SplashScreen()),
        GetPage(name: '/JarroHomeScreen', page: () => const SplashScreen()),
        GetPage(name: '/LoginScreen', page: () => const SplashScreen()),
        GetPage(name: '/AdminDashboardScreen', page: () => const SplashScreen()),
      ],
      initialBinding: BindingsBuilder(() {
        Get.put(SyncController(), permanent: true);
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
        textTheme: ThemeData().textTheme.apply(fontFamily: 'DM Sans'),
        scaffoldBackgroundColor: AppColors.white,
      ),
      defaultTransition: Transition.noTransition,
    );
  }
}
