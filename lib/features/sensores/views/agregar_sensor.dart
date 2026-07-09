import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/utils/app_textstyles.dart';
import 'package:qsensecore/features/sensores/controllers/descubrir_sensores.dart';

class AgregarSensor extends GetView<DescubrirSensores> {
  const AgregarSensor({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
        ),
        title: Text(
          'agregar_sensor'.tr,
          style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'agregar_sensor_titulo'.tr,
              style: AppTextStyle.withColor(AppTextStyle.h2, textColor),
            ),
            const SizedBox(height: 6),
            Text(
              'agregar_sensor_subtitulo'.tr,
              style: AppTextStyle.withColor(
                AppTextStyle.bodyMedium,
                mutedColor,
              ),
            ),
            const SizedBox(height: 24),
            _buildWifiCard(theme, textColor, mutedColor),
            const SizedBox(height: 28),
            Obx(() {
              if (controller.buscandoSensor.value) {
                return _EstadoBuscando(isDark: isDark);
              }

              if (controller.sensorEncontrado.value) {
                return _EstadoEncontrado(
                  sensorID: controller.sensorID.value,
                  sensorNombre: controller.sensorNombre.value,
                  isDark: isDark,
                  onContinuar: controller.continuar,
                );
              }

              if (controller.errorMensaje.value.isNotEmpty) {
                return _EstadoError(
                  mensaje: controller.errorMensaje.value,
                  onReintentar: controller.buscarSensor,
                  isDark: isDark,
                );
              }
              return const SizedBox.shrink();
            }),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildWifiCard(ThemeData theme, Color textColor, Color mutedColor) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.grey.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.wifi_rounded,
                  color: theme.primaryColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'conectate_wifi'.tr,
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodyMedium,
                    textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _CredentialRow(
            label: 'red'.tr,
            value: 'SismoDetector-Config',
            mutedColor: mutedColor,
            textColor: textColor,
          ),
          const SizedBox(height: 10),
          _CredentialRow(
            label: 'contrasena_red'.tr,
            value: 'sismo1234',
            mutedColor: mutedColor,
            textColor: textColor,
          ),
        ],
      ),
    );
  }
}

class _CredentialRow extends StatelessWidget {
  final String label;
  final String value;
  final Color mutedColor;
  final Color textColor;

  const _CredentialRow({
    required this.label,
    required this.value,
    required this.mutedColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: AppTextStyle.withColor(AppTextStyle.bodySmall, mutedColor),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.withColor(
              AppTextStyle.bodyMedium,
              textColor,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _EstadoBuscando extends StatelessWidget {
  final bool isDark;
  const _EstadoBuscando({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: theme.primaryColor,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'buscando_sensor'.tr,
            style: AppTextStyle.withColor(AppTextStyle.bodyMedium, mutedColor),
          ),
        ],
      ),
    );
  }
}

class _EstadoEncontrado extends StatelessWidget {
  final String sensorID;
  final String sensorNombre;
  final bool isDark;
  final VoidCallback onContinuar;

  const _EstadoEncontrado({
    required this.sensorID,
    required this.sensorNombre,
    required this.isDark,
    required this.onContinuar,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final successColor = isDark ? Colors.green[300]! : Colors.green[700]!;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? Colors.green[900] : Colors.green[50],
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.green[700]! : Colors.green[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: successColor.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded, color: successColor, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                'sensor_encontrado'.tr,
                style: AppTextStyle.withColor(AppTextStyle.h3, successColor),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DetalleSensor(label: 'ID', value: sensorID, color: successColor),
          const SizedBox(height: 4),
          _DetalleSensor(
            label: 'name'.tr,
            value: sensorNombre,
            color: successColor,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onContinuar,
              child: Text(
                'continuar'.tr,
                style: AppTextStyle.withColor(
                  AppTextStyle.buttonMedium,
                  Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetalleSensor extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _DetalleSensor({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '$label: ',
        style: AppTextStyle.withColor(
          AppTextStyle.bodySmall,
          color.withValues(alpha: 0.85),
        ),
        children: [
          TextSpan(
            text: value,
            style: AppTextStyle.withColor(
              AppTextStyle.bodyMedium,
              color,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _EstadoError extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;
  final bool isDark;

  const _EstadoError({
    required this.mensaje,
    required this.onReintentar,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final errorColor = isDark ? Colors.red[300]! : Colors.red[700]!;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? Colors.red[900] : Colors.red[50],
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.red[700]! : Colors.red[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: errorColor.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.wifi_off_rounded,
                  color: errorColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'sin_conexion'.tr,
                  style: AppTextStyle.withColor(AppTextStyle.h3, errorColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            mensaje,
            style: AppTextStyle.withColor(
              AppTextStyle.bodySmall,
              errorColor.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            child: TextButton.icon(
              onPressed: onReintentar,
              style: TextButton.styleFrom(
                foregroundColor: errorColor,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                'reintentar'.tr,
                style: AppTextStyle.withColor(
                  AppTextStyle.buttonSmall,
                  errorColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
