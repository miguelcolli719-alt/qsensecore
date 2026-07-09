import 'package:get/get.dart';
import 'package:qsensecore/features/sensores/controllers/sensor_name_controller.dart';

class SensorNameBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SensorNameController());
  }
}
