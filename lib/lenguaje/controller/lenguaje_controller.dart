import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageController extends GetxController {
  static const _key = 'idioma';

  static const List<String> codigos = ['es', 'en'];
  static const List<String> etiquetas = ['Español', 'English'];

  var idioma = 'es'.obs;

  String get etiquetaActual => etiquetas[codigos.indexOf(idioma.value)];

  @override
  void onInit() {
    super.onInit();
    _cargar();
  }

  Future<void> _cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString(_key) ?? 'es';
    idioma.value = guardado;
    Get.updateLocale(Locale(guardado));
    update();
  }

  Future<void> cambiar(String codigo) async {
    if (!codigos.contains(codigo)) return;
    idioma.value = codigo;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, codigo);
    Get.updateLocale(Locale(codigo));
    update();
  }
}
