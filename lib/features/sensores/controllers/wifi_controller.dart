import 'dart:async';
import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:qsensecore/features/auth/controllers/auth_controller.dart';
import 'package:qsensecore/services/firebase_config.dart';
import 'package:qsensecore/routes/app_routes.dart';
import 'package:qsensecore/utils/app_config.dart';
import 'package:qsensecore/utils/app_textstyles.dart';

class WifiController extends GetxController {
  static const String baseUrl = AppConfig.esp32BaseUrl;
  static const Duration scanTimeout = Duration(seconds: 10);
  static const Duration configTimeout = Duration(seconds: 5);
  static const Duration waitAfterConfig = Duration(seconds: 8);

  var loading = false.obs;
  var redes = <Map<String, dynamic>>[].obs;
  var error = ''.obs;
  var conectando = false.obs;
  var progreso = 0.0.obs;
  var mensajeProgreso = ''.obs;

  Timer? _debounceTimer;

  List<Map<String, dynamic>> get redesSeguras {
    return redes.where((red) => red['segura'] == true).toList();
  }

  List<Map<String, dynamic>> get redesAbiertas {
    return redes.where((red) => red['segura'] == false).toList();
  }

  List<Map<String, dynamic>> get redesConBuenaSenal {
    return redes.where((red) => red['rssi'] > -80).toList();
  }

  @override
  void onInit() {
    super.onInit();
    escanearWifi();
  }

