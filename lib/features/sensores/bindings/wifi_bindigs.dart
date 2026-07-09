import 'package:get/get.dart';
import 'package:qsensecore/features/sensores/controllers/wifi_controller.dart';

class WifiBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WifiController());
  }
}
