import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/features/auth/controllers/auth_controller.dart';
import 'package:qsensecore/routes/app_routes.dart';
import 'package:qsensecore/utils/app_textstyles.dart';
import 'package:qsensecore/features/auth/views/forgot_passsword_screen.dart';
import 'package:qsensecore/view/widgets/custom_textfield.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final AuthController authController = Get.find<AuthController>();

    try {
      final result = await authController.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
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
        'Ocurrió un error inesperado. Por favor intenta de nuevo',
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
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildBrandHeader(theme, textColor, mutedColor),
                const SizedBox(height: 40),
                Text(
                  'iniciar_sesion'.tr,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.withColor(AppTextStyle.h2, textColor),
                ),
                const SizedBox(height: 8),
                Text(
                  'bienvenido_subtitulo'.tr,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodyMedium,
                    mutedColor,
                  ),
                ),
                const SizedBox(height: 32),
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
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Get.to(() => ForgotPassswordScreen()),
                    child: Text(
                      'olvide_contrasena'.tr,
                      style: AppTextStyle.withColor(
                        AppTextStyle.buttonSmall,
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildLoginButton(theme),
                const SizedBox(height: 28),
                _buildDivider(mutedColor, isDark),
                const SizedBox(height: 32),
                _buildSignupRow(theme, mutedColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader(ThemeData theme, Color textColor, Color mutedColor) {
    return Column(
      children: [
        SizedBox(
          width: 96,
          height: 96,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _seismicRing(theme.primaryColor.withValues(alpha: 0.08), 96),
              _seismicRing(theme.primaryColor.withValues(alpha: 0.16), 72),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.primaryColor,
                      theme.primaryColor.withValues(alpha: 0.7),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.primaryColor.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.graphic_eq_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _seismicRing(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  Widget _buildLoginButton(ThemeData theme) {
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
        onPressed: _isLoading ? null : _handleSignIn,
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
                'iniciar_sesion'.tr,
                style: AppTextStyle.withColor(
                  AppTextStyle.buttonMedium,
                  Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildDivider(Color mutedColor, bool isDark) {
    final lineColor = isDark ? Colors.grey[700]! : Colors.grey[300]!;
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: lineColor)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16)),
        Expanded(child: Container(height: 1, color: lineColor)),
      ],
    );
  }

  Widget _buildSignupRow(ThemeData theme, Color mutedColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'no_tienes_cuenta'.tr,
          style: AppTextStyle.withColor(AppTextStyle.buttonSmall, mutedColor),
        ),
        TextButton(
          onPressed: () => Get.toNamed('/register'),
          style: TextButton.styleFrom(padding: const EdgeInsets.only(left: 4)),
          child: Text(
            'registrate'.tr,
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
