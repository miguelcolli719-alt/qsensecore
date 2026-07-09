import 'package:get/get.dart';
import 'package:qsensecore/features/sensores/controllers/descubrir_sensores.dart';

class SensorDiscoveryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DescubrirSensores());
  }
}
