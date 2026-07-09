import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/sensores/controllers/wifi_controller.dart';
import 'package:qsensecore/utils/app_textstyles.dart';

class WifiScanScreen extends GetView<WifiController> {
  const WifiScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge!.color!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'selecciona_wifi'.tr,
          style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
        ),
        centerTitle: false,
      ),
      body: Obx(() {
        print("loading: ${controller.loading.value}");
        print("redes: ${controller.redes.length}");
        if (controller.loading.value) {
          return Center(
            child: CircularProgressIndicator(color: theme.primaryColor),
          );
        }

        if (controller.error.value.isNotEmpty) {
          return _ErrorView(
            mensaje: controller.error.value,
            onRetry: controller.escanearWifi,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.escanearWifi,
          color: theme.primaryColor,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.redes.length,
            itemBuilder: (context, index) {
              final red = controller.redes[index];
              return _WifiItem(
                ssid: red['ssid'],
                rssi: red['rssi'],
                esSegura: red['segura'] ?? true,
                onTap: () => controller.seleccionarRed(
                  context,
                  red['ssid'],
                  red['segura'] ?? true,
                ),
              );
            },
          ),
        );
      }),
    );
  }
}

class _WifiItem extends StatelessWidget {
  final String ssid;
  final int rssi;
  final bool esSegura;
  final VoidCallback onTap;

  const _WifiItem({
    required this.ssid,
    required this.rssi,
    required this.esSegura,
    required this.onTap,
  });

  IconData get _icono {
    if (rssi > -50) return Icons.wifi_rounded;
    if (rssi > -70) return Icons.wifi_2_bar_rounded;
    return Icons.wifi_1_bar_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.grey.withValues(alpha: 0.12),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_icono, color: theme.primaryColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    ssid,
                    style: AppTextStyle.withColor(
                      AppTextStyle.bodyMedium,
                      textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (esSegura) ...[
                  Icon(Icons.lock_outline_rounded, size: 16, color: mutedColor),
                  const SizedBox(width: 8),
                ],
                Icon(Icons.chevron_right_rounded, color: mutedColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String mensaje;
  final VoidCallback onRetry;

  const _ErrorView({required this.mensaje, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    final errorColor = isDark ? Colors.red[300]! : Colors.red[700]!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: errorColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.wifi_off_rounded, size: 36, color: errorColor),
            ),
            const SizedBox(height: 18),
            Text(
              'no_redes'.tr,
              textAlign: TextAlign.center,
              style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
            ),
            const SizedBox(height: 6),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: AppTextStyle.withColor(AppTextStyle.bodySmall, mutedColor),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                label: Text(
                  'reintentar'.tr,
                  style: AppTextStyle.withColor(
                    AppTextStyle.buttonMedium,
                    Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
