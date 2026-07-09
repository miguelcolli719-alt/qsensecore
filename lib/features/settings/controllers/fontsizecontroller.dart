import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

///   0 → pequeño  (0.85)
///   1 → normal   (1.0)  — por defecto
///   2 → grande   (1.15)
class FontSizeController extends GetxController {
  static const _key = 'tamano_letra';

  static const List<double> escalas = [0.85, 1.0, 1.15];
  static List<String> etiquetas = ['pequeno'.tr, 'normal'.tr, 'grande'.tr];

  var tamano = 1.obs;

  double get escalaActual => escalas[tamano.value];
  String get etiquetaActual => etiquetas[tamano.value];

  @override
  void onInit() {
    super.onInit();
    _cargar();
  }

  Future<void> _cargar() async {
    final prefs = await SharedPreferences.getInstance();
    tamano.value = prefs.getInt(_key) ?? 1;
    update();
  }

  Future<void> cambiar(int valor) async {
    if (valor < 0 || valor > 2) return;
    tamano.value = valor;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, valor);
    update();
  }
}
