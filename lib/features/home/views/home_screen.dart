import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/auth/controllers/auth_controller.dart';
import 'package:qsensecore/features/home/controllers/home_controller.dart';
import 'package:qsensecore/controllers/theme_controller.dart';
import 'package:qsensecore/routes/app_routes.dart';
import 'package:qsensecore/utils/app_textstyles.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String get _saludo {
    final hora = DateTime.now().hour;
    if (hora < 12) return 'buenos_dias'.tr;
    if (hora < 19) return 'buenas_tardes'.tr;
    return 'buenas_noches'.tr;
  }

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = theme.brightness == Brightness.dark
        ? Colors.grey[400]!
        : Colors.grey[600]!;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => homeController.refreshData(),
          child: Column(
            children: [
              _buildHeader(theme, textColor, mutedColor),
              Expanded(
                child: Obx(() {
                  if (homeController.cargando.value) {
                    return const _SkeletonLoading();
                  }

                  if (homeController.error.value.isNotEmpty) {
                    return _ErrorState(homeController.error.value);
                  }

                  if (homeController.sensores.isEmpty) {
                    return const _EmptyState();
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _EstadoGlobal(homeController.sensores),
                      const SizedBox(height: 20),
                      Text(
                        'resumen'.tr,
                        style: AppTextStyle.withColor(
                          AppTextStyle.h3,
                          textColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Resumen(homeController.sensores),
                      const SizedBox(height: 28),
                      GetX<HomeController>(
                        builder: (controller) =>
                            _EventosRecientes(controller.eventos.toList()),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, Color textColor, Color mutedColor) {
    final homeController = Get.find<HomeController>();
    final hayEventos = homeController.eventos.isNotEmpty;
    final hayAlertas = homeController.sensores.any(
      (s) => s['en_alerta'] == true,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          _UserAvatar(theme),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _saludo,
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodySmall,
                    mutedColor,
                  ),
                ),
                _UserName(textColor),
              ],
            ),
          ),
          _HeaderIconButton(
            icon: Icons.notifications_outlined,
            showDot: hayEventos || hayAlertas,
            onPressed: () => Get.toNamed(AppRoutes.historial),
          ),
          const SizedBox(width: 8),
          _HeaderIconButton(
            icon: Icons.add_rounded,
            onPressed: () => Get.toNamed(AppRoutes.agregarSensor),
          ),
          const SizedBox(width: 8),
          GetBuilder<ThemeController>(
            builder: (controller) => _HeaderIconButton(
              icon: controller.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              onPressed: () => controller.toggleTheme(),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final ThemeData theme;
  const _UserAvatar(this.theme);

  @override
  Widget build(BuildContext context) {
    return GetX<AuthController>(
      builder: (controller) {
        final photoUrl = controller.user?.photoURL;
        final initial = controller.userName?.isNotEmpty == true
            ? controller.userName![0].toUpperCase()
            : 'U';

        return CircleAvatar(
          radius: 22,
          backgroundColor: theme.primaryColor.withValues(alpha: 0.12),
          backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
          child: photoUrl == null
              ? Text(
                  initial,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                )
              : null,
        );
      },
    );
  }
}

class _UserName extends StatelessWidget {
  final Color textColor;
  const _UserName(this.textColor);

  @override
  Widget build(BuildContext context) {
    return GetX<AuthController>(
      builder: (controller) {
        final name = controller.userName?.split(' ').first ?? 'usuario'.tr;
        return Text(
          'hola, $name',
          style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
        );
      },
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool showDot;

  const _HeaderIconButton({
    required this.icon,
    required this.onPressed,
    this.showDot = false,
  });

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
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 22),
              if (showDot)
                Positioned(
                  top: 9,
                  right: 9,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoGlobal extends StatelessWidget {
  final List<Map<String, dynamic>> sensores;
  const _EstadoGlobal(this.sensores);

  @override
  Widget build(BuildContext context) {
    final hayAlerta = sensores.any((s) => s['en_alerta'] == true);
    final hayOffline = sensores.any(
      (s) => s['online'] == false && (s['timestamp'] as int? ?? 0) > 0,
    );

    final Color color;
    final IconData icon;
    final String titulo;
    final String subtitulo;

    if (hayAlerta) {
      color = Colors.red;
      icon = Icons.report_rounded;
      titulo = 'alerta_activa'.tr;
      subtitulo = 'alerta_subtitulo'.tr;
    } else if (hayOffline) {
      color = Colors.orange;
      icon = Icons.wifi_off_rounded;
      titulo = 'sensor_sin_conexion'.tr;
      subtitulo = 'sensor_sin_conexion_subtitulo'.tr;
    } else {
      color = Colors.green;
      icon = Icons.verified_rounded;
      titulo = 'todo_seguro'.tr;
      subtitulo = 'todo_seguro_subtitulo'.tr;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: AppTextStyle.withColor(AppTextStyle.h3, color),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitulo,
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodySmall,
                    color.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  final List<Map<String, dynamic>> sensores;
  const _Resumen(this.sensores);

  @override
  Widget build(BuildContext context) {
    final activos = sensores.where((s) => s['online'] == true).length;
    final alertas = sensores.where((s) => s['en_alerta'] == true).length;

    return Row(
      children: [
        _StatItem(
          titulo: 'sensores'.tr,
          valor: sensores.length,
          icono: Icons.sensors_rounded,
          color: Colors.blue,
        ),
        const SizedBox(width: 12),
        _StatItem(
          titulo: 'activos'.tr,
          valor: activos,
          icono: Icons.wifi_rounded,
          color: Colors.green,
        ),
        const SizedBox(width: 12),
        _StatItem(
          titulo: 'alertas'.tr,
          valor: alertas,
          icono: Icons.warning_amber_rounded,
          color: Colors.red,
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String titulo;
  final int valor;
  final IconData icono;
  final Color color;

  const _StatItem({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    final textColor = theme.textTheme.bodyLarge!.color!;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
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
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, color: color, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              '$valor',
              style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
            ),
            const SizedBox(height: 2),
            Text(
              titulo,
              style: AppTextStyle.withColor(AppTextStyle.bodySmall, mutedColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _Severidad {
  final Color color;
  final String etiqueta;
  const _Severidad(this.color, this.etiqueta);

  factory _Severidad.deMovimiento(double g) {
    if (g >= 0.30) return const _Severidad(Colors.red, 'Fuerte');
    if (g >= 0.15) return const _Severidad(Colors.orange, 'Moderado');
    return const _Severidad(Colors.amber, 'Leve');
  }
}

class _EventosRecientes extends StatelessWidget {
  final List<Map<String, dynamic>> eventos;
  const _EventosRecientes(this.eventos);

  DateTime _parsearTimestamp(dynamic ts) {
    if (ts == null) return DateTime.now();
    if (ts is String) {
      return DateTime.tryParse(ts) ?? DateTime.now();
    }
    if (ts is int) {
      return DateTime.fromMillisecondsSinceEpoch(ts * 1000);
    }
    return DateTime.now();
  }

  String _formatoTiempo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inSeconds < 60) return 'ahora';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${t.day}/${t.month}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'eventos_recientes'.tr,
          style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
        ),
        const SizedBox(height: 12),
        if (eventos.isEmpty)
          Text(
            'sin_eventos'.tr,
            style: AppTextStyle.withColor(AppTextStyle.bodySmall, mutedColor),
          )
        else
          ...eventos.take(5).map((e) {
            final movimiento = e['movimiento'] as double? ?? 0.0;
            final tiempo = _parsearTimestamp(e['timestamp']);
            final esOffline = e['origen'] == 'offline_sync';
            final severidad = _Severidad.deMovimiento(movimiento);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.grey.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: severidad.color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.vibration_rounded,
                      color: severidad.color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                e['nombre'] ?? 'Sensor',
                                style: AppTextStyle.withColor(
                                  AppTextStyle.bodyMedium,
                                  textColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (esOffline) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'offline'.tr,
                                  style: AppTextStyle.withColor(
                                    AppTextStyle.bodySmall,
                                    Colors.orange,
                                  ).copyWith(fontSize: 10),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${severidad.etiqueta} · ${movimiento.toStringAsFixed(3)} g',
                          style: AppTextStyle.withColor(
                            AppTextStyle.bodySmall,
                            severidad.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatoTiempo(tiempo),
                    style: AppTextStyle.withColor(
                      AppTextStyle.bodySmall,
                      mutedColor,
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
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
                onPressed: () => Get.toNamed(AppRoutes.agregarSensor),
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

class _SkeletonLoading extends StatelessWidget {
  const _SkeletonLoading();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _SkeletonCard(baseColor, highlightColor),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _SkeletonCard(baseColor, highlightColor, height: 80),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SkeletonCard(baseColor, highlightColor, height: 80),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SkeletonCard(baseColor, highlightColor, height: 80),
            ),
          ],
        ),
        const SizedBox(height: 28),
        _SkeletonCard(baseColor, highlightColor, height: 100),
        const SizedBox(height: 12),
        _SkeletonCard(baseColor, highlightColor, height: 80),
        const SizedBox(height: 12),
        _SkeletonCard(baseColor, highlightColor, height: 80),
      ],
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final Color baseColor;
  final Color highlightColor;
  final double height;

  const _SkeletonCard(this.baseColor, this.highlightColor, {this.height = 60});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Shimmer(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: Container(
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class Shimmer extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final Color highlightColor;

  const Shimmer({
    super.key,
    required this.child,
    required this.baseColor,
    required this.highlightColor,
  });

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            final gradient = LinearGradient(
              colors: [
                widget.baseColor,
                widget.highlightColor,
                widget.baseColor,
              ],
              stops: const [0.0, 0.5, 1.0],
              begin: Alignment(-1.0 + _controller.value * 2.0, 0),
              end: Alignment(1.0 + _controller.value * 2.0, 0),
            ).createShader(bounds);
            return gradient;
          },
          blendMode: BlendMode.srcATop,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState(this.message);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = theme.brightness == Brightness.dark
        ? Colors.grey[400]!
        : Colors.grey[600]!;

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
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Error al cargar',
              style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyle.withColor(AppTextStyle.bodySmall, mutedColor),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => Get.find<HomeController>().refreshData(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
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
