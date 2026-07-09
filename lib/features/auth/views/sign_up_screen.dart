import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/auth/controllers/auth_controller.dart';
import 'package:qsensecore/routes/app_routes.dart';
import 'package:qsensecore/utils/app_textstyles.dart';
import 'package:qsensecore/view/widgets/custom_textfield.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    if (!_acceptedTerms) {
      _showSnackbar('error'.tr, 'debes_aceptar_terminos'.tr, isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final AuthController authController = Get.find<AuthController>();

    try {
      final result = await authController.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
      );

      if (!mounted) return;

      if (result.success) {
        Get.offAllNamed(AppRoutes.main);
      } else {
        _showSnackbar('error'.tr, result.message, isError: true);
      }
    } catch (_) {
      _showSnackbar(
        'error'.tr,
        'ocurrio_un_error_inesperado'.tr,
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? Colors.red[600] : Colors.green[600],
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _RoundIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onPressed: () => Get.back(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'crea_cuenta'.tr,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.withColor(AppTextStyle.h1, textColor),
                ),
                const SizedBox(height: 8),
                Text(
                  'crea_cuenta_subtitulo'.tr,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodyMedium,
                    mutedColor,
                  ),
                ),
                const SizedBox(height: 32),
                CustomTextfield(
                  label: 'nombre_completo'.tr,
                  prefixIcon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.name,
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa_nombre'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextfield(
                  label: 'correo'.tr,
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'ingresa_correo'.tr;
                    }
                    if (!GetUtils.isEmail(value.trim())) {
                      return 'ingresa_correo_valido'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextfield(
                  label: 'contrasena'.tr,
                  prefixIcon: Icons.lock_outline_rounded,
                  keyboardType: TextInputType.visiblePassword,
                  isPassword: true,
                  controller: _passwordController,
                  // Revalida "Confirmar contraseña" en cuanto cambia esta,
                  // así no queda un error de "no coinciden" desactualizado.
                  onChanged: (_) => _formKey.currentState?.validate(),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'ingresa_contrasena'.tr;
                    }
                    if (value.length < 6) {
                      return 'contrasena_min'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextfield(
                  label: 'confirmar_contrasena'.tr,
                  prefixIcon: Icons.lock_outline_rounded,
                  keyboardType: TextInputType.visiblePassword,
                  isPassword: true,
                  controller: _confirmPasswordController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'confirmar_contrasena'.tr;
                    }
                    if (value != _passwordController.text) {
                      return 'contrasenas_no_coinciden'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _buildTermsRow(theme, mutedColor),
                const SizedBox(height: 24),
                _buildSignUpButton(theme),
                const SizedBox(height: 24),
                _buildLoginRow(theme, mutedColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTermsRow(ThemeData theme, Color mutedColor) {
    return InkWell(
      onTap: () => setState(() => _acceptedTerms = !_acceptedTerms),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(
            value: _acceptedTerms,
            onChanged: (value) =>
                setState(() => _acceptedTerms = value ?? false),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            activeColor: theme.primaryColor,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'acepto_terminos'.tr,
                style: AppTextStyle.withColor(
                  AppTextStyle.bodySmall,
                  mutedColor,
                ),
                children: [
                  TextSpan(
                    text: 'terminos_condiciones'.tr,
                    style: AppTextStyle.withColor(
                      AppTextStyle.bodySmall,
                      theme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpButton(ThemeData theme) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.primaryColor,
          disabledBackgroundColor: theme.primaryColor.withValues(alpha: 0.6),
          elevation: 6,
          shadowColor: theme.primaryColor.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: _isLoading ? null : _handleSignUp,
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Text(
                'registrarse'.tr,
                style: AppTextStyle.withColor(
                  AppTextStyle.buttonMedium,
                  Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildLoginRow(ThemeData theme, Color mutedColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'ya_tienes_cuenta'.tr,
          style: AppTextStyle.withColor(AppTextStyle.buttonSmall, mutedColor),
        ),
        TextButton(
          onPressed: () => Get.toNamed('/login'),
          style: TextButton.styleFrom(padding: const EdgeInsets.only(left: 4)),
          child: Text(
            'inicia_sesion'.tr,
            style: AppTextStyle.withColor(
              AppTextStyle.buttonSmall,
              theme.primaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

/// Botón circular con fondo tenue, mismo estilo usado en el header del Home.
class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  const _RoundIconButton({required this.icon, required this.onPressed});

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
        child: SizedBox(width: 42, height: 42, child: Icon(icon, size: 18)),
      ),
    );
  }
}

/// Se conserva por si otra pantalla del proyecto la reutiliza.
class WavePainter extends CustomPainter {
  final Color color;
  WavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, 30);
    path.quadraticBezierTo(size.width * 0.25, 0, size.width * 0.5, 30);
    path.quadraticBezierTo(size.width * 0.75, 60, size.width, 30);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) => false;
}
