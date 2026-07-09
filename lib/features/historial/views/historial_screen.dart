import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/auth/controllers/auth_controller.dart';
import 'package:qsensecore/features/home/controllers/home_controller.dart';
import 'package:qsensecore/utils/app_textstyles.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  String _filtroSensor = 'todos';
  DateTime? _filtroFecha;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final uid = Get.find<AuthController>().user?.uid ?? '';
    final sensores = Get.find<HomeController>().sensores;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'historial'.tr,
          style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
        ),
        centerTitle: false,
        actions: [
          _HeaderIconButton(
            icon: _filtroFecha != null
                ? Icons.calendar_today_rounded
                : Icons.calendar_today_outlined,
            active: _filtroFecha != null,
            onPressed: () async {
              final fecha = await showDatePicker(
                context: context,
                initialDate: _filtroFecha ?? DateTime.now(),
                firstDate: DateTime(2024),
                lastDate: DateTime.now(),
              );
              setState(() => _filtroFecha = fecha);
            },
          ),
          if (_filtroFecha != null || _filtroSensor != 'todos') ...[
            const SizedBox(width: 8),
            _HeaderIconButton(
              icon: Icons.filter_alt_off_outlined,
              onPressed: () => setState(() {
                _filtroFecha = null;
                _filtroSensor = 'todos';
              }),
            ),
          ],
          const SizedBox(width: 12),
        ],
      ),
      body: StreamBuilder(
        stream: FirebaseDatabase.instance
            .ref('usuarios/$uid/dispositivos')
            .onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: theme.primaryColor),
            );
          }

          final data = snapshot.data?.snapshot.value;
          if (data == null) return const _EmptyState();

          final dispositivosMap = Map<String, dynamic>.from(data as Map);

          // ── Recopilar todos los sismos ────────────
          final todosSismos = <Map<String, dynamic>>[];

          dispositivosMap.forEach((deviceId, deviceData) {
            final device = Map<String, dynamic>.from(deviceData as Map);
            final info = device.containsKey('info')
                ? Map<String, dynamic>.from(device['info'] as Map)
                : <String, dynamic>{};
            final nombreSensor = info['nombre'] ?? deviceId;

            if (!device.containsKey('sismos')) return;

            final sismosMap = Map<String, dynamic>.from(
              device['sismos'] as Map,
            );

            sismosMap.forEach((tsKey, sismoData) {
              final sismo = Map<String, dynamic>.from(sismoData as Map);
              todosSismos.add({
                'id': tsKey,
                'deviceId': deviceId,
                'nombre': nombreSensor,
                'magnitud': (sismo['magnitud_g'] ?? 0).toDouble(),
                'timestamp': sismo['timestamp'] ?? 0,
                'fecha': sismo['fecha'] ?? '',
                'confirmado': sismo['confirmado'] ?? false,
                'origen': sismo['origen'] ?? 'directo',
              });
            });
          });

          // ── Ordenar por timestamp descendente ─────
          todosSismos.sort(
            (a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int),
          );

          // ── Aplicar filtros ───────────────────────
          final sismosFiltrados = todosSismos.where((s) {
            if (_filtroSensor != 'todos' && s['deviceId'] != _filtroSensor) {
              return false;
            }
            if (_filtroFecha != null) {
              final ts = s['timestamp'] as int;
              final fecha = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
              if (fecha.year != _filtroFecha!.year ||
                  fecha.month != _filtroFecha!.month ||
                  fecha.day != _filtroFecha!.day) {
                return false;
              }
            }
            return true;
          }).toList();

          if (todosSismos.isEmpty) return const _EmptyState();

          // ── Estadísticas ──────────────────────────
          final magnitudes = todosSismos
              .map((s) => s['magnitud'] as double)
              .toList();
          final maxMag = magnitudes.reduce((a, b) => a > b ? a : b);

          final conteoSensores = <String, int>{};
          for (final s in todosSismos) {
            final nombre = s['nombre'] as String;
            conteoSensores[nombre] = (conteoSensores[nombre] ?? 0) + 1;
          }
          final sensorMasActivo = conteoSensores.entries
              .reduce((a, b) => a.value > b.value ? a : b)
              .key;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _Estadisticas(
                total: todosSismos.length,
                maxMag: maxMag,
                sensorMasActivo: sensorMasActivo,
              ),
              const SizedBox(height: 20),
              _FiltroSensor(
                sensores: sensores,
                filtroActual: _filtroSensor,
                onChanged: (valor) => setState(() => _filtroSensor = valor),
              ),
              if (_filtroFecha != null) ...[
                const SizedBox(height: 8),
                _FechaActivaBadge(
                  fecha: _filtroFecha!,
                  onClear: () => setState(() => _filtroFecha = null),
                ),
              ],
              const SizedBox(height: 8),
              if (sismosFiltrados.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'sin_resultados'.tr,
                      style: AppTextStyle.withColor(
                        AppTextStyle.bodySmall,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                ...sismosFiltrados.map((s) => _SismoItem(sismo: s)),
            ],
          );
        },
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool active;

  const _HeaderIconButton({
    required this.icon,
    required this.onPressed,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: active
          ? theme.primaryColor.withValues(alpha: 0.12)
          : isDark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.grey.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            size: 20,
            color: active ? theme.primaryColor : null,
          ),
        ),
      ),
    );
  }
}

