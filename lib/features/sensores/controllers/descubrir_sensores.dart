import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:qsensecore/routes/app_routes.dart';
import '../../../utils/app_config.dart';

class DescubrirSensores extends GetxController {
  final buscandoSensor = false.obs;
  final sensorEncontrado = false.obs;
  final errorMensaje = ''.obs;
  final sensorID = ''.obs;
  final sensorNombre = ''.obs;
  final intentosRealizados = 0.obs;

  @override
  void onInit() {
    super.onInit();
    buscarSensor();
  }

  Future<void> buscarSensor({int maxIntentos = 3}) async {
    buscandoSensor.value = true;
    sensorEncontrado.value = false;
    errorMensaje.value = '';
    intentosRealizados.value = 0;

    try {
      for (int i = 0; i < maxIntentos; i++) {
        intentosRealizados.value = i + 1;

        try {
          final respuesta = await http
              .get(Uri.parse(AppConfig.esp32StatusUrl))
              .timeout(Duration(seconds: AppConfig.connectionTimeoutSeconds));

          if (respuesta.statusCode == 200 && respuesta.body.isNotEmpty) {
            print("Respuesta ESP32: ${respuesta.body}");

            final datos = jsonDecode(respuesta.body);
            final status = datos[AppConfig.jsonStatus];

            if (status == 'waiting_config') {
              sensorID.value =
                  datos[AppConfig.jsonSensorId]?.toString() ?? 'Sin ID';
              sensorNombre.value =
                  datos['nombre']?.toString() ?? 'Nuevo sensor';
              sensorEncontrado.value = true;
              return;
            } else {
              errorMensaje.value = 'El sensor no está conectado a ninguna red.';
            }
          } else {
            errorMensaje.value = 'Error en la respuesta del sensor.';
          }
        } catch (e) {
          if (i == maxIntentos - 1) rethrow;
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
    } on http.ClientException {
      errorMensaje.value =
          'No se pudo conectar al sensor.\nVerifica que estás conectado al WiFi SismoDetector-Config.';
    } on TimeoutException {
      errorMensaje.value =
          'Tiempo de espera agotado.\n¿El sensor está encendido?';
    } catch (e) {
      errorMensaje.value = 'Error inesperado: $e';
      print('Error en buscarSensor: $e');
    } finally {
      buscandoSensor.value = false;
    }
  }

  void continuar() {
    if (sensorEncontrado.value) {
      Get.toNamed(
        AppRoutes.sensorNombre,
        arguments: {
          'sensorID': sensorID.value,
          'sensorNombre': sensorNombre.value,
        },
      );
    }
  }

  void reiniciarBusqueda() {
    sensorID.value = '';
    sensorNombre.value = '';
    sensorEncontrado.value = false;
    errorMensaje.value = '';
    buscarSensor(maxIntentos: AppConfig.maxRetryAttempts);
  }
}
