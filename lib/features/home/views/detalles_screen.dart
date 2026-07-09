import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/auth/controllers/auth_controller.dart';
import 'package:qsensecore/utils/app_textstyles.dart';

class DetallesSensorScreen extends StatelessWidget {
  const DetallesSensorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    if (args == null || args is! Map<String, dynamic>) {
      return Scaffold(
        appBar: AppBar(title: Text('detalles'.tr)),
        body: Center(child: Text('sin_info_sensor'.tr)),
      );
    }

    final sensor = args;
    final uid = Get.find<AuthController>().user?.uid ?? '';
    final deviceId = sensor['id'] as String;
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge!.color!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          sensor['nombre'] ?? 'Sensor',
          style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
        ),
        centerTitle: false,
      ),
      body: StreamBuilder(
        stream: FirebaseDatabase.instance
            .ref('usuarios/$uid/dispositivos/$deviceId')
            .onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: theme.primaryColor),
            );
          }

          final data = snapshot.data?.snapshot.value;
          final dispositivo = data != null
              ? Map<String, dynamic>.from(data as Map)
              : <String, dynamic>{};

          final estado = dispositivo.containsKey('estado')
              ? Map<String, dynamic>.from(dispositivo['estado'] as Map)
              : <String, dynamic>{};

          final info = dispositivo.containsKey('info')
              ? Map<String, dynamic>.from(dispositivo['info'] as Map)
              : <String, dynamic>{};

          // ── Último sismo ──────────────────────────
          Map<String, dynamic>? ultimoSismo;
          if (dispositivo.containsKey('sismos')) {
            final sismosMap = Map<String, dynamic>.from(
              dispositivo['sismos'] as Map,
            );
            if (sismosMap.isNotEmpty) {
              final sorted = sismosMap.entries.toList()
                ..sort((a, b) => b.key.compareTo(a.key));
              ultimoSismo = Map<String, dynamic>.from(
                sorted.first.value as Map,
              );
            }
          }

          // ── Online real ───────────────────────────
          final ultimoReporte = estado['ultimo_reporte'];
          bool onlineReal = false;
          if (ultimoReporte is int && ultimoReporte > 0) {
            final ultimaVez = DateTime.fromMillisecondsSinceEpoch(
              ultimoReporte * 1000,
            );
            onlineReal = DateTime.now().difference(ultimaVez).inSeconds < 60;
          }

          final enAlerta = estado['en_alerta'] as bool? ?? false;
          final magnitud = (estado['magnitud_actual'] ?? 0).toDouble();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _EstadoCard(onlineReal: onlineReal),
              const SizedBox(height: 12),
              _AlertaCard(enAlerta: enAlerta),
              const SizedBox(height: 12),
              _MagnitudCard(magnitud: magnitud),
              const SizedBox(height: 12),
              _UltimoSismoCard(sismo: ultimoSismo),
              const SizedBox(height: 12),
              _InfoCard(info: info, sensor: sensor),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  CARD BASE reutilizable para reducir repetición
// ─────────────────────────────────────────────────────────────
class _BaseCard extends StatelessWidget {
  final Color color;
  final IconData icono;
  final String etiqueta;
  final String valor;
  final Widget? trailing;
  final Widget? extra;