class _Estadisticas extends StatelessWidget {
  final int total;
  final double maxMag;
  final String sensorMasActivo;

  const _Estadisticas({
    required this.total,
    required this.maxMag,
    required this.sensorMasActivo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(
          label: 'total'.tr,
          valor: '$total',
          icono: Icons.crisis_alert_rounded,
          color: const Color(0xFF0066FF),
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'maxima'.tr,
          valor: '${maxMag.toStringAsFixed(2)}g',
          icono: Icons.arrow_upward_rounded,
          color: Colors.red,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'mas_activo'.tr,
          valor: sensorMasActivo,
          icono: Icons.sensors_rounded,
          color: Colors.orange,
          small: true,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String valor;
  final IconData icono;
  final Color color;
  final bool small;

  const _StatCard({
    required this.label,
    required this.valor,
    required this.icono,
    required this.color,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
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
              valor,
              style: small
                  ? AppTextStyle.withColor(
                      AppTextStyle.bodySmall,
                      color,
                    ).copyWith(fontWeight: FontWeight.w700, fontSize: 11)
                  : AppTextStyle.withColor(AppTextStyle.h3, color),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTextStyle.withColor(
                AppTextStyle.bodySmall,
                mutedColor,
              ).copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltroSensor extends StatelessWidget {
  final List<Map<String, dynamic>> sensores;
  final String filtroActual;
  final Function(String) onChanged;

  const _FiltroSensor({
    required this.sensores,
    required this.filtroActual,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _Chip(
            label: 'Todos',
            activo: filtroActual == 'todos',
            color: primaryColor,
            onTap: () => onChanged('todos'),
          ),
          ...sensores.map(
            (s) => _Chip(
              label: s['nombre'] ?? s['id'],
              activo: filtroActual == s['id'],
              color: primaryColor,
              onTap: () => onChanged(s['id']),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool activo;
  final Color color;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.activo,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: activo ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: activo ? color : color.withValues(alpha: 0.2),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyle.withColor(
            AppTextStyle.bodySmall,
            activo ? Colors.white : color,
          ).copyWith(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _FechaActivaBadge extends StatelessWidget {
  final DateTime fecha;
  final VoidCallback onClear;

  const _FechaActivaBadge({required this.fecha, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final label =
        '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_rounded, size: 13, color: primaryColor),
          const SizedBox(width: 8),
          Text(
            'Filtrando: $label',
            style: AppTextStyle.withColor(
              AppTextStyle.bodySmall,
              primaryColor,
            ).copyWith(fontSize: 12),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onClear,
            child: Icon(Icons.close_rounded, size: 15, color: primaryColor),
          ),
        ],
      ),
    );
  }
}

class _SismoItem extends StatelessWidget {
  final Map<String, dynamic> sismo;

  const _SismoItem({required this.sismo});

  Color _colorMagnitud(double mag) {
    if (mag >= 1.5) return Colors.red;
    if (mag >= 1.3) return Colors.orange;
    return Colors.amber[700]!;
  }

  String _nivelMagnitud(double mag) {
    if (mag >= 1.5) return 'Fuerte';
    if (mag >= 1.3) return 'Moderado';
    return 'Leve';
  }

  String _formatoFecha(dynamic ts) {
    if (ts == null || ts == 0) return 'Sin fecha';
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    final mag = sismo['magnitud'] as double;
    final color = _colorMagnitud(mag);
    final esOffline = sismo['origen'] == 'offline_sync';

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
          // ── Badge magnitud ────────────────────────
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                mag.toStringAsFixed(1),
                style: AppTextStyle.withColor(
                  AppTextStyle.labelMedium,
                  color,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // ── Info ──────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sismo['nombre'] ?? 'Sensor',
                        style: AppTextStyle.withColor(
                          AppTextStyle.bodyMedium,
                          textColor,
                        ).copyWith(fontWeight: FontWeight.w500),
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
                          color: Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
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
                const SizedBox(height: 4),
                Text(
                  _formatoFecha(sismo['timestamp']),
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodySmall,
                    mutedColor,
                  ).copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // ── Magnitud + nivel ──────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${mag.toStringAsFixed(3)} g',
                style: AppTextStyle.withColor(
                  AppTextStyle.bodyMedium,
                  color,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _nivelMagnitud(mag),
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodySmall,
                    color,
                  ).copyWith(fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ),
            ],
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
                Icons.history_rounded,
                size: 40,
                color: theme.primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'sin_historial'.tr,
              style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
            ),
            const SizedBox(height: 8),
            Text(
              'sin_historial_subtitulo'.tr,
              style: AppTextStyle.withColor(AppTextStyle.bodySmall, mutedColor),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
