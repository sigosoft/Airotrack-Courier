import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_assets.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';

class ForceUpdate extends StatelessWidget {
  const ForceUpdate({super.key});

  Future<void> _openStore() async {
    var opened = false;
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      opened = await launchUrl(
        Uri.https('play.google.com', '/store/apps/details', {
          'id': packageInfo.packageName,
        }),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint("Could not open the store: $e");
    }
    if (!opened) {
      Get.snackbar(
        "Error",
        Strings.storeError,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              children: [
                Image.asset(AppAssets.logo, height: 150),
                const SizedBox(height: 30),
                const Text(
                  Strings.updateMsg,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "${Strings.updateAvailable}\n${Strings.downloadLatest}\n${Strings.continueApp}",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15),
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
                    onPressed: _openStore,
                    child: const Text(
                      Strings.update,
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
