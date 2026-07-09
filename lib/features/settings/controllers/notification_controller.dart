import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/settings/controllers/notifications_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationController extends GetxController {
  static const _key = 'notificaciones_activas';
  var notificacionesActivas = true.obs;
  @override
  void onInit() {
    super.onInit();
    _cargarPreferencia();
  }

  Future<void> _cargarPreferencia() async {
    final prefs = await SharedPreferences.getInstance();
    notificacionesActivas.value = prefs.getBool(_key) ?? true;
    update();
  }

  Future<void> toggleNotificaciones() async {
    notificacionesActivas.value = !notificacionesActivas.value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, notificacionesActivas.value);
    try {
      final fcm = Get.find<NotificationsController>();
      if (notificacionesActivas.value) {
        await fcm.sincronizarToken();
      } else {
        await FirebaseMessaging.instance.deleteToken();
      }
    } catch (e) {
      debugPrint('Error al sincronizar con FCM');
    }

    update();
  }
}
