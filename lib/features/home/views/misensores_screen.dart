import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/home/controllers/home_controller.dart';
import 'package:qsensecore/routes/app_routes.dart';
import 'package:qsensecore/utils/app_textstyles.dart';
import 'package:qsensecore/features/home/views/detalles_screen.dart';

class MissensoresScreen extends StatelessWidget {
  const MissensoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge!.color!;
    final homeController = Get.find<HomeController>();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'mis_sensores'.tr,
          style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
        ),
        centerTitle: false,
        actions: [
          _HeaderIconButton(
            icon: Icons.add_rounded,
            onPressed: () => Get.toNamed(AppRoutes.agregarSensor),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Obx(() {
        if (homeController.cargando.value) {
          return Center(
            child: CircularProgressIndicator(color: theme.primaryColor),
          );
        }

        if (homeController.sensores.isEmpty) {
          return _EmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: homeController.sensores.length,
          itemBuilder: (context, index) {
            final sensor = homeController.sensores[index];
            return GestureDetector(
              onTap: () =>
                  Get.to(() => const DetallesSensorScreen(), arguments: sensor),
              child: _SensorCard(sensor: sensor),
            );
          },
        );
      }),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _HeaderIconButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.grey.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(width: 42, height: 42, child: Icon(icon, size: 22)),
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final Map<String, dynamic> sensor;
  const _SensorCard({required this.sensor});

  bool get _estaActivo => sensor['online'] as bool? ?? false;
  bool get _enAlerta => sensor['en_alerta'] as bool? ?? false;

  String _formatoTimestamp() {
    final timestamp = sensor['timestamp'];
    if (timestamp == null || timestamp == 0) return 'Sin datos';
    final ts = timestamp is int
        ? timestamp
        : int.tryParse(timestamp.toString()) ?? 0;
    if (ts == 0) return 'Sin datos';
    final tiempo = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
    final diff = DateTime.now().difference(tiempo);
    if (diff.inSeconds < 60) return 'ahora';
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes}m';
    if (diff.inHours < 24) return 'hace ${diff.inHours}h';
    return '${tiempo.day}/${tiempo.month}/${tiempo.year}';
  }

  Color _colorEstado() {
    if (_enAlerta) return Colors.red;
    if (_estaActivo) return Colors.green;
    return Colors.grey;
  }

  IconData _iconEstado() {
    if (_enAlerta) return Icons.warning_rounded;
    if (_estaActivo) return Icons.sensors_rounded;
    return Icons.sensors_off_rounded;
  }

  String _textoEstado() {
    if (_enAlerta) return 'Alerta sísmica';
    if (_estaActivo) return 'Normal';
    return 'Sin conexión';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    final colorEstado = _colorEstado();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.grey.withValues(alpha: 0.12),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () =>
              Get.to(() => const DetallesSensorScreen(), arguments: sensor),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Fila superior: ícono + nombre + badge estado ──
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colorEstado.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_iconEstado(), color: colorEstado, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sensor['nombre'.tr] ?? 'sensor'.tr,
                            style: AppTextStyle.withColor(
                              AppTextStyle.h3,
                              textColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 12,
                                color: mutedColor,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  sensor['ubicacion'.tr] ?? 'sin_ubicacion'.tr,
                                  style: AppTextStyle.withColor(
                                    AppTextStyle.bodySmall,
                                    mutedColor,
                                  ).copyWith(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // ── Badge activo/inactivo ──────────────
                    _StatusBadge(activo: _estaActivo, enAlerta: _enAlerta),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.grey.withValues(alpha: 0.12),
                ),
                const SizedBox(height: 12),
                // ── Fila inferior: estado + última actualización ──
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorEstado.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colorEstado.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _textoEstado(),
                        style: AppTextStyle.withColor(
                          AppTextStyle.bodySmall,
                          colorEstado,
                        ).copyWith(fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: mutedColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatoTimestamp(),
                      style: AppTextStyle.withColor(
                        AppTextStyle.bodySmall,
                        mutedColor,
                      ).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool activo;
  final bool enAlerta;

  const _StatusBadge({required this.activo, required this.enAlerta});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;

    if (enAlerta) {
      color = Colors.red;
      label = 'alerta'.tr;
    } else if (activo) {
      color = Colors.green;
      label = 'activo'.tr;
    } else {
      color = Colors.grey;
      label = 'inactivo'.tr;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTextStyle.withColor(
              AppTextStyle.bodySmall,
              color,
            ).copyWith(fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.sensors_off_rounded,
                size: 40,
                color: theme.primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'no_hay_sensores'.tr,
              style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
            ),
            const SizedBox(height: 8),
            Text(
              'no_hay_sensores_subtitulo'.tr,
              textAlign: TextAlign.center,
              style: AppTextStyle.withColor(AppTextStyle.bodySmall, mutedColor),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => Get.toNamed('/agregar-sensor'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: Text(
                  'agregar_sensor'.tr,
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
