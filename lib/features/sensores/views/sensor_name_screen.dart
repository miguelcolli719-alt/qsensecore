import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/sensores/controllers/sensor_name_controller.dart';
import 'package:qsensecore/utils/app_textstyles.dart';
import 'package:qsensecore/view/widgets/custom_textfield.dart';

class SensorNameScreen extends GetView<SensorNameController> {
  const SensorNameScreen({super.key});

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
          'configura_sensor'.tr,
          style: AppTextStyle.withColor(AppTextStyle.h3, textColor),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'configura_sensor'.tr,
                style: AppTextStyle.withColor(AppTextStyle.h1, textColor),
              ),
              const SizedBox(height: 6),
              Text(
                'configura_sensor_subtitulo'.tr,
                style: AppTextStyle.withColor(
                  AppTextStyle.bodyMedium,
                  mutedColor,
                ),
              ),
              const SizedBox(height: 32),
              CustomTextfield(
                label: 'nombre_sensor'.tr,
                prefixIcon: Icons.sensors_rounded,
                controller: controller.nombreController,
              ),
              const SizedBox(height: 18),
              CustomTextfield(
                label: 'ubicacion'.tr,
                prefixIcon: Icons.location_on_outlined,
                controller: controller.ubicacionController,
              ),
              const SizedBox(height: 32),
              Obx(() {
                return SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      disabledBackgroundColor: theme.primaryColor.withValues(
                        alpha: 0.6,
                      ),
                      elevation: 6,
                      shadowColor: theme.primaryColor.withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: controller.guardando.value
                        ? null
                        : controller.guardar,
                    child: controller.guardando.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'guardar_sensor'.tr,
                            style: AppTextStyle.withColor(
                              AppTextStyle.buttonMedium,
                              Colors.white,
                            ),
                          ),
                  ),
                );
              }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
