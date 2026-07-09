import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/settings/controllers/fontsizecontroller.dart';
import 'package:qsensecore/features/settings/controllers/notification_controller.dart';
import 'package:qsensecore/controllers/theme_controller.dart';
import 'package:qsensecore/lenguaje/controller/lenguaje_controller.dart';
import 'package:qsensecore/utils/app_textstyles.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'configuracion'.tr,
          style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionLabel(label: 'apariencia'.tr, mutedColor: mutedColor),
            GetBuilder<ThemeController>(
              builder: (controller) => _SettingsTile(
                icono: controller.isDarkMode
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                titulo: 'modo_oscuro'.tr,
                trailing: Switch.adaptive(
                  value: controller.isDarkMode,
                  onChanged: (_) => controller.toggleTheme(),
                  activeColor: theme.primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 12),
            GetBuilder<FontSizeController>(
              builder: (controller) => _SettingsTile(
                icono: Icons.text_fields_rounded,
                titulo: 'tamano_letra'.tr,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    final activo = controller.tamano.value == i;
                    return GestureDetector(
                      onTap: () => controller.cambiar(i),
                      child: Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: activo
                              ? theme.primaryColor
                              : theme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          FontSizeController.etiquetas[i],
                          style: AppTextStyle.withColor(
                            AppTextStyle.bodySmall,
                            activo ? Colors.white : theme.primaryColor,
                          ).copyWith(fontSize: 11),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            GetBuilder<LanguageController>(
              builder: (controller) => _SettingsTile(
                icono: Icons.language_rounded,
                titulo: 'idioma'.tr,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: LanguageController.codigos.asMap().entries.map((e) {
                    final activo = controller.idioma.value == e.value;
                    return GestureDetector(
                      onTap: () => controller.cambiar(e.value),
                      child: Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: activo
                              ? theme.primaryColor
                              : theme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          LanguageController.etiquetas[e.key],
                          style: AppTextStyle.withColor(
                            AppTextStyle.bodySmall,
                            activo ? Colors.white : theme.primaryColor,
                          ).copyWith(fontSize: 11),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _SectionLabel(label: 'notificaciones'.tr, mutedColor: mutedColor),
            GetBuilder<NotificationController>(
              builder: (controller) => _SettingsTile(
                icono: controller.notificacionesActivas.value
                    ? Icons.notifications_outlined
                    : Icons.notifications_off_outlined,
                titulo: 'notificaciones_push'.tr,
                subtitulo: 'notificaciones_subtitulo'.tr,
                trailing: Switch.adaptive(
                  value: controller.notificacionesActivas.value,
                  onChanged: (_) => controller.toggleNotificaciones(),
                  activeColor: theme.primaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final Color mutedColor;

  const _SectionLabel({required this.label, required this.mutedColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyle.withColor(AppTextStyle.bodySmall, mutedColor)
            .copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
            ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icono,
    required this.titulo,
    this.subtitulo,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.grey.withValues(alpha: 0.12),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icono, color: theme.primaryColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: AppTextStyle.withColor(
                          AppTextStyle.bodyMedium,
                          textColor,
                        ),
                      ),
                      if (subtitulo != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitulo!,
                          style: AppTextStyle.withColor(
                            AppTextStyle.bodySmall,
                            mutedColor,
                          ).copyWith(fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