  Future<void> escanearWifi({int intentos = 3}) async {
    for (int i = 0; i < intentos; i++) {
      try {
        loading.value = true;
        error.value = '';
        print("URL: ${AppConfig.esp32ScanUrl}");
        final res = await http
            .get(Uri.parse(AppConfig.esp32ScanUrl))
            .timeout(scanTimeout);

        print("Status: ${res.statusCode}");
        print("Body: ${res.body}");

        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          redes.value = List<Map<String, dynamic>>.from(data['redes']);

          // Ordenar por señal (mejor primero)
          redes.sort((a, b) => b['rssi'].compareTo(a['rssi']));
          loading.value = false;
          return;
        }

        if (i < intentos - 1) {
          await Future.delayed(const Duration(seconds: 1));
        }
      } catch (e) {
        if (i == intentos - 1) {
          error.value =
              'No se pudo conectar al sensor.\n¿Estás en la red SismoDetector-Config?';
        }
      } finally {
        if (i == intentos - 1) {
          loading.value = false;
        }
      }
    }
  }

  void seleccionarRed(BuildContext context, String ssid, bool esSegura) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _seleccionarRedInterna(context, ssid, esSegura);
    });
  }

  void _seleccionarRedInterna(
    BuildContext context,
    String ssid,
    bool esSegura,
  ) {
    if (conectando.value) {
      Get.snackbar(
        'Espera',
        'conexion_en_curso'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange[600],
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.hourglass_top_rounded, color: Colors.white),
      );
      return;
    }

    if (ssid.isEmpty) {
      Get.snackbar(
        'Error',
        'red_no_valida'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[600],
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    if (!esSegura) {
      conectarWifi(ssid, '');
      return;
    }

    _mostrarDialogoPassword(context, ssid);
  }

  void _mostrarDialogoPassword(BuildContext context, String ssid) {
    final passwordController = TextEditingController();
    final obscure = true.obs;
    final isLoading = false.obs;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    Get.bottomSheet(
      AnimatedPadding(
        padding: MediaQuery.of(context).viewInsets,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.wifi_lock_rounded,
                    color: theme.primaryColor,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Conectar a $ssid',
                  style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'ingresa_contrasena_wifi'.tr,
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodySmall,
                    mutedColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: passwordController,
                  autofocus: true,
                  obscureText: obscure.value,
                  enabled: !isLoading.value,
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodyMedium,
                    textColor,
                  ),
                  decoration: InputDecoration(
                    labelText: 'contrasena'.tr,
                    labelStyle: AppTextStyle.withColor(
                      AppTextStyle.bodyMedium,
                      mutedColor,
                    ),
                    prefixIcon: Icon(
                      Icons.lock_outline_rounded,
                      color: mutedColor,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure.value
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        color: mutedColor,
                      ),
                      onPressed: () => obscure.value = !obscure.value,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                        width: 1.2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                        width: 1.2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: theme.primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                  onSubmitted: (value) {
                    if (value.isNotEmpty) {
                      Get.back();
                      conectarWifi(ssid, value);
                    }
                  },
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton(
                          onPressed: isLoading.value ? null : Get.back,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: isDark
                                  ? Colors.grey[700]!
                                  : Colors.grey[300]!,
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'cancelar'.tr,
                            style: AppTextStyle.withColor(
                              AppTextStyle.buttonMedium,
                              textColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading.value
                              ? null
                              : () {
                                  final password = passwordController.text
                                      .trim();
                                  if (password.isEmpty) {
                                    Get.snackbar(
                                      'Error',
                                      'ingresa_contrasena_field'.tr,
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red[600],
                                      colorText: Colors.white,
                                      margin: const EdgeInsets.all(16),
                                      borderRadius: 12,
                                    );
                                    return;
                                  }
                                  Get.back();
                                  conectarWifi(ssid, password);
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primaryColor,
                            disabledBackgroundColor: theme.primaryColor
                                .withValues(alpha: 0.6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: isLoading.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'conectar'.tr,
                                  style: AppTextStyle.withColor(
                                    AppTextStyle.buttonMedium,
                                    Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> conectarWifi(String ssid, String password) async {
    try {
      conectando.value = true;
      progreso.value = 0.0;

      // ─── 1. VALIDAR ARGUMENTOS ────────────────────────────
      final args = Get.arguments as Map<String, dynamic>?;
      if (args == null) {
        _mostrarError('No se recibieron los datos del sensor');
        return;
      }

      final sensorID = args['sensorID'] as String?;
      final nombre = args['nombre'] as String?;
      final ubicacion = args['ubicacion'] as String?;

      if (sensorID == null || nombre == null || ubicacion == null) {
        _mostrarError('Datos del sensor incompletos');
        return;
      }

      // ─── 2. VALIDAR SESIÓN ─────────────────────────────────
      final authController = Get.find<AuthController>();

      if (!authController.isLoggedIn) {
        Get.snackbar(
          'Error',
          'Debes iniciar sesión para configurar un sensor',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        Get.offAllNamed(AppRoutes.login);
        return;
      }

      final uid = authController.user?.uid;
      final email = authController.user?.email;
      final fbPassword = authController.userPassword;

      if (uid == null || email == null || fbPassword == null) {
        Get.snackbar(
          'Error',
          'Datos de usuario incompletos. Cierra sesión y vuelve a iniciar.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      print('fbPassword: "$fbPassword"');

      // ─── 3. ENVIAR CONFIGURACIÓN ──────────────────────────
      _actualizarProgreso(0.1, 'Enviando configuración...');

      await _enviarConfiguracion(
        ssid: ssid,
        password: password,
        uid: uid,
        email: email,
        fbPassword: fbPassword,
        sensorID: sensorID,
        nombre: nombre,
      );

      // ─── 4. ESPERAR RECONEXIÓN ────────────────────────────
      _actualizarProgreso(0.4, 'Esperando reconexión del sensor...');

      await _mostrarMensajeEspera(ssid);
      await _esperarReconexion();

      // ─── 5. GUARDAR EN FIREBASE ────────────────────────────
      _actualizarProgreso(0.7, 'Guardando en Firebase...');

      await _guardarEnFirebase(uid, sensorID, nombre, ubicacion);

      // ─── 6. FINALIZAR ──────────────────────────────────────
      _actualizarProgreso(1.0, '¡Completado!');

      _mostrarExito(nombre);
      await Future.delayed(const Duration(seconds: 1));
      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      _mostrarError(e);
    } finally {
      conectando.value = false;
      progreso.value = 0.0;
      mensajeProgreso.value = '';
    }
  }

  void _actualizarProgreso(double valor, String mensaje) {
    progreso.value = valor;
    mensajeProgreso.value = mensaje;
  }

  Future<void> _enviarConfiguracion({
    required String ssid,
    required String password,
    required String uid,
    required String email,
    required String fbPassword,
    required String sensorID,
    required String nombre,
  }) async {
    try {
      final body = jsonEncode({
        'ssid': ssid,
        'password': password,
        'fb_url': FirebaseConfig.databaseUrl,
        'fb_key': FirebaseConfig.apiKey,
        'fb_email': email,
        'fb_password': fbPassword,
        'uid': uid,
        'device_id': sensorID,
        'device_name': nombre,
      });

      await http
          .post(
            Uri.parse('$baseUrl/config'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(configTimeout);
    } on TimeoutException {
    } catch (e) {}
  }

  Future<void> _mostrarMensajeEspera(String ssid) async {
    Get.snackbar(
      'Configurando sensor...',
      'Espera mientras el sensor se conecta a $ssid',
      snackPosition: SnackPosition.BOTTOM,
      duration: waitAfterConfig,
      backgroundColor: Colors.blue[600],
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.wifi_tethering_rounded, color: Colors.white),
    );
    await Future.delayed(waitAfterConfig);
  }

  Future<void> _esperarReconexion() async {
    int intentos = 0;
    const maxIntentos = 5;

    while (intentos < maxIntentos) {
      try {
        final response = await http
            .get(Uri.parse('$baseUrl/status'))
            .timeout(const Duration(seconds: 2));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['wifiConected'] == true) {
            return;
          }
        }
      } catch (_) {}

      intentos++;
      if (intentos < maxIntentos) {
        await Future.delayed(const Duration(seconds: 2));
      }
    }
  }

  Future<void> _guardarEnFirebase(
    String uid,
    String sensorID,
    String nombre,
    String ubicacion,
  ) async {
    try {
      await FirebaseDatabase.instance
          .ref('usuarios/$uid/dispositivos/$sensorID/info')
          .update({
            'device_id': sensorID,
            'nombre': nombre,
            'ubicacion': ubicacion,
            'uid_propietario': uid,
            'configurado_en': ServerValue.timestamp,
          });

      await FirebaseDatabase.instance
          .ref('usuarios/$uid/dispositivos/$sensorID/estado')
          .update({
            'online': false,
            'en_alerta': false,
            'magnitud_actual': 0.0,
            'ultimo_reporte': 0,
          });
    } catch (e) {
      rethrow;
    }
  }

  void _mostrarExito(String nombre) {
    Get.snackbar(
      'Éxito',
      'Sensor "$nombre" configurado correctamente',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green[600],
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.check_circle, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  void _mostrarError(dynamic e) {
    Get.snackbar(
      'Error',
      'no_pudo_guardar'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red[600],
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.error_outline, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    super.onClose();
  }
}
