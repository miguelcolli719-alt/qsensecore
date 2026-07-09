import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qsensecore/controllers/theme_controller.dart';
import 'package:qsensecore/features/home/views/home_screen.dart';
import 'package:qsensecore/view/widgets/custom_bottom_navbar.dart';
import 'package:qsensecore/controllers/navigation_controller.dart';
import 'package:qsensecore/features/historial/views/historial_screen.dart';
import 'package:qsensecore/features/home/views/account_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NavigationController navigationController =
        Get.find<NavigationController>();
    return GetBuilder<ThemeController>(
      builder: (ThemeController) => Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: AnimatedSwitcher(
          duration: Duration(milliseconds: 200),
          child: Obx(
            () => IndexedStack(
              key: ValueKey(navigationController.currentIndex.value),
              index: navigationController.currentIndex.value,
              children: const [
                HomeScreen(),
                HistorialScreen(),
                AccountScreen(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const CustomBottomNavbar(),
      ),
    );
  }
}