  const _BaseCard({
    required this.color,
    required this.icono,
    required this.etiqueta,
    required this.valor,
    this.trailing,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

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
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      etiqueta,
                      style: AppTextStyle.withColor(
                        AppTextStyle.bodySmall,
                        mutedColor,
                      ).copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      valor,
                      style: AppTextStyle.withColor(AppTextStyle.h3, color),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (extra != null) ...[const SizedBox(height: 12), extra!],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  ONLINE / OFFLINE
// ─────────────────────────────────────────────────────────────
class _EstadoCard extends StatelessWidget {
  final bool onlineReal;
  const _EstadoCard({required this.onlineReal});

  @override
  Widget build(BuildContext context) {
    final color = onlineReal ? Colors.green : Colors.grey;
    return _BaseCard(
      color: color,
      icono: onlineReal ? Icons.wifi_rounded : Icons.wifi_off_rounded,
      etiqueta: 'conexion'.tr,
      valor: onlineReal ? 'en_linea'.tr : 'sin_conexion_sensor'.tr,
      trailing: _PuntoAnimado(color: color, activo: onlineReal),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  ALERTA O NORMAL
// ─────────────────────────────────────────────────────────────
class _AlertaCard extends StatelessWidget {
  final bool enAlerta;
  const _AlertaCard({required this.enAlerta});

  @override
  Widget build(BuildContext context) {
    final color = enAlerta ? Colors.red : const Color(0xFF0066FF);
    return _BaseCard(
      color: color,
      icono: enAlerta ? Icons.warning_rounded : Icons.verified_rounded,
      etiqueta: 'estado_sismico'.tr,
      valor: enAlerta ? 'alerta_activa'.tr : 'normal'.tr,
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  MAGNITUD ACTUAL
// ─────────────────────────────────────────────────────────────
class _MagnitudCard extends StatelessWidget {
  final double magnitud;
  const _MagnitudCard({required this.magnitud});

  Color get _color {
    if (magnitud >= 1.5) return Colors.red;
    if (magnitud >= 1.3) return Colors.orange;
    if (magnitud > 1.0) return Colors.amber[700]!;
    return Colors.grey;
  }

  String get _nivel {
    if (magnitud >= 1.5) return 'fuerte'.tr;
    if (magnitud >= 1.3) return 'moderado'.tr;
    if (magnitud > 1.0) return 'leve'.tr;
    return 'sin_actividad'.tr;
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return _BaseCard(
      color: color,
      icono: Icons.sensors_rounded,
      etiqueta: 'magnitud_actual'.tr,
      valor: '${magnitud.toStringAsFixed(3)} g',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Text(
          _nivel,
          style: AppTextStyle.withColor(
            AppTextStyle.bodySmall,
            color,
          ).copyWith(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  ÚLTIMO SISMO
// ─────────────────────────────────────────────────────────────
class _UltimoSismoCard extends StatelessWidget {
  final Map<String, dynamic>? sismo;
  const _UltimoSismoCard({required this.sismo});

  Color _colorMagnitud(double mag) {
    if (mag >= 1.5) return Colors.red;
    if (mag >= 1.3) return Colors.orange;
    return Colors.amber[700]!;
  }

  String _nivelMagnitud(double mag) {
    if (mag >= 1.5) return 'fuerte'.tr;
    if (mag >= 1.3) return 'moderado'.tr;
    return 'leve'.tr;
  }

  String _formatoFecha(dynamic ts) {
    if (ts == null || ts == 0) return 'sin_fecha'.tr;
    final t = DateTime.fromMillisecondsSinceEpoch((ts as int) * 1000);
    return '${t.day.toString().padLeft(2, '0')}/'
        '${t.month.toString().padLeft(2, '0')}/'
        '${t.year}  '
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}:'
        '${t.second.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (sismo == null) {
      return _BaseCard(
        color: Colors.grey,
        icono: Icons.crisis_alert_rounded,
        etiqueta: 'ultimo_sismo'.tr,
        valor: 'sin_registros'.tr,
      );
    }

    final mag = (sismo!['magnitud_g'] ?? 0).toDouble();
    final color = _colorMagnitud(mag);

    return _BaseCard(
      color: color,
      icono: Icons.crisis_alert_rounded,
      etiqueta: 'ultimo_sismo'.tr,
      valor: '${mag.toStringAsFixed(3)} g  ·  ${_nivelMagnitud(mag)}',
      extra: Row(
        children: [
          Icon(Icons.access_time_rounded, size: 13, color: Colors.grey[500]),
          const SizedBox(width: 5),
          Text(
            _formatoFecha(sismo!['timestamp']),
            style: AppTextStyle.withColor(
              AppTextStyle.bodySmall,
              Colors.grey[500]!,
            ).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  INFO DISPOSITIVO
// ─────────────────────────────────────────────────────────────
class _InfoCard extends StatelessWidget {
  final Map<String, dynamic> info;
  final Map<String, dynamic> sensor;

  const _InfoCard({required this.info, required this.sensor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    const color = Color(0xFF0066FF);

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
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.memory_rounded, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Text(
                'dispositivo'.tr,
                style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.grey.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 16),
          _InfoRow(
            icono: Icons.location_on_outlined,
            label: 'ubicacion'.tr,
            valor: sensor['ubicacion'] ?? 'sin_ubicacion'.tr,
            mutedColor: mutedColor,
            textColor: textColor,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icono: Icons.system_update_outlined,
            label: 'firmware'.tr,
            valor: info['firmware'] ?? 'sin_datos'.tr,
            mutedColor: mutedColor,
            textColor: textColor,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icono: Icons.router_outlined,
            label: 'ip_local'.tr,
            valor: info['ip'] ?? 'sin_datos'.tr,
            mutedColor: mutedColor,
            textColor: textColor,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icono;
  final String label;
  final String valor;
  final Color mutedColor;
  final Color textColor;

  const _InfoRow({
    required this.icono,
    required this.label,
    required this.valor,
    required this.mutedColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 16, color: mutedColor),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: AppTextStyle.withColor(
            AppTextStyle.bodySmall,
            mutedColor,
          ).copyWith(fontSize: 13),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            valor,
            style: AppTextStyle.withColor(
              AppTextStyle.bodySmall,
              textColor,
            ).copyWith(fontSize: 13, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _PuntoAnimado extends StatefulWidget {
  final Color color;
  final bool activo;

  const _PuntoAnimado({required this.color, required this.activo});

  @override
  State<_PuntoAnimado> createState() => _PuntoAnimadoState();
}

class _PuntoAnimadoState extends State<_PuntoAnimado>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.activo) {
      return Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      );
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: _animation.value),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
