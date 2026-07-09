import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:qsensecore/features/auth/controllers/auth_controller.dart';
import 'package:qsensecore/controllers/navigation_controller.dart';
import 'package:qsensecore/controllers/theme_controller.dart';
import 'package:qsensecore/features/home/controllers/home_controller.dart';
import 'package:qsensecore/features/settings/controllers/fontsizecontroller.dart';
import 'package:qsensecore/features/settings/controllers/notification_controller.dart';
import 'package:qsensecore/features/settings/controllers/notifications_controller.dart';
import 'package:qsensecore/lenguaje/app_translation.dart';
import 'package:qsensecore/lenguaje/controller/lenguaje_controller.dart';
import 'package:qsensecore/routes/app_routes.dart';
import 'package:qsensecore/utils/app_themes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GetStorage.init();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  final prefs = await SharedPreferences.getInstance();
  final idiomaGuardado = prefs.getString('idioma') ?? 'es';

  Get.put(ThemeController());
  Get.put(AuthController());
  Get.put(NavigationController());
  Get.put(HomeController());
  Get.put(NotificationsController(), permanent: true);
  Get.put(NotificationController(), permanent: true);
  Get.put(FontSizeController(), permanent: true);
  Get.put(LanguageController(), permanent: true);
  runApp(MyApp(locale: Locale(idiomaGuardado)));
}

class MyApp extends StatelessWidget {
  final Locale locale;
  const MyApp({super.key, required this.locale});
  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return GetBuilder<FontSizeController>(
      builder: (fontSizeController) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'QSenseCore',

        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        themeMode: themeController.Theme,

        initialRoute: AppRoutes.splash,
        getPages: AppRoutes.pages,
        defaultTransition: Transition.fade,

        builder: (context, build) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(fontSizeController.escalaActual),
          ),
          child: build!,
        ),

        translations: AppTranslations(),
        locale: locale,
        fallbackLocale: const Locale('es'),
      ),
    );
  }
}
