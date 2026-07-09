// lib/routes/app_middleware.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/auth/controllers/auth_controller.dart';
import 'package:qsensecore/routes/app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();

    if (!authController.isLoggedIn) {
      if (route != AppRoutes.login &&
          route != AppRoutes.register &&
          route != AppRoutes.splash) {
        return const RouteSettings(name: AppRoutes.login);
      }
    }

    if (authController.isLoggedIn) {
      if (route == AppRoutes.login || route == AppRoutes.register) {
        return const RouteSettings(name: AppRoutes.main);
      }
    }

    return null;
  }

  @override
  GetPage? onPageCalled(GetPage? page) {
    return page;
  }
}
