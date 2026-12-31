import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/splash_controller.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import 'splash_view.dart';

class Maintenance extends StatelessWidget {
  const Maintenance({super.key, this.reason});
  final String? reason;

  void _retry() {
    // Drop the finished splash controller so the startup checks run again.
    if (Get.isRegistered<SplashController>()) {
      Get.delete<SplashController>(force: true);
    }
    Get.offAll(() => const SplashView());
  }

  @override
  Widget build(BuildContext context) {
    final message = reason?.trim() ?? '';
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              children: [
                Image.asset(AppAssets.maintenance, height: 180),
                const SizedBox(height: 20),
                const Text(
                  Strings.maintenanceTitle,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  message.isEmpty ? Strings.maintenanceMsg : message,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _retry,
                    child: const Text(
                      Strings.retry,
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
