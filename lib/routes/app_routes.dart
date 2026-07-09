// lib/routes/app_routes.dart
import 'package:get/get.dart';
import 'package:qsensecore/features/auth/views/signin_screen.dart';
import 'package:qsensecore/features/auth/views/sign_up_screen.dart';
import 'package:qsensecore/features/home/bindings/main_binding.dart';
import 'package:qsensecore/features/home/views/main_screen.dart';
import 'package:qsensecore/features/home/views/misensores_screen.dart';
import 'package:qsensecore/features/sensores/bindings/sensor_name_bindings.dart';
import 'package:qsensecore/features/sensores/bindings/wifi_bindigs.dart';
import 'package:qsensecore/features/sensores/views/agregar_sensor.dart';
import 'package:qsensecore/features/sensores/views/sensor_name_screen.dart';
import 'package:qsensecore/features/sensores/views/wifi_scan_screen.dart';
import 'package:qsensecore/features/settings/views/settings_screen.dart';
import 'package:qsensecore/routes/app_middleware.dart';
import 'package:qsensecore/view/splash_screen.dart';
import 'package:qsensecore/controllers/bindings/descubrir_sensores_bindings.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String agregarSensor = '/agregar-sensor';
  static const String sensorNombre = '/sensor-nombre';
  static const String sensorWifi = '/sensor-wifi';
  static const String historial = '/historial';
  static const String settings = '/settings';
  static const String MisSensores = '/mis-sensores';
  static const String Settings = '/settings';

  static final List<GetPage> pages = [
    GetPage(
      name: splash,
      page: () => SplashScreen(),
      transition: Transition.fade,
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: login,
      page: () => const SigninScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: register,
      page: () => const SignUpScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: main,
      page: () => const MainScreen(),
      binding: MainBinding(),
      transition: Transition.fade,
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: agregarSensor,
      page: () => const AgregarSensor(),
      binding: SensorDiscoveryBinding(),
      transition: Transition.rightToLeft,
      middlewares: [AuthMiddleware()],
    ),
    // Agrega más rutas según necesites
    GetPage(
      name: sensorNombre,
      page: () => const SensorNameScreen(),
      binding: SensorNameBinding(),
      transition: Transition.rightToLeft,
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: sensorWifi,
      page: () => const WifiScanScreen(),
      binding: WifiBinding(),
      transition: Transition.rightToLeft,
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: MisSensores,
      page: () => const MissensoresScreen(),
      transition: Transition.rightToLeft,
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Settings,
      page: () => const SettingsScreen(),
      transition: Transition.rightToLeft,
      middlewares: [AuthMiddleware()],
    ),
  ];

  static Future<T?>? to<T>(String route, {dynamic arguments}) {
    return Get.toNamed<T>(route, arguments: arguments);
  }

  static Future<T?>? off<T>(String route, {dynamic arguments}) {
    return Get.offNamed<T>(route, arguments: arguments);
  }

  static Future<T?>? offAll<T>(String route, {dynamic arguments}) {
    return Get.offAllNamed<T>(route, arguments: arguments);
  }

  static void back<T>({T? result}) {
    Get.back<T>(result: result);
  }
}

extension AppRoutesExtension on GetInterface {
  Future<T?>? toSplash<T>([dynamic arguments]) =>
      Get.toNamed<T>(AppRoutes.splash, arguments: arguments);

  Future<T?>? toLogin<T>([dynamic arguments]) =>
      Get.toNamed<T>(AppRoutes.login, arguments: arguments);

  Future<T?>? toRegister<T>([dynamic arguments]) =>
      Get.toNamed<T>(AppRoutes.register, arguments: arguments);

  Future<T?>? toMain<T>([dynamic arguments]) =>
      Get.toNamed<T>(AppRoutes.main, arguments: arguments);

  Future<T?>? toAgregarSensor<T>([dynamic arguments]) =>
      Get.toNamed<T>(AppRoutes.agregarSensor, arguments: arguments);
}
